import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/telemetry/app_telemetry.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../workout/presentation/workout_session_actions.dart';
import '../../../workout/state/active_workout_session.dart';
import '../../../workout/state/completed_workout_session.dart';
import '../../../workout/state/rest_timer_controller.dart';
import '../../../workout/state/workout_session_cache.dart';
import '../../data/app_api.dart';
import '../../domain/home_hero_state.dart';
import '../../state/today_workout_override.dart';

/// Situação do treino de hoje derivada da sessão local, do cache e do último treino salvo
/// (mesma regra do antigo StartWorkoutCard).
class TodaySessionStatus {
  const TodaySessionStatus({
    required this.inProgress,
    required this.completedInSession,
    required this.completedFromDb,
  });
  final bool inProgress;
  final bool completedInSession;
  final bool completedFromDb;

  bool get doneToday => !inProgress && (completedInSession || completedFromDb);
}

TodaySessionStatus watchTodaySessionStatus(WidgetRef ref, TodayWorkout? today) {
  final session = ref.watch(activeWorkoutSessionProvider);
  final completed = ref.watch(completedWorkoutSessionProvider);
  final lastWorkout = ref.watch(lastWorkoutProvider).asData?.value;
  final cached = ref.read(workoutSessionCacheProvider).active;
  return TodaySessionStatus(
    inProgress:
        cached != null ||
        (session != null && today != null && session.dayName == today.dayName),
    // Sem o treino de hoje (offline) a sessão concluída hoje basta.
    completedInSession:
        completed != null &&
        completed.isToday() &&
        (today == null || completed.dayName == today.dayName),
    completedFromDb: lastWorkout != null && lastWorkout.isToday,
  );
}

/// Hero da Home: "Treino de hoje" em todos os estados (a fazer, em andamento, concluído,
/// descanso e bloqueado). [plan] é `null` offline (sem "Trocar"/"Treinar novamente").
class TodayWorkoutCard extends ConsumerWidget {
  const TodayWorkoutCard({
    super.key,
    required this.todayAsync,
    required this.plan,
    this.isActive = true,
  });
  final AsyncValue<TodayWorkout> todayAsync;
  final CurrentWorkout? plan;
  final bool isActive;

