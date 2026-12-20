import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personalia_app/features/feature_tour/presentation/screen_tour.dart';
import 'package:personalia_app/features/feature_tour/state/feature_tour_store.dart';
import 'package:personalia_app/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _pt = lookupAppLocalizations(const Locale('pt'));

Future<FeatureTourStore> _store(Map<String, Object> seed) async {
  SharedPreferences.setMockInitialValues(seed);
  return FeatureTourStore(await SharedPreferences.getInstance());
}

void main() {
  group('FeatureTourStore por tour', () {
    test('o tour da Início mantém a chave original', () {
      expect(
        FeatureTourStore.keyFor(shellTourId),
        'feature_tour_seen_v1',
      );
      expect(
        FeatureTourStore.keyFor(workoutListTourId),
        'feature_tour_seen_v1_workout_list',
      );
    });

    test('cada tour tem seu próprio flag', () async {
      final store = await _store({});
      await store.markSeen(workoutListTourId);
      expect(store.seen(workoutListTourId), isTrue);
      expect(store.seen(workoutExecutionTourId), isFalse);
      expect(store.seen(), isFalse);
    });
  });

  testWidgets('rectOfKey é null para uma chave que não está montada', (tester) async {
    expect(rectOfKey(GlobalKey()), isNull);
  });

  testWidgets('abre com os alvos montados e marca como visto ao concluir', (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final store = await _store({});
    final tour = ScreenTour(workoutListTourId);
    final first = GlobalKey();
    final second = GlobalKey();
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (c) {
            context = c;
            return Scaffold(
              body: Column(
                children: [
                  SizedBox(key: first, height: 50, width: 100),
                  SizedBox(key: second, height: 50, width: 100),
                ],
              ),
            );
          },
        ),
      ),
    );

    final steps = [
      ScreenTourStep(target: first, name: 'a', title: 'Título A', body: 'Corpo A'),
      ScreenTourStep(target: second, name: 'b', title: 'Título B', body: 'Corpo B'),
    ];
    final opened = tour.start(context, steps: steps, source: 'help', store: store);
    await tester.pumpAndSettle();
    expect(await opened, isTrue);
    expect(tour.isOpen, isTrue);
    expect(find.text('Corpo A'), findsOneWidget);

    // Um segundo pedido com o tour aberto não empilha outro.
    expect(
      await tour.start(context, steps: steps, source: 'help', store: store),
      isFalse,
    );

    await tester.tap(find.text(_pt.tourNextButton));
    await tester.pumpAndSettle();
    expect(find.text('Corpo B'), findsOneWidget);
    await tester.tap(find.text(_pt.tourDoneButton));
    await tester.pumpAndSettle();

    expect(tour.isOpen, isFalse);
    expect(store.seen(workoutListTourId), isTrue);
  });

  testWidgets('não abre quando nenhum alvo está montado', (tester) async {
    final store = await _store({});
    final tour = ScreenTour(workoutExecutionTourId);
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (c) {
            context = c;
            return const Scaffold(body: SizedBox());
          },
        ),
      ),
    );

    final result = await tour.start(
      context,
      steps: [
        ScreenTourStep(target: GlobalKey(), name: 'x', title: 'X', body: 'Y'),
      ],
      source: 'help',
      store: store,
    );
    expect(result, isFalse);
    expect(tour.isOpen, isFalse);
    expect(store.seen(workoutExecutionTourId), isFalse);
  });

  testWidgets('automático abre uma vez, e não abre quando já foi visto', (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final key = GlobalKey();
    late BuildContext context;
    Widget app() => MaterialApp(
      locale: const Locale('pt'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (c) {
          context = c;
          return Scaffold(body: SizedBox(key: key, height: 50, width: 100));
        },
      ),
    );
    final steps = [
      ScreenTourStep(target: key, name: 'a', title: 'Auto', body: 'Corpo auto'),
    ];

    // Já visto: nada acontece.
    final seenStore = await _store({'feature_tour_seen_v1_workout_list': true});
    final seenTour = ScreenTour(workoutListTourId);
    await tester.pumpWidget(app());
    seenTour.maybeAuto(context, steps: () => steps, store: seenStore);
    await tester.pumpAndSettle();
    expect(find.text('Corpo auto'), findsNothing);

    // Não visto: abre sozinho depois do frame.
    final store = await _store({});
    final tour = ScreenTour(workoutListTourId);
    await tester.pumpWidget(app());
    tour.maybeAuto(context, steps: () => steps, store: store);
    await tester.pumpAndSettle();
    expect(find.text('Corpo auto'), findsOneWidget);

    // Chamar de novo com o tour aberto não cria outro.
    tour.maybeAuto(context, steps: () => steps, store: store);
    await tester.pumpAndSettle();
    expect(find.text('Corpo auto'), findsOneWidget);
  });
}
