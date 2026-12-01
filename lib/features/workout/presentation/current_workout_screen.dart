import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/telemetry/app_telemetry.dart';
import '../../../core/theme/app_theme.dart';
import '../../home/data/app_api.dart';
import '../../home/domain/plan_cycle_week.dart';
import '../../home/presentation/new_plan_flow.dart';
import '../../home/state/workout_generation_controller.dart';
import '../../reports/data/reports_api.dart';
import '../../reports/presentation/widgets/report_scaffold.dart';
import 'widgets/exercise_list.dart';
import 'widgets/exercise_thumbnail.dart';

class CurrentWorkoutScreen extends ConsumerWidget {
  const CurrentWorkoutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workoutAsync = ref.watch(currentWorkoutProvider);

    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.currentWorkoutTitle),
        actions: [
          if (workoutAsync.asData?.value != null) const _PlanMenuButton(),
        ],
      ),
      body: workoutAsync.when(
        data: (workout) {
          if (workout == null) {
            return Center(child: Text(l.currentWorkoutNoWorkout));
          }
          final trainingDays = workout.days
              .where((d) => d.exercises.isNotEmpty)
              .length;
          final totalExercises = workout.days.fold<int>(
            0,
            (sum, d) => sum + d.exercises.length,
          );
          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(currentWorkoutProvider);
              ref.invalidate(planProgressProvider);
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const _GenerationBanner(),
                Card(
                  color: AppColors.blue,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.currentWorkoutPlanLabel,
                          style: const TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          workout.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l.currentWorkoutDaysExercises(
                            trainingDays,
                            totalExercises,
                          ),
                          style: const TextStyle(color: Colors.white),
                        ),
                        const _CycleProgress(),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                for (final day in workout.days) _DayCard(day: day),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) =>
            Center(child: Text(l.errLoadCurrentWorkout)),
      ),
    );
  }
}

class _DayCard extends StatelessWidget {
  const _DayCard({required this.day});
  final WorkoutDay day;

  @override
  Widget build(BuildContext context) {
    final preview = day.exercises.take(4).toList();
    final hasCardio = day.exercises.any(isCardioExercise);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/workout/day', extra: day),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      day.dayName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                day.exercises.isEmpty
                    ? context.l10n.dayRecovery
                    : hasCardio
                    ? context.l10n.exercisesCountWithCardio(
                        day.exercises.length,
                      )
                    : context.l10n.exercisesCountLabel(day.exercises.length),
                style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
              if (preview.isNotEmpty) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    for (final ex in preview) ...[
                      ExerciseThumbnail(
                        exerciseName: ex.nome,
                        size: 52,
                        isCardio: isCardioExercise(ex),
                      ),
                      const SizedBox(width: 8),
                    ],
                    if (day.exercises.length > preview.length)
                      Text(
                        '+${day.exercises.length - preview.length}',
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  preview.map((e) => e.nome).join(' · '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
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

/// Progresso do ciclo no cabeçalho azul: semana, barra, treinos e assiduidade (com texto,
/// não só cor). Antes do primeiro treino mostra só que o ciclo ainda não começou.
class _CycleProgress extends ConsumerWidget {
  const _CycleProgress();

  static String adherenceLevel(int pct) =>
      pct >= 80 ? 'good' : (pct >= 50 ? 'ok' : 'low');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(planProgressProvider).asData?.value;
    if (progress == null || !progress.hasPlan) return const SizedBox.shrink();
    final l = context.l10n;
    const muted = TextStyle(color: Colors.white70);
    final cycleWeek = resolvePlanCycleWeek(progress, now: DateTime.now());
    if (cycleWeek is PlanCycleNotStarted) {
      return Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Text(l.planProgressNotStarted, style: muted),
      );
    }
    final completion = progress.plannedWorkouts > 0
        ? (progress.executedWorkouts / progress.plannedWorkouts).clamp(0.0, 1.0)
        : 0.0;
    final adherence = progress.adherencePercentage;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            switch (cycleWeek) {
              PlanCycleInWeek(:final week, :final total) => l.planProgressWeek(
                week,
                total,
              ),
              _ => l.homeWeekPlanDone,
            },
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: completion,
              minHeight: 6,
              color: Colors.white,
              backgroundColor: Colors.white24,
              semanticsLabel: l.planProgressCount(
                progress.executedWorkouts,
                progress.plannedWorkouts,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l.planProgressCount(
              progress.executedWorkouts,
              progress.plannedWorkouts,
            ),
            style: muted,
          ),
          if (adherence != null)
            Text(
              l.planAdherenceSummary(
                l.planProgressAdherence,
                adherence,
                l.planAdherenceLevel(adherenceLevel(adherence)),
              ),
              style: muted,
            ),
        ],
      ),
    );
  }
}

