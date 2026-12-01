import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'support/app_driver.dart';
import 'support/backend.dart';
import 'support/e2e_env.dart';

/// Atualizar medidas em Relatórios › Medidas corporais (PUT /app/progress → PhysicalMetricLog).
/// Antes ficava no card "Sua Evolução" da Home, que saiu no redesign de 2026-11-30.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final backend = Backend();

  testWidgets('5. atualizar peso e altura em Medidas corporais', (tester) async {
    final driver = AppDriver(tester);
    await driver.launchLoggedOut();
    await driver.loginWithPassword(E2eEnv.seededEmail('measures'), E2eEnv.seededPassword);
    final l = driver.l10n;

    await driver.tapText(l.navReports, timeout: const Duration(seconds: 45));
    await driver.tapText(l.reportBody);
    await driver.tapText(l.measuresUpdateButton);
    // O botão da tela e o título do diálogo compartilham o mesmo texto ("Atualizar medidas"):
    // escopar ao AlertDialog evita falso positivo no waitFor e timeout no waitForGone.
    final dialogTitle = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.text(l.updateMeasuresTitle),
    );
    await driver.waitFor(dialogTitle);
    await driver.enterText(driver.fieldWithHint(l.weightLabel), '82.5');
    await driver.enterText(driver.fieldWithHint(l.heightLabel), '179');
    await driver.tapText(l.salvar);
    await driver.waitForGone(dialogTitle);

    // A tela recarrega o relatório com o peso novo ("82,5 kg" em pt) e mostra a data da
    // pesagem; o backend gravou as duas medidas.
    await driver.expectText(l.reportBodyUpdatedAt('').trim());
    // A altura só muda depois do PUT (o diálogo fecha antes): evita passar com dado antigo.
    await driver.expectText('179 cm');
    final token = await backend.login(E2eEnv.seededEmail('measures'), E2eEnv.seededPassword);
    final progress = await backend.get('/app/progress', token) as Map;
    expect(progress['currentWeight'], 82.5);
    expect(progress['currentHeight'], 179);
  });
}
