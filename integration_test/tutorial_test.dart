import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:personalia_app/features/feature_tour/presentation/feature_tour_overlay.dart';

import 'support/app_driver.dart';
import 'support/e2e_env.dart';

/// Tutorial do primeiro uso: tour da Início, da lista do treino e da execução, abertos sozinhos,
/// uma vez cada. Os demais arquivos rodam com os tours já vistos (AppDriver.launchLoggedOut).
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('9. tutorial — os tours abrem no primeiro uso e não voltam', (tester) async {
    final driver = AppDriver(tester);
    await driver.launchLoggedOut(clearWorkoutSessions: true, showTours: true);
    await driver.loginWithPassword(
      E2eEnv.seededEmail('tutorial'),
      E2eEnv.seededPassword,
      onLoggedIn: () {
        final l = driver.l10n;
        return driver.completeTour([l.tourHomeTitle, l.tourReportsTitle, l.tourMenuTitle]);
      },
    );
    final l = driver.l10n;

    await driver.tapText(l.workoutStart, timeout: const Duration(seconds: 45));
    await driver.completeTour([l.workoutTourExecuteTitle, l.workoutTourSwapTitle]);

    // A primeira execução abre a tela de exemplo com o tour e volta sozinha ao terminar.
    await driver.tapText('Supino reto');
    await driver.completeTour([
      l.executionTourSetsTitle,
      l.executionTourTimerTitle,
      l.executionTourWeightTitle,
    ]);
    await driver.waitForGone(find.text(l.tutorialExecutionNotice));
    await driver.waitFor(find.text(l.restBtnStartRest));

    // Já vistos: nada reabre ao voltar para a lista e entrar de novo no exercício.
    // Não usar tester.pageBack(): ele procura o tooltip "Back" e o app está no idioma do celular.
    await driver.tester.tap(driver.onTopRoute(find.byType(BackButton)));
    await driver.waitForGone(find.text(l.restBtnStartRest));
    await driver.tapText('Supino reto');
    await driver.waitFor(find.text(l.restBtnStartRest));
    await driver.idle(const Duration(seconds: 2));
    expect(find.byType(FeatureTourOverlay), findsNothing);
    expect(find.text(l.tutorialExecutionNotice), findsNothing);
  });
}
