import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personalia_app/features/feature_tour/state/feature_tour_store.dart';
import 'package:personalia_app/features/workout/presentation/execution_tutorial_screen.dart';
import 'package:personalia_app/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _pt = lookupAppLocalizations(const Locale('pt'));

Future<SharedPreferences> _pumpWith(WidgetTester tester, Widget home) async {
  tester.view.physicalSize = const Size(400, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        featureTourStoreProvider.overrideWith(
          (ref) async => FeatureTourStore(prefs),
        ),
      ],
      child: MaterialApp(
        locale: const Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ),
  );
  return prefs;
}

void main() {
  testWidgets(
    'abre o tutorial sozinho, mostra os três balões e marca como visto',
    (tester) async {
      final prefs = await _pumpWith(
        tester,
        const ExecutionTutorialScreen(source: 'menu'),
      );
      await tester.pumpAndSettle();

      expect(find.text(_pt.executionTourSetsBody), findsOneWidget);
      await tester.tap(find.text(_pt.tourNextButton));
      await tester.pumpAndSettle();
      expect(find.text(_pt.executionTourTimerBody), findsOneWidget);
      await tester.tap(find.text(_pt.tourNextButton));
      await tester.pumpAndSettle();
      expect(find.text(_pt.executionTourWeightBody), findsOneWidget);
      await tester.tap(find.text(_pt.tourDoneButton));
      await tester.pumpAndSettle();

      expect(FeatureTourStore(prefs).seen(workoutExecutionTourId), isTrue);
      // Modo manual: a tela de exemplo continua aberta.
      expect(find.text(_pt.tutorialExecutionNotice), findsOneWidget);
    },
  );

  testWidgets(
    'no modo automático, fechar o tutorial volta para a tela anterior',
    (tester) async {
      await _pumpWith(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const ExecutionTutorialScreen(
                  source: 'auto',
                  returnWhenDone: true,
                ),
              ),
            ),
            child: const Text('abrir'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      expect(find.text(_pt.executionTourSetsBody), findsOneWidget);

      await tester.tap(find.text(_pt.tourSkipButton));
      await tester.pumpAndSettle();
      expect(find.text(_pt.tutorialExecutionNotice), findsNothing);
      expect(find.text('abrir'), findsOneWidget);
    },
  );
}
