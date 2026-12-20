import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/telemetry/app_telemetry.dart';
import '../../../reports/data/reports_api.dart';
import '../../data/app_api.dart';
import '../../domain/plan_cycle_week.dart';
import '../../domain/week_strip.dart';
import '../../state/today_workout_override.dart';

/// "Sua semana": 7 dias seg→dom, contador e a semana do plano no rodapé. Some se a
/// frequência ou o resumo semanal falharem (não é crítico para treinar).
class WeekStripCard extends ConsumerWidget {
  const WeekStripCard({super.key, this.isActive = true, this.now});
  final bool isActive;

  /// Só para testes.
  final DateTime? now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final frequency = ref.watch(frequencyReportProvider);
    final summary = ref.watch(weeklySummaryProvider);
    if (frequency.hasError || summary.hasError) return const SizedBox.shrink();
    final frequencyData = frequency.asData?.value;
    final summaryData = summary.asData?.value;
    if (frequencyData == null || summaryData == null) {
      return const _WeekStripSkeleton();
    }

    final today = now ?? DateTime.now();
    final restToday =
        ref.watch(effectiveTodayWorkoutProvider).asData?.value.isRest == true;
    final strip = buildWeekStrip(
      frequencyData,
      now: today,
      restToday: restToday,
    );
    final goal = summaryData.workoutsPlanned;
    final progress = ref.watch(planProgressProvider).asData?.value;
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final footer = progress == null || !progress.hasPlan
        ? null
        : switch (resolvePlanCycleWeek(progress, now: today)) {
            PlanCycleNotStarted() => l.homeWeekPlanNotStarted,
            PlanCycleDone() => l.homeWeekPlanDone,
            PlanCycleInWeek(:final week, :final total) => l.homeWeekPlanWeek(
              week,
              total,
            ),
          };

    // O espaço inferior vive aqui para não sobrar gap na Home quando o card some.
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Semantics(
          button: isActive,
          label: l.homeWeekSemantics(strip.done, goal),
          child: InkWell(
            onTap: isActive
                ? () {
                    AppTelemetry.instance.event('home_week_tapped', {
                      'done': strip.done,
                      'goal': goal,
                    });
                    context.push('/reports/frequency');
                  }
                : null,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Título/contador e rodapé já estão no rótulo do card; cada dia tem o seu.
                  ExcludeSemantics(
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            l.homeWeekTitle,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        Text(
                          l.homeWeekCount(strip.done, goal),
                          style: TextStyle(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (final day in strip.days)
                        _DayDot(day: day, locale: locale),
                    ],
                  ),
                  if (footer != null) ...[
                    const SizedBox(height: 8),
                    ExcludeSemantics(
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              footer,
                              style: TextStyle(
                                color: scheme.onSurfaceVariant,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          if (isActive)
                            Icon(
                              Icons.chevron_right,
                              color: scheme.onSurfaceVariant,
                            ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DayDot extends StatelessWidget {
  const _DayDot({required this.day, required this.locale});
  final WeekStripDay day;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l = context.l10n;
    final letter = DateFormat.EEEEE(locale).format(day.date).toUpperCase();
    final weekday = DateFormat.EEEE(locale).format(day.date);
    final status = switch (day.status) {
      WeekDayStatus.trained => l.homeWeekDayDone(weekday),
      WeekDayStatus.missed => l.homeWeekDayMissed(weekday),
      WeekDayStatus.rest => l.homeWeekDayRest(weekday),
      WeekDayStatus.upcoming => l.homeWeekDayPending(weekday),
    };
    final (IconData? icon, Color background, Color iconColor) = switch (day.status) {
      WeekDayStatus.trained => (
        Icons.check,
        scheme.primary,
        scheme.onPrimary,
      ),
      WeekDayStatus.missed => (
        Icons.close,
        scheme.surfaceContainerHigh,
        scheme.error,
      ),
      WeekDayStatus.rest => (
        Icons.bedtime_outlined,
        scheme.surfaceContainerHigh,
        scheme.onSurfaceVariant,
      ),
      WeekDayStatus.upcoming => (null, scheme.surfaceContainerHigh, scheme.onSurfaceVariant),
    };
    return Semantics(
      label: day.isToday ? l.homeWeekDayToday(status) : status,
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: background,
              border: day.isToday
                  ? Border.all(color: scheme.secondary, width: 2)
                  : null,
            ),
            child: icon == null ? null : Icon(icon, size: 18, color: iconColor),
          ),
          const SizedBox(height: 4),
          Text(
            letter,
            style: TextStyle(
              fontSize: 12,
              fontWeight: day.isToday ? FontWeight.bold : FontWeight.normal,
              color: day.isToday ? scheme.onSurface : scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekStripSkeleton extends StatelessWidget {
  const _WeekStripSkeleton();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHigh;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 120,
                height: 16,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var i = 0; i < 7; i++)
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
