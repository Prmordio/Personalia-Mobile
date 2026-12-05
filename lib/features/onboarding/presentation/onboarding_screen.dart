import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../state/onboarding_controller.dart';
import 'age_blocked_screen.dart';
import 'anamnesis_steps.dart';
import 'generating_workout_screen.dart';
import 'onboarding_paywall_step.dart';
import 'profile_form_step.dart';
import 'training_preferences_steps.dart';

/// Wizard de cadastro do app mobile (perfil + termos → anamnese → preferências de treino →
/// paywall) numa sequência de telas nativas. Sem CPF desde o ADR 0002.
/// Ao entrar, consulta GET /app/onboarding (via OnboardingController.resume) pra retomar do
/// passo certo, cobrindo o caso do usuário fechar o app no meio do cadastro.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(onboardingControllerProvider.notifier).resume();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingControllerProvider);

    if (!state.resumed) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (state.ageBlocked) return const AgeBlockedScreen();

    switch (state.step) {
      case OnboardingStep.name:
      case OnboardingStep.disclaimer:
      case OnboardingStep.gender:
      case OnboardingStep.birthDate:
      case OnboardingStep.weight:
      case OnboardingStep.height:
      case OnboardingStep.profileConfirmation:
        return const ProfileFormStep();
      case OnboardingStep.mainGoal:
        return const MainGoalStep();
      case OnboardingStep.healthConditions:
        return const HealthConditionsStep();
      case OnboardingStep.activityLevel:
        return const ActivityLevelStep();
      case OnboardingStep.anamnesisConfirmation:
        return const AnamnesisConfirmationStep();
      case OnboardingStep.trainingDuration:
        return const DurationRangeStep();
      case OnboardingStep.trainingDays:
        return const TrainingDaysStep();
      case OnboardingStep.gymTime:
        return const GymTimeStep();
      case OnboardingStep.cardio:
        return const CardioStep();
      case OnboardingStep.trainingFocus:
        return const TrainingFocusStep();
      case OnboardingStep.paywall:
        return const OnboardingPaywallStep();
      case OnboardingStep.generating:
        return const GeneratingWorkoutScreen();
      case OnboardingStep.done:
        // Treino gerado, paywall pulado ou compra pendente: a Home assume daqui.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (context.mounted) context.go('/home');
        });
        return const Scaffold(body: SizedBox.shrink());
    }
  }
}
