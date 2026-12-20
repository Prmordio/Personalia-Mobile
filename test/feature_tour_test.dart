import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personalia_app/features/feature_tour/domain/tour_steps.dart';
import 'package:personalia_app/features/feature_tour/presentation/feature_tour_overlay.dart';
import 'package:personalia_app/features/feature_tour/presentation/tour_copy.dart';
import 'package:personalia_app/features/feature_tour/state/feature_tour_store.dart';
import 'package:personalia_app/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final pt = lookupAppLocalizations(const Locale('pt'));

  group('tourTargetsFor', () {
    test('quem não assina vê só a aba Início', () {
      expect(
        tourTargetsFor(subscribed: false, assistantEnabled: true),
        [TourTarget.home],
      );
    });

    test('assinante vê as abas, sem o assistente se a flag estiver desligada', () {
      expect(
        tourTargetsFor(subscribed: true, assistantEnabled: false),
        [TourTarget.home, TourTarget.reports, TourTarget.menu],
      );
    });

    test('assinante com assistente ligado também vê o FAB', () {
      expect(
        tourTargetsFor(subscribed: true, assistantEnabled: true),
        [
          TourTarget.home,
          TourTarget.reports,
          TourTarget.menu,
          TourTarget.assistant,
        ],
      );
    });
  });

  test('tabSegmentRect divide a barra inferior em partes iguais', () {
    const bar = Rect.fromLTWH(0, 600, 360, 56);
    expect(tabSegmentRect(bar, 0, 3), const Rect.fromLTWH(0, 600, 120, 56));
    expect(tabSegmentRect(bar, 1, 3), const Rect.fromLTWH(120, 600, 120, 56));
    expect(tabSegmentRect(bar, 2, 3), const Rect.fromLTWH(240, 600, 120, 56));
  });

  test('cada alvo tem título e texto, com nome de Analytics estável', () {
    for (final target in TourTarget.values) {
      expect(tourTitle(pt, target), isNotEmpty);
      expect(tourBody(pt, target), isNotEmpty);
    }
    expect(TourTarget.home.analyticsName, 'home');
    expect(TourTarget.assistant.tabIndex, -1);
  });

  group('FeatureTourStore', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('começa não visto e persiste depois de marcar', () async {
      final prefs = await SharedPreferences.getInstance();
      final store = FeatureTourStore(prefs);
      expect(store.seen(), isFalse);

      await store.markSeen();
      expect(store.seen(), isTrue);
      expect(FeatureTourStore(prefs).seen(), isTrue);
    });

    test('o provider de replay começa em 0 e conta cada pedido', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      expect(container.read(featureTourReplayProvider), 0);
      container.read(featureTourReplayProvider.notifier).state++;
      expect(container.read(featureTourReplayProvider), 1);
    });
  });

  group('FeatureTourOverlay', () {
    const low = TourStepView(
      rect: Rect.fromLTWH(0, 700, 100, 50),
      title: 'Primeiro',
      body: 'Corpo do primeiro',
    );
    const high = TourStepView(
      rect: Rect.fromLTWH(200, 40, 100, 50),
      title: 'Segundo',
      body: 'Corpo do segundo',
    );

    Future<void> pumpOverlay(
      WidgetTester tester, {
      required void Function(bool, int) onClosed,
    }) {
      return tester.pumpWidget(
        MaterialApp(
          locale: const Locale('pt'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: FeatureTourOverlay(
              steps: const [low, high],
              onClosed: onClosed,
            ),
          ),
        ),
      );
    }

    testWidgets('avança pelos passos e conclui no último', (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      bool? completed;
      int? step;
      await pumpOverlay(
        tester,
        onClosed: (c, s) {
          completed = c;
          step = s;
        },
      );

      expect(find.text('Primeiro'), findsOneWidget);
      expect(find.text(pt.tourStepCounter(1, 2)), findsOneWidget);

      await tester.tap(find.text(pt.tourNextButton));
      await tester.pump();
      expect(find.text('Segundo'), findsOneWidget);
      expect(find.text(pt.tourDoneButton), findsOneWidget);

      await tester.tap(find.text(pt.tourDoneButton));
      await tester.pump();
      expect(completed, isTrue);
      expect(step, 1);
    });

    testWidgets('pular fecha com completed=false no passo atual', (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      bool? completed;
      int? step;
      await pumpOverlay(
        tester,
        onClosed: (c, s) {
          completed = c;
          step = s;
        },
      );

      await tester.tap(find.text(pt.tourSkipButton));
      await tester.pump();
      expect(completed, isFalse);
      expect(step, 0);
    });

    testWidgets('toques no fundo não disparam nada por trás', (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      var closed = false;
      await pumpOverlay(tester, onClosed: (_, _) => closed = true);

      await tester.tapAt(const Offset(10, 10));
      await tester.pump();
      expect(closed, isFalse);
      expect(find.text('Primeiro'), findsOneWidget);
    });

    testWidgets('showFeatureTour insere sobre a tela e remove ao fechar', (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final results = <(bool, int)>[];
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('pt'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () => showFeatureTour(
                  context: context,
                  steps: const [low],
                  onClosed: (c, s) => results.add((c, s)),
                ),
                child: const Text('abrir'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('abrir'));
      await tester.pump();
      expect(find.text('Primeiro'), findsOneWidget);

      await tester.tap(find.text(pt.tourDoneButton));
      await tester.pump();
      expect(find.text('Primeiro'), findsNothing);
      expect(results, [(true, 0)]);
    });
  });

  group('tourBubbleLayout', () {
    const screen = Size(360, 800);

    test('balão centralizado no alvo e acima quando o alvo está embaixo', () {
      final layout = tourBubbleLayout(
        const Rect.fromLTWH(160, 740, 40, 40),
        screen,
      );
      expect(layout.above, isTrue);
      expect(layout.width, 260);
      expect(layout.left, 50);
      expect(layout.arrowX, closeTo(130, 0.001));
    });

    test('a seta não sai do balão quando o alvo está encostado na borda', () {
      final layout = tourBubbleLayout(
        const Rect.fromLTWH(0, 100, 40, 40),
        screen,
      );
      expect(layout.above, isFalse);
      expect(layout.left, 16);
      expect(layout.arrowX, greaterThanOrEqualTo(34));
    });

    test('balão não passa da borda direita da tela', () {
      final layout = tourBubbleLayout(
        const Rect.fromLTWH(320, 100, 40, 40),
        screen,
      );
      expect(layout.left + layout.width, lessThanOrEqualTo(360 - 16));
      expect(layout.arrowX, lessThanOrEqualTo(layout.width - 34));
    });

    test('largura é limitada a 260 em telas largas', () {
      final layout = tourBubbleLayout(
        const Rect.fromLTWH(100, 100, 40, 40),
        const Size(800, 900),
      );
      expect(layout.width, 260);
    });
  });
}
