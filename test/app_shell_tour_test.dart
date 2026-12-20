import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personalia_app/core/remote_config/feature_flags.dart';
import 'package:personalia_app/core/widgets/app_shell.dart';
import 'package:personalia_app/features/feature_tour/state/feature_tour_store.dart';
import 'package:personalia_app/features/home/state/feature_access.dart';
import 'package:personalia_app/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _seenKey = 'feature_tour_seen_v1';

final _pt = lookupAppLocalizations(const Locale('pt'));

Future<ProviderContainer> _pumpShell(
  WidgetTester tester, {
  required bool subscribed,
  required bool seen,
}) async {
  SharedPreferences.setMockInitialValues({if (seen) _seenKey: true});
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      featureAccessProvider.overrideWithValue(subscribed),
      featureFlagsProvider.overrideWithValue(const FeatureFlags()),
      featureTourStoreProvider.overrideWith(
        (ref) async => FeatureTourStore(prefs),
      ),
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: const Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const AppShell(
          currentLocation: '/home',
          child: SizedBox.expand(),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

void main() {
  testWidgets('assinante vê o tour uma vez, passo a passo, e depois ele não volta', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pumpShell(tester, subscribed: true, seen: false);

    // Início, Relatórios, Menu e FAB do assistente.
    expect(find.text(_pt.tourHomeBody), findsOneWidget);
    await tester.tap(find.text(_pt.tourNextButton));
    await tester.pumpAndSettle();
    expect(find.text(_pt.tourReportsBody), findsOneWidget);
    await tester.tap(find.text(_pt.tourNextButton));
    await tester.pumpAndSettle();
    expect(find.text(_pt.tourMenuBody), findsOneWidget);
    await tester.tap(find.text(_pt.tourNextButton));
    await tester.pumpAndSettle();
    expect(find.text(_pt.tourAssistantBody), findsOneWidget);
    await tester.tap(find.text(_pt.tourDoneButton));
    await tester.pumpAndSettle();

    expect(find.text(_pt.tourHomeBody), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(_seenKey), isTrue);

    // Nova montagem da tela com o flag já salvo: sem tour automático.
    await _pumpShell(tester, subscribed: true, seen: true);
    expect(find.text(_pt.tourHomeBody), findsNothing);
  });

  testWidgets('quem não assina vê só o passo da Início e a aba bloqueada não responde', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pumpShell(tester, subscribed: false, seen: false);

    expect(find.text(_pt.tourHomeBody), findsOneWidget);
    expect(find.text(_pt.tourReportsBody), findsNothing);
    await tester.tap(find.text(_pt.tourDoneButton));
    await tester.pumpAndSettle();

    // Toque em aba bloqueada: registra o clique e não navega (sem GoRouter no teste).
    await tester.tap(find.byIcon(Icons.bar_chart));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('"Ver tutorial de novo" abre o tour mesmo já visto', (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final container = await _pumpShell(tester, subscribed: true, seen: true);
    expect(find.text(_pt.tourHomeBody), findsNothing);

    container.read(featureTourReplayProvider.notifier).state++;
    await tester.pumpAndSettle();
    expect(find.text(_pt.tourHomeBody), findsOneWidget);

    await tester.tap(find.text(_pt.tourSkipButton));
    await tester.pumpAndSettle();
    expect(find.text(_pt.tourHomeBody), findsNothing);
  });
}
