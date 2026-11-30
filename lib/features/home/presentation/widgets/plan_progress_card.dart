import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/locale/locale_controller.dart';
import '../../data/app_api.dart';
import '../../state/workout_generation_controller.dart';
import '../subscription_checkout.dart';

/// Dashboard do plano: treinos executados × planejados no ciclo de 3 meses (12 semanas × meta
/// semanal), assiduidade e o "gerar novo plano" quando o backend libera (ciclo concluído,
/// assinatura renovada ou plano ainda não iniciado — sempre até 3 gerações por mês).
class PlanProgressCard extends ConsumerWidget {
  const PlanProgressCard({super.key, this.isActive = true});
  final bool isActive;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progressAsync = ref.watch(planProgressProvider);
    return progressAsync.when(
      // O espaçamento inferior vive aqui para não sobrar gap na Home quando o card está oculto.
      data: (progress) => progress.hasPlan
          ? Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _PlanProgressContent(progress: progress, isActive: isActive),
            )
          : const SizedBox.shrink(),
      loading: () => const SizedBox.shrink(),
      error: (error, stackTrace) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text(context.l10n.errLoadPlanProgress),
          ),
        ),
      ),
    );
  }
}

class _PlanProgressContent extends ConsumerWidget {
  const _PlanProgressContent({required this.progress, required this.isActive});
  final PlanProgress progress;
  final bool isActive;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final completion = progress.plannedWorkouts > 0
        ? (progress.executedWorkouts / progress.plannedWorkouts).clamp(0.0, 1.0)
        : 0.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.planProgressTitle, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 4),
            Text(
              l.planProgressGoal(progress.trainingDaysPerWeek, progress.cycleWeeks),
              style: TextStyle(color: theme.colorScheme.outline, fontSize: 12),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: _Stat(
                    value: '${progress.executedWorkouts}/${progress.plannedWorkouts}',
                    label: l.planProgressCompletion(progress.completionPercentage),
                  ),
                ),
                _Stat(
                  value: progress.adherencePercentage != null ? '${progress.adherencePercentage}%' : '—',
                  label: l.planProgressAdherence,
                  alignEnd: true,
                  valueColor: _adherenceColor(progress.adherencePercentage),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(value: completion, minHeight: 8),
            ),
            const SizedBox(height: 8),
            Text(_cycleCaption(context), style: TextStyle(color: theme.colorScheme.outline, fontSize: 12)),
            if (isActive) _NewPlanSection(progress: progress),
          ],
        ),
      ),
    );
  }

  String _cycleCaption(BuildContext context) {
    final l = context.l10n;
    if (!progress.cycleStarted) return l.planProgressNotStarted;
    if (progress.cycleReached) return l.planProgressExpected(progress.expectedToDate);
    return '${l.planProgressExpected(progress.expectedToDate)} · ${l.planProgressDaysRemaining(progress.daysRemaining)}';
  }

  /// Verde ≥ 80%, âmbar ≥ 50%, vermelho abaixo — dá leitura rápida da constância.
  Color? _adherenceColor(int? adherence) {
    if (adherence == null) return null;
    if (adherence >= 80) return Colors.green;
    if (adherence >= 50) return Colors.amber.shade800;
    return Colors.red;
  }
}

class _NewPlanSection extends ConsumerWidget {
  const _NewPlanSection({required this.progress});
  final PlanProgress progress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final controller = ref.watch(workoutGenerationProvider.notifier);
    // O controller é global: um failed/timedOut da 1ª geração (NoWorkoutCard) não é deste card.
    final watched = ref.watch(workoutGenerationProvider);
    final status = controller.isReplacingPlan ? watched : WorkoutGenerationStatus.idle;
    final generating = status == WorkoutGenerationStatus.requesting || status == WorkoutGenerationStatus.generating;

    if (generating) {
      return Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Row(
          children: [
            const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2)),
            const SizedBox(width: 12),
            Expanded(child: Text(l.newPlanGenerating)),
          ],
        ),
      );
    }

    // Timeout: o novo plano ainda pode chegar — só reconsulta o status, nunca dispara outra geração.
    if (status == WorkoutGenerationStatus.timedOut) {
      return Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.noWorkoutTimedOutTitle),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: controller.checkAgain,
              child: Text(l.btnCheckAgain),
            ),
          ],
        ),
      );
    }

    // A falha só importa enquanto dá para tentar de novo; sem ação possível, some.
    final failed = status == WorkoutGenerationStatus.failed && progress.newPlanAllowed;
    final children = <Widget>[
      if (failed) ...[
        Text(l.newPlanFailed, style: TextStyle(color: Theme.of(context).colorScheme.error)),
        const SizedBox(height: 12),
      ],
    ];

    if (progress.newPlanAllowed) {
      final highlight = switch (progress.newPlanReason) {
        NewPlanReason.cycleCompleted => l.planProgressCycleDone,
        NewPlanReason.subscriptionRenewed => l.planProgressRenewed,
        _ => null,
      };
      final remaining = l.planProgressGenerationsLeft(progress.generationsRemaining, progress.generationsLimit);
      if (highlight != null) {
        children.addAll([
          Text(highlight, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          FilledButton(onPressed: () => _generate(context, ref), child: Text(l.newPlanButton)),
          const SizedBox(height: 4),
          Text(remaining, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        ]);
      } else if (progress.newPlanReason == NewPlanReason.notStarted) {
        // Ainda não treinou com este plano: pode trocar se não gostou.
        children.addAll([
          TextButton(onPressed: () => _generate(context, ref), child: Text(l.newPlanSwapButton)),
          Text(remaining, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        ]);
      }
    } else if (progress.newPlanReason == NewPlanReason.limit) {
      children.add(Text(l.newPlanLimitReached, style: const TextStyle(color: Colors.grey, fontSize: 12)));
    }

    if (children.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );
  }

  Future<void> _generate(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.newPlanConfirmTitle),
        content: Text(l.newPlanConfirmBody),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(l.cancelar)),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text(l.newPlanConfirmAction)),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final language = ref.read(localeProvider)?.languageCode ?? 'pt';
    final outcome = await ref
        .read(workoutGenerationProvider.notifier)
        .generate(language: language, replacingPlan: true);
    if (!context.mounted) return;

    switch (outcome) {
      case GenerateOutcome.subscriptionRequired:
        ref.invalidate(subscriptionProvider);
        await showSubscriptionRequiredDialog(context, ref);
      case GenerateOutcome.limitReached:
      case GenerateOutcome.cycleInProgress:
        ref.invalidate(planProgressProvider);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(outcome == GenerateOutcome.limitReached ? l.newPlanLimitReached : l.newPlanLocked),
        ));
      case GenerateOutcome.failed:
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.errCannotStartGeneration)));
      case GenerateOutcome.started:
      case GenerateOutcome.alreadyRunning:
        break;
    }
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, this.alignEnd = false, this.valueColor});
  final String value;
  final String label;
  final bool alignEnd;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: valueColor)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }
}