/// Troca de plano em andamento (gerando / timeout / falha) no topo da lista.
class _GenerationBanner extends ConsumerWidget {
  const _GenerationBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = watchReplacementStatus(ref);
    final allowed =
        ref.watch(planProgressProvider).asData?.value.newPlanAllowed ?? false;
    // A falha só importa enquanto dá para tentar de novo.
    final hidden =
        status == WorkoutGenerationStatus.idle ||
        (status == WorkoutGenerationStatus.failed && !allowed);
    if (hidden) return const SizedBox.shrink();
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: Theme.of(context).colorScheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: NewPlanStatusView(status: status, showHint: true),
      ),
    );
  }
}

enum _PlanMenuAction { regenerate, downloadPdf }

/// ⋮ do plano: "Gerar outro plano" (com a cota ou o motivo do bloqueio) e "Baixar plano em
/// PDF". Menu no Android, action sheet nativo no iOS.
class _PlanMenuButton extends ConsumerWidget {
  const _PlanMenuButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final progress = ref.watch(planProgressProvider).asData?.value;
    final busy = ref.watch(workoutGenerationProvider.notifier).isBusy;
    ref.watch(workoutGenerationProvider);
    final enabled = progress != null && progress.newPlanAllowed && !busy;
    final reason = _regenerateSubtitle(l, progress, enabled: enabled, busy: busy);

    void onSelected(_PlanMenuAction action) {
      switch (action) {
        case _PlanMenuAction.regenerate:
          confirmAndGenerateNewPlan(
            context,
            ref,
            source: NewPlanSource.planMenu,
          );
        case _PlanMenuAction.downloadPdf:
          sharePdfReport(context, ref, ReportPdf.plan);
      }
    }

    void reportOpened() => AppTelemetry.instance.event('plan_menu_opened', {
      'regenerate_enabled': enabled,
    });

    if (Theme.of(context).platform == TargetPlatform.iOS) {
      return IconButton(
        tooltip: l.planMenuTooltip,
        icon: const Icon(Icons.more_vert),
        onPressed: () async {
          reportOpened();
          final action = await showCupertinoModalPopup<_PlanMenuAction>(
            context: context,
            builder: (sheetContext) => CupertinoActionSheet(
              // No iOS o item desabilitado não aparece como ação: o motivo vai na mensagem.
              message: enabled || reason == null ? null : Text(reason),
              actions: [
                if (enabled)
                  CupertinoActionSheetAction(
                    onPressed: () =>
                        Navigator.of(sheetContext)
                            .pop(_PlanMenuAction.regenerate),
                    child: Text(l.planMenuRegenerate),
                  ),
                CupertinoActionSheetAction(
                  onPressed: () =>
                      Navigator.of(sheetContext)
                          .pop(_PlanMenuAction.downloadPdf),
                  child: Text(l.planMenuDownloadPdf),
                ),
              ],
              cancelButton: CupertinoActionSheetAction(
                onPressed: () => Navigator.of(sheetContext).pop(),
                child: Text(l.cancelar),
              ),
            ),
          );
          if (action != null && context.mounted) onSelected(action);
        },
      );
    }

    return PopupMenuButton<_PlanMenuAction>(
      tooltip: l.planMenuTooltip,
      icon: const Icon(Icons.more_vert),
      onOpened: reportOpened,
      onSelected: onSelected,
      itemBuilder: (_) => [
        PopupMenuItem(
          value: _PlanMenuAction.regenerate,
          enabled: enabled,
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            enabled: enabled,
            leading: const Icon(Icons.autorenew),
            title: Text(l.planMenuRegenerate),
            subtitle: reason == null ? null : Text(reason),
          ),
        ),
        PopupMenuItem(
          value: _PlanMenuAction.downloadPdf,
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.picture_as_pdf_outlined),
            title: Text(l.planMenuDownloadPdf),
          ),
        ),
      ],
    );
  }

  /// Habilitado: a cota do mês. Desabilitado: por que ainda não dá.
  static String? _regenerateSubtitle(
    AppLocalizations l,
    PlanProgress? progress, {
    required bool enabled,
    required bool busy,
  }) {
    // Desabilitado porque já está gerando: o motivo não é o ciclo nem a cota.
    if (busy) return l.newPlanGenerating;
    if (progress == null) return null;
    if (enabled) {
      return l.planProgressGenerationsLeft(progress.generationsRemaining, progress.generationsLimit);
    }
    if (progress.newPlanReason == NewPlanReason.limit) return l.newPlanLimitReached;
    return l.newPlanLockedShort;
  }
}
