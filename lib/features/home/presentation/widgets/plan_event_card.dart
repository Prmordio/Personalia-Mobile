import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/telemetry/app_telemetry.dart';
import '../../data/app_api.dart';
import '../../state/workout_generation_controller.dart';
import '../new_plan_flow.dart';

/// Ciclo concluído ou assinatura renovada: o novo plano é liberado na Home. A troca "não
/// gostei" fica no ⋮ da tela do plano.
bool isPlanEventEligible(PlanProgress progress) =>
    progress.newPlanAllowed && _isEventReason(progress);

/// Só ciclo concluído / assinatura renovada são eventos da Home; a troca "não gostei"
/// (plano ainda não iniciado) gera pela tela do plano e não pode anunciar ciclo concluído.
bool _isEventReason(PlanProgress progress) =>
    progress.hasPlan &&
    (progress.newPlanReason == NewPlanReason.cycleCompleted ||
        progress.newPlanReason == NewPlanReason.subscriptionRenewed);

/// Card de evento acima do hero. Fica visível enquanto a troca está gerando, mesmo que o
/// plano já tenha deixado de ser elegível.
class PlanEventCard extends ConsumerWidget {
  const PlanEventCard({super.key, this.isActive = true});
  final bool isActive;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!isActive) return const SizedBox.shrink();
    final progress = ref.watch(planProgressProvider).asData?.value;
    final status = watchReplacementStatus(ref);
    final eligible = progress != null && isPlanEventEligible(progress);
    final busy =
        status == WorkoutGenerationStatus.requesting ||
        status == WorkoutGenerationStatus.generating ||
        status == WorkoutGenerationStatus.timedOut;
    if (progress == null || !_isEventReason(progress) || (!eligible && !busy)) {
      return const SizedBox.shrink();
    }

    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final renewed = progress.newPlanReason == NewPlanReason.subscriptionRenewed;
    final showFailure = status == WorkoutGenerationStatus.failed && eligible;

    // O espaço inferior vive aqui para não sobrar gap na Home quando o card some.
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Card(
        color: scheme.secondaryContainer,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  ExcludeSemantics(
                    child: Icon(
                      renewed ? Icons.autorenew : Icons.emoji_events_outlined,
                      size: 16,
                      color: scheme.onSecondaryContainer,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      (renewed ? l.homeLockedOverline : l.homeCycleDoneOverline)
                          .toUpperCase(),
                      style: TextStyle(
                        color: scheme.onSecondaryContainer,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                renewed
                    ? l.planProgressRenewed
                    : l.homeCycleDoneTitle(progress.cycleWeeks),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: scheme.onSecondaryContainer,
                ),
              ),
              if (!renewed)
                Text(
                  l.homeCycleDoneBody,
                  style: TextStyle(color: scheme.onSecondaryContainer),
                ),
              const SizedBox(height: 16),
              if (busy)
                NewPlanStatusView(status: status)
              else ...[
                if (showFailure) ...[
                  NewPlanStatusView(status: status),
                  const SizedBox(height: 12),
                ],
                FilledButton.tonal(
                  onPressed: () {
                    AppTelemetry.instance.event('home_new_plan_tapped', {
                      'reason': renewed
                          ? 'subscription_renewed'
                          : 'cycle_completed',
                    });
                    confirmAndGenerateNewPlan(
                      context,
                      ref,
                      source: NewPlanSource.homeEvent,
                    );
                  },
                  child: Text(l.newPlanButton),
                ),
                const SizedBox(height: 4),
                Text(
                  l.planProgressGenerationsLeft(
                    progress.generationsRemaining,
                    progress.generationsLimit,
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: scheme.onSecondaryContainer,
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
