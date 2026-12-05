import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personalia_app/features/home/data/app_api.dart';
import 'package:personalia_app/features/onboarding/data/onboarding_api.dart';
import 'package:personalia_app/features/onboarding/presentation/anamnesis_steps.dart';
import 'package:personalia_app/features/onboarding/state/onboarding_controller.dart';
import 'package:personalia_app/l10n/app_localizations.dart';

void main() {
  testWidgets(
    'leaving the health step without opening the text fields does not throw',
    (tester) async {
      final controller = OnboardingController(OnboardingApi(Dio()), AppApi(Dio()));
      // "Não" nas duas perguntas: os campos de texto nunca chegam a ser exibidos.
      controller.state = const OnboardingState(
        resumed: true,
        hasDiseases: false,
        hasPhysicalLimitations: false,
        step: OnboardingStep.healthConditions,
      );
      final container = ProviderContainer(
        overrides: [onboardingControllerProvider.overrideWith((ref) => controller)],
      );
      try {
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: HealthConditionsStep(),
            ),
          ),
        );
        expect(find.byType(TextField), findsNothing);

        // Sair da tela (ex.: Continuar → nível de atividade) descarta o State.
        await tester.pumpWidget(const SizedBox.shrink());

        expect(tester.takeException(), isNull);
      } finally {
        container.dispose();
      }
    },
  );

  testWidgets('health notice appears once, above the first field answered "Sim"', (
    tester,
  ) async {
    final controller = OnboardingController(OnboardingApi(Dio()), AppApi(Dio()));
    controller.state = const OnboardingState(
      resumed: true,
      step: OnboardingStep.healthConditions,
    );
    final container = ProviderContainer(
      overrides: [onboardingControllerProvider.overrideWith((ref) => controller)],
    );
    const notice = Key('health-red-flag-notice');
    try {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: HealthConditionsStep(),
          ),
        ),
      );
      expect(find.byKey(notice), findsNothing);

      // Só limitações = "Sim": o aviso fica acima do campo de limitações.
      controller.setHasLimitations(true);
      await tester.pump();
      expect(find.byKey(notice), findsOneWidget);
      final field = find.byType(TextField);
      expect(field, findsOneWidget);
      expect(
        tester.getRect(find.byKey(notice)).bottom,
        lessThanOrEqualTo(tester.getRect(field).top),
      );

      // As duas "Sim": continua um aviso só, agora acima do 1º campo (doenças).
      controller.setHasDiseases(true);
      await tester.pump();
      expect(find.byKey(notice), findsOneWidget);
      expect(find.byType(TextField), findsNWidgets(2));
      expect(
        tester.getRect(find.byKey(notice)).bottom,
        lessThanOrEqualTo(tester.getRect(find.byType(TextField).first).top),
      );

      // Volta a "Não" nas duas: o aviso some (não bloqueia nada).
      controller.setHasDiseases(false);
      controller.setHasLimitations(false);
      await tester.pump();
      expect(find.byKey(notice), findsNothing);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      container.dispose();
    }
  });
}