  static String formatDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes % 60;
    if (h > 0) return '${h}h ${m.toString().padLeft(2, '0')}min';
    return '${m}min';
  }

  /// Próximo dia de treino na rotação (pula descanso), a partir do último treino feito.
  static WorkoutDay? nextTrainingDay(CurrentWorkout plan, String? lastDayName) {
    final nonRest = plan.days
        .where((d) => !d.dayName.toLowerCase().contains('descanso'))
        .toList();
    final days = nonRest.isNotEmpty ? nonRest : plan.days;
    if (days.isEmpty) return null;
    final index = days.indexWhere((d) => d.dayName == lastDayName);
    return days[index >= 0 ? (index + 1) % days.length : 0];
  }

  /// "Trocar treino" / "Treinar mesmo assim": escolher outro dia do plano para hoje.
  Future<void> _chooseDay(
    BuildContext context,
    WidgetRef ref,
    CurrentWorkout plan,
  ) async {
    AppTelemetry.instance.event('home_switch_workout_opened');
    final current = todayAsync.asData?.value.dayName;
    final chosen = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                context.l10n.chooseWorkoutDayTitle,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
            for (final day in plan.days)
              ListTile(
                title: Text(day.dayName),
                subtitle: Text(
                  context.l10n.exercisesCount(day.exercises.length),
                ),
                trailing: day.dayName == current
                    ? Icon(
                        Icons.check,
                        color: Theme.of(sheetContext).colorScheme.secondary,
                      )
                    : null,
                onTap: () => Navigator.of(sheetContext).pop(day.dayName),
              ),
          ],
        ),
      ),
    );
    if (chosen == null || chosen == current) return;
    ref.read(todayDayOverrideProvider.notifier).state = TodayDayOverride(
      dayName: chosen,
      date: DateTime.now(),
    );
    if (context.mounted) context.push('/workout/today');
  }

  void _resetAndTrainAgain(
    BuildContext context,
    WidgetRef ref,
    TodayWorkout today,
    CurrentWorkout plan,
  ) {
    for (final ex in today.exercises) {
      final key = (
        ex.nome,
        parseRestSeconds(ex.descanso),
        parseSetsCount(ex.series),
      );
      ref.read(restTimerProvider(key).notifier).resetForNewSession();
    }
    // Prioriza a sessão concluída em memória (mais recente que o cache do lastWorkoutProvider).
    final completedSession = ref.read(completedWorkoutSessionProvider);
    final lastWorkout = ref.read(lastWorkoutProvider).asData?.value;
    final lastDayName =
        completedSession?.dayName ?? lastWorkout?.dayName ?? today.dayName;
    final nextDay = nextTrainingDay(plan, lastDayName);
    if (nextDay == null) return;

    ref.read(todayDayOverrideProvider.notifier).state = TodayDayOverride(
      dayName: nextDay.dayName,
      date: DateTime.now(),
    );
    ref.read(completedWorkoutSessionProvider.notifier).state = null;
    ref.invalidate(lastWorkoutProvider);
    context.push('/workout/today');
  }

  void _start(BuildContext context, HomeHeroState state) {
    HapticFeedback.lightImpact();
    AppTelemetry.instance.event('home_workout_started', {
      'state': state.analyticsName,
      'ms_since_app_open': AppTelemetry.instance.msSinceAppOpen,
    });
    context.push('/workout/today');
  }

  void _viewPlan(BuildContext context, HomeHeroState state) {
    AppTelemetry.instance.event('home_view_plan_tapped', {
      'state': state.analyticsName,
    });
    context.push('/workout/current');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = todayAsync.asData?.value;
    final status = watchTodaySessionStatus(ref, today);
    final state = resolveHomeHeroState(
      inProgress: status.inProgress,
      doneToday: status.doneToday,
      isRest: today?.isRest == true,
      isActive: isActive,
    );
    final viewPlan = _HeroLink(
      icon: Icons.list_alt,
      label: context.l10n.homeViewPlan,
      onTap: () => _viewPlan(context, state),
    );

    final Widget content = switch (state) {
      HomeHeroState.inProgress => _InProgressContent(
        today: today,
        onContinue: () => _start(context, state),
        links: [
          _HeroLink(
            icon: Icons.close,
            label: context.l10n.cancelWorkoutLabel,
            onTap: () => cancelWorkoutSession(context, ref),
          ),
          viewPlan,
        ],
      ),
      HomeHeroState.done => _DoneContent(
        today: today,
        links: [
          _HeroLink(
            icon: Icons.replay,
            label: context.l10n.btnTrainAgain,
            onTap: !isActive || today == null || plan == null
                ? null
                : () => _resetAndTrainAgain(context, ref, today, plan!),
          ),
          if (plan != null && plan!.days.length > 1)
            _HeroLink(
              icon: Icons.swap_horiz,
              label: context.l10n.btnSwitchWorkout,
              onTap: isActive ? () => _chooseDay(context, ref, plan!) : null,
            ),
          viewPlan,
        ],
      ),
      HomeHeroState.rest => _RestContent(
        plan: plan,
        links: [
          if (plan != null)
            _HeroLink(
              icon: Icons.fitness_center,
              label: context.l10n.homeRestTrainAnyway,
              onTap: () => _chooseDay(context, ref, plan!),
            ),
          viewPlan,
        ],
      ),
      HomeHeroState.todo ||
      HomeHeroState.locked ||
      HomeHeroState.error => _TodoContent(
        todayAsync: todayAsync,
        locked: state == HomeHeroState.locked,
        onStart: () => _start(context, state),
        links: [
          if (plan != null && plan!.days.length > 1)
            _HeroLink(
              icon: Icons.swap_horiz,
              label: context.l10n.btnSwitchWorkout,
              onTap: isActive ? () => _chooseDay(context, ref, plan!) : null,
            ),
          _HeroLink(
            icon: Icons.list_alt,
            label: context.l10n.homeViewPlan,
            onTap: isActive ? () => _viewPlan(context, state) : null,
          ),
        ],
      ),
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: KeyedSubtree(key: ValueKey(state), child: content),
        ),
      ),
    );
  }
}

class _Overline extends StatelessWidget {
  const _Overline({required this.text, this.icon});
  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
        ],
        Flexible(
          child: Text(
            text.toUpperCase(),
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
            ),
          ),
        ),
      ],
    );
  }
}

class _DayTitle extends StatelessWidget {
  const _DayTitle(this.text);
  final String text;

  // Sem maxLines: com fonte grande o nome do dia quebra linha em vez de cortar.
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
  );
}

class _Muted extends StatelessWidget {
  const _Muted(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
  );
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({
    required this.label,
    required this.onPressed,
    this.locked = false,
  });
  final String label;
  final VoidCallback? onPressed;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      label,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: locked
          ? ElevatedButton.icon(
              onPressed: onPressed,
              icon: const Icon(Icons.lock_outline, size: 18),
              label: text,
            )
          : ElevatedButton(onPressed: onPressed, child: text),
    );
  }
}

class _HeroLink {
  const _HeroLink({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
}

/// "Trocar treino | Ver plano". Com fonte acima de 130% os links empilham.
class _HeroLinks extends StatelessWidget {
  const _HeroLinks(this.links);
  final List<_HeroLink> links;

  @override
  Widget build(BuildContext context) {
    if (links.isEmpty) return const SizedBox.shrink();
    final buttons = [
      for (final link in links)
        TextButton.icon(
          onPressed: link.onTap,
          icon: Icon(link.icon, size: 18),
          label: Text(link.label),
        ),
    ];
    final stacked = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    if (stacked) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: buttons,
      );
    }
    final divider = Theme.of(context).colorScheme.outlineVariant;
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final (i, button) in buttons.indexed) ...[
          if (i > 0) Container(width: 1, height: 20, color: divider),
          button,
        ],
      ],
    );
  }
}

