import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../paywall/presentation/paywall_screen.dart';
import '../state/onboarding_controller.dart';

/// Último passo do onboarding: o paywall com o resumo das preferências recém-salvas.
/// Compra verificada → gera o treino; pendente ou "Agora não" → Home, sem gerar.
class OnboardingPaywallStep extends ConsumerWidget {
  const OnboardingPaywallStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingControllerProvider);
    final controller = ref.read(onboardingControllerProvider.notifier);
    final l = context.l10n;
    final focus = switch (state.trainingFocus) {
      'superior' => l.focusUpper,
      'inferior' => l.focusLower,
      'corpo_todo' => l.focusFullBody,
      _ => null,
    };
    final days = state.trainingDaysPerWeek;
    final minutes = state.maxTrainingDuration;
    return PaywallScreen(
      // Recriado quando a origem muda (ex.: volta por `subscription_required`).
      key: ValueKey(state.paywallSource),
      source: state.paywallSource,
      summary: focus == null || days == null || minutes == null
          ? null
          : PaywallSummary(
              daysPerWeek: days,
              focusLabel: focus,
              minutes: minutes,
            ),
      onPurchased: controller.proceedToGenerate,
      onDismiss: controller.skipPaywall,
      onPending: controller.purchasePending,
    );
  }
}
