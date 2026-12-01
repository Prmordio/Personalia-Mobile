import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/telemetry/app_telemetry.dart';
import '../data/app_api.dart';
import '../state/workout_generation_controller.dart';
import 'subscription_checkout.dart';

/// De onde veio a troca de plano (prop `source` de `plan_regenerate_confirmed`).
enum NewPlanSource {
  homeEvent('home_event'),
  planMenu('plan_menu');

  const NewPlanSource(this.analyticsName);
  final String analyticsName;
}

/// Feedback comum para o resultado de `WorkoutGenerationController.generate`, usado pela
/// 1ª geração (NoWorkoutCard) e pela troca de plano (Home e tela do plano).
Future<void> handleGenerateOutcome(
  BuildContext context,
  WidgetRef ref,
  GenerateOutcome outcome,
) async {
  final l = context.l10n;
  switch (outcome) {
    case GenerateOutcome.subscriptionRequired:
      ref.invalidate(subscriptionProvider);
      await showSubscriptionRequiredDialog(context, ref);
    case GenerateOutcome.limitReached:
    case GenerateOutcome.cycleInProgress:
      ref.invalidate(planProgressProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            outcome == GenerateOutcome.limitReached
                ? l.newPlanLimitReached
                : l.newPlanLocked,
          ),
        ),
      );
    case GenerateOutcome.failed:
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.errCannotStartGeneration)));
    case GenerateOutcome.started:
    case GenerateOutcome.alreadyRunning:
      break;
  }
}

/// Confirmação obrigatória e disparo da troca de plano.
Future<void> confirmAndGenerateNewPlan(
  BuildContext context,
  WidgetRef ref, {
  required NewPlanSource source,
}) async {
  final l = context.l10n;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l.newPlanConfirmTitle),
      content: Text(l.newPlanConfirmBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(l.cancelar),
        ),
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(l.newPlanConfirmAction),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;
  AppTelemetry.instance.event('plan_regenerate_confirmed', {
    'source': source.analyticsName,
  });

  final language = ref.read(localeProvider)?.languageCode ?? 'pt';
  final outcome = await ref
      .read(workoutGenerationProvider.notifier)
      .generate(language: language, replacingPlan: true);
  if (!context.mounted) return;
  await handleGenerateOutcome(context, ref, outcome);
}

/// Status da troca de plano em andamento. O controller é global: um failed/timedOut da 1ª
/// geração (NoWorkoutCard) não pertence à troca de plano e vira `idle` aqui.
WorkoutGenerationStatus watchReplacementStatus(WidgetRef ref) {
  final status = ref.watch(workoutGenerationProvider);
  return ref.watch(workoutGenerationProvider.notifier).isReplacingPlan
      ? status
      : WorkoutGenerationStatus.idle;
}

/// Gerando / timeout / falha da troca de plano. `null` quando não há nada a mostrar.
class NewPlanStatusView extends ConsumerWidget {
  const NewPlanStatusView({
    super.key,
    required this.status,
    this.showHint = false,
  });
  final WorkoutGenerationStatus status;

  /// Subtítulo "pode levar alguns minutos" (banner da tela do plano).
  final bool showHint;

  static bool isVisible(WorkoutGenerationStatus status) =>
      status != WorkoutGenerationStatus.idle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    switch (status) {
      case WorkoutGenerationStatus.requesting:
      case WorkoutGenerationStatus.generating:
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(
              height: 18,
              width: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.newPlanGenerating,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  if (showHint)
                    Text(
                      l.newPlanGeneratingHint,
                      style: TextStyle(
                        color: scheme.onSurfaceVariant,
                        fontSize: 13,
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      // Timeout: o novo plano ainda pode chegar — só reconsulta, nunca dispara outra geração.
      case WorkoutGenerationStatus.timedOut:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.noWorkoutTimedOutTitle),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: ref
                  .read(workoutGenerationProvider.notifier)
                  .checkAgain,
              child: Text(l.btnCheckAgain),
            ),
          ],
        );
      case WorkoutGenerationStatus.failed:
        return Text(l.newPlanFailed, style: TextStyle(color: scheme.error));
      case WorkoutGenerationStatus.idle:
        return const SizedBox.shrink();
    }
  }
}