class _TodoContent extends StatelessWidget {
  const _TodoContent({
    required this.todayAsync,
    required this.locked,
    required this.onStart,
    required this.links,
  });
  final AsyncValue<TodayWorkout> todayAsync;
  final bool locked;
  final VoidCallback onStart;
  final List<_HeroLink> links;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final today = todayAsync.asData?.value;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Overline(text: l.homeTodayOverline),
        const SizedBox(height: 8),
        todayAsync.when(
          data: (today) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _DayTitle(today.dayName),
              if (today.focusLabel.isNotEmpty) _Muted(today.focusLabel),
              const SizedBox(height: 8),
              Row(
                children: [
                  ExcludeSemantics(
                    child: Icon(
                      Icons.fitness_center,
                      size: 16,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: _Muted(l.exercisesCount(today.exercises.length)),
                  ),
                ],
              ),
            ],
          ),
          loading: () => const _SkeletonLines(),
          error: (_, _) => Text(l.errLoadTodayWorkout),
        ),
        const SizedBox(height: 16),
        _PrimaryButton(
          label: l.workoutStart,
          locked: locked,
          onPressed: locked || today == null ? null : onStart,
        ),
        const SizedBox(height: 8),
        _HeroLinks(links),
      ],
    );
  }
}

class _InProgressContent extends ConsumerWidget {
  const _InProgressContent({
    required this.today,
    required this.onContinue,
    required this.links,
  });
  final TodayWorkout? today;
  final VoidCallback onContinue;
  final List<_HeroLink> links;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final exercises = today?.exercises ?? const <WorkoutExercise>[];
    final done = exercises
        .where((e) => ref.watch(restTimerProvider(restTimerKeyFor(e))).finished)
        .length;
    final total = exercises.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: scheme.success.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              l.workoutStatusInProgress,
              style: TextStyle(
                color: scheme.success,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (today != null) _DayTitle(today!.dayName),
        if (total > 0) ...[
          _Muted(l.homeExercisesDone(done, total)),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: done / total,
              minHeight: 6,
              semanticsLabel: l.homeExercisesDone(done, total),
            ),
          ),
        ],
        const SizedBox(height: 16),
        _PrimaryButton(label: l.btnContinueWorkout, onPressed: onContinue),
        const SizedBox(height: 8),
        _HeroLinks(links),
      ],
    );
  }
}

class _DoneContent extends ConsumerWidget {
  const _DoneContent({required this.today, required this.links});
  final TodayWorkout? today;
  final List<_HeroLink> links;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final status = watchTodaySessionStatus(ref, today);
    final completed = ref.watch(completedWorkoutSessionProvider);
    final lastWorkout = ref.watch(lastWorkoutProvider).asData?.value;
    final fromSession = status.completedInSession && completed != null;
    final dayName = fromSession
        ? completed.dayName
        : (lastWorkout?.dayName ?? '');
    final duration = fromSession
        ? completed.durationFormatted
        : (lastWorkout?.duration != null
              ? TodayWorkoutCard.formatDuration(lastWorkout!.duration!)
              : null);
    final exercises = fromSession
        ? l.workoutExerciseCount(completed.completedCount, completed.totalCount)
        : l.exercisesCount(lastWorkout?.exercises.length ?? 0);
    final muted = scheme.onSurfaceVariant;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: scheme.success.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ExcludeSemantics(
                  child: Icon(Icons.check, size: 16, color: scheme.success),
                ),
                const SizedBox(width: 4),
                Text(
                  l.homeDoneChip,
                  style: TextStyle(
                    color: scheme.success,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (dayName.isNotEmpty) _DayTitle(dayName),
        const SizedBox(height: 4),
        Wrap(
          spacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (duration != null)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ExcludeSemantics(
                    child: Icon(Icons.timer_outlined, size: 16, color: muted),
                  ),
                  const SizedBox(width: 4),
                  _Muted(duration),
                ],
              ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ExcludeSemantics(
                  child: Icon(Icons.fitness_center, size: 16, color: muted),
                ),
                const SizedBox(width: 4),
                _Muted(exercises),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        _Muted(l.homeDoneMessage),
        const SizedBox(height: 8),
        _HeroLinks(links),
      ],
    );
  }
}

class _RestContent extends ConsumerWidget {
  const _RestContent({required this.plan, required this.links});
  final CurrentWorkout? plan;
  final List<_HeroLink> links;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lastDayName = ref.watch(lastWorkoutProvider).asData?.value?.dayName;
    final next = plan == null
        ? null
        : TodayWorkoutCard.nextTrainingDay(plan!, lastDayName);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Overline(text: l.homeRestOverline, icon: Icons.self_improvement),
        const SizedBox(height: 8),
        _DayTitle(l.homeRestTitle),
        const SizedBox(height: 4),
        _Muted(
          next == null
              ? l.homeRestMessageNoNext
              : l.homeRestMessage(next.dayName),
        ),
        const SizedBox(height: 8),
        _HeroLinks(links),
      ],
    );
  }
}

class _SkeletonLines extends StatelessWidget {
  const _SkeletonLines();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHigh;
    Widget bar(double width, double height) => Container(
      width: width,
      height: height,
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [bar(160, 24), bar(220, 14)],
    );
  }
}
