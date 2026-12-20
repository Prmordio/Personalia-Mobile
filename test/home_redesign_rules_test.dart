import 'package:flutter_test/flutter_test.dart';
import 'package:personalia_app/core/telemetry/app_telemetry.dart';
import 'package:personalia_app/features/home/data/app_api.dart';
import 'package:personalia_app/features/home/domain/account_banner.dart';
import 'package:personalia_app/features/home/domain/home_greeting.dart';
import 'package:personalia_app/features/home/domain/home_hero_state.dart';
import 'package:personalia_app/features/home/domain/plan_cycle_week.dart';
import 'package:personalia_app/features/home/domain/week_strip.dart';
import 'package:personalia_app/features/reports/data/reports_api.dart';
import 'package:personalia_app/features/reports/domain/weekly_comparison.dart';

WeeklySummary _summary({int executed = 3, num? pct = 12, String? basis}) =>
    WeeklySummary.fromJson({
      'weekPeriod': '24/11 - 30/11',
      'workoutsExecuted': executed,
      'workoutsPlanned': 6,
      'trainingTimeMinutes': 90,
      'totalTonnageKg': 5214,
      'tonnageEvolutionPercentage': pct,
      'tonnageComparisonBasis': ?basis,
    });

PlanProgress _progress({
  Map<String, Object?> cycle = const {},
  bool hasPlan = true,
}) => PlanProgress.fromJson({
  'hasPlan': hasPlan,
  'cycle': {'weeks': 12, 'reached': false, 'daysRemaining': 40, ...cycle},
  'trainingDaysPerWeek': 4,
  'plannedWorkouts': 48,
  'executedWorkouts': 10,
  'expectedToDate': 12,
  'completionPercentage': 21,
  'newPlan': {
    'allowed': false,
    'reason': 'cycle_in_progress',
    'generationsLimit': 3,
    'generationsRemaining': 3,
  },
});

SubscriptionInfo _subscription({
  bool isValid = true,
  bool trial = false,
  String? storeState,
  DateTime? due,
}) => SubscriptionInfo(
  isValid: isValid,
  isFreeTrial: trial,
  storeState: storeState,
  dueDate: due,
  provider: 'google',
);

WeekDayStatus statusOfDay(WeekStrip strip, int day) =>
    strip.days.firstWhere((d) => d.date.day == day).status;

FrequencyReport _frequency({
  List<int> trainedDays = const [],
  List<Map<String, Object>> weekly = const [],
}) => FrequencyReport.fromJson({
  'month': {
    'label': 'Novembro 2026',
    'daysInMonth': 30,
    'firstWeekday': 0,
    'trainedDays': trainedDays,
  },
  'trainedThisMonth': trainedDays.length,
  'trainedLastMonth': 0,
  'weekly': weekly,
  'averagePerWeek': 1,
});

void main() {
  group('WeeklySummary.fromJson', () {
    test('should_read_tonnageComparisonBasis_when_present', () {
      expect(
        _summary(basis: 'same_period').tonnageComparisonBasis,
        'same_period',
      );
    });

    test(
      'should_leave_tonnageComparisonBasis_null_when_absent_or_not_a_string',
      () {
        expect(_summary().tonnageComparisonBasis, isNull);
        final json = {'workoutsExecuted': 1, 'tonnageComparisonBasis': 42};
        expect(WeeklySummary.fromJson(json).tonnageComparisonBasis, isNull);
      },
    );
  });

  group('resolveWeeklyComparison', () {
    test('same_period_with_percentage_uses_same_period_texts', () {
      final result = resolveWeeklyComparison(
        _summary(basis: 'same_period', pct: -8, executed: 1),
      );
      expect(result, isA<WeeklyComparisonChange>());
      final change = result as WeeklyComparisonChange;
      expect(change.samePeriod, isTrue);
      expect(change.isUp, isFalse);
      expect(change.percentage, -8);
    });

    test('same_period_without_percentage_hides_the_line', () {
      expect(
        resolveWeeklyComparison(_summary(basis: 'same_period', pct: null)),
        isA<WeeklyComparisonHidden>(),
      );
    });

    test('old_backend_with_less_than_2_workouts_shows_not_yet', () {
      expect(
        resolveWeeklyComparison(_summary(executed: 1, pct: 40)),
        isA<WeeklyComparisonNotYet>(),
      );
      expect(
        resolveWeeklyComparison(_summary(executed: 0, pct: null)),
        isA<WeeklyComparisonNotYet>(),
      );
    });

    test('old_backend_with_2_or_more_workouts_uses_last_week_texts', () {
      final change = resolveWeeklyComparison(
        _summary(executed: 2, pct: 12),
      ) as WeeklyComparisonChange;
      expect(change.samePeriod, isFalse);
      expect(change.isUp, isTrue);
    });

    test('old_backend_without_percentage_hides_the_line', () {
      expect(
        resolveWeeklyComparison(_summary(executed: 3, pct: null)),
        isA<WeeklyComparisonHidden>(),
      );
    });

    test('zero_percentage_is_up_and_unknown_basis_uses_fallback', () {
      final zeroSame = resolveWeeklyComparison(
        _summary(basis: 'same_period', pct: 0, executed: 1),
      ) as WeeklyComparisonChange;
      expect(zeroSame.samePeriod, isTrue);
      expect(zeroSame.isUp, isTrue);

      expect(
        resolveWeeklyComparison(
          _summary(basis: 'unknown_basis', pct: 10, executed: 1),
        ),
        isA<WeeklyComparisonNotYet>(),
      );
    });
  });

  group('weekly-summary contract 2.0.0 compatibility', () {
    test('unknown_basis_value_is_treated_as_absent', () {
      // Contrato: valores novos de tonnageComparisonBasis → tratar como ausente (fallback).
      expect(
        resolveWeeklyComparison(
          _summary(executed: 1, pct: 5, basis: 'full_week_v3'),
        ),
        isA<WeeklyComparisonNotYet>(),
      );
      final change = resolveWeeklyComparison(
        _summary(executed: 3, pct: 5, basis: 'full_week_v3'),
      ) as WeeklyComparisonChange;
      expect(change.samePeriod, isFalse);
    });

    test('ignores_unknown_fields_and_pii_from_the_contract_example', () {
      final summary = WeeklySummary.fromJson({
        'userName': 'Mariana Souza',
        'weekNumber': 49,
        'weekPeriod': '30/11 – 06/12',
        'trainingTimeMinutes': 112,
        'totalTonnageKg': 5544,
        'workoutsExecuted': 2,
        'workoutsPlanned': 3,
        'tonnageEvolutionPercentage': 12,
        'tonnageComparisonBasis': 'same_period',
        'biometricsEvolution': {'weightChange': -0.4, 'bmiChange': -0.14},
      });
      expect(summary.totalTonnageKg, 5544);
      expect(summary.tonnageComparisonBasis, 'same_period');
      final change = resolveWeeklyComparison(summary) as WeeklyComparisonChange;
      expect(change.samePeriod, isTrue);
      expect(change.percentage, 12);
    });
  });

  group('PlanProgress.currentWeek', () {
    test('should_parse_currentWeek_when_present', () {
      expect(_progress(cycle: {'currentWeek': 5}).currentWeek, 5);
    });

    test('should_be_null_when_absent_null_or_bad_type', () {
      expect(_progress().currentWeek, isNull);
      expect(_progress(cycle: {'currentWeek': null}).currentWeek, isNull);
      expect(_progress(cycle: {'currentWeek': 'five'}).currentWeek, isNull);
    });
  });

  group('plan-progress contract 1.1.0', () {
    final example = {
      'hasPlan': true,
      'planName': 'Hipertrofia ABC',
      'planCreatedAt': '2026-10-28T14:02:11.000Z',
      'cycle': {
        'weeks': 12,
        'startedAt': '2026-10-29T22:40:05.000Z',
        'endsAt': '2027-01-29T22:40:05.000Z',
        'reached': false,
        'daysRemaining': 60,
        'currentWeek': 5,
      },
      'trainingDaysPerWeek': 3,
      'plannedWorkouts': 36,
      'executedWorkouts': 11,
      'expectedToDate': 13,
      'completionPercentage': 31,
      'adherencePercentage': 85,
      'newPlan': {
        'allowed': false,
        'reason': 'cycle_in_progress',
        'generationsUsed': 1,
        'generationsLimit': 3,
        'generationsRemaining': 2,
      },
    };

    test('parses_the_contract_example_and_uses_currentWeek', () {
      final progress = PlanProgress.fromJson(example);
      expect(progress.currentWeek, 5);
      expect(progress.cycleStartedAt, DateTime.utc(2026, 10, 29, 22, 40, 5));
      expect(progress.newPlanReason, NewPlanReason.cycleInProgress);
      final week = resolvePlanCycleWeek(
        progress,
        now: DateTime(2026, 11, 30, 9),
      );
      expect(week, isA<PlanCycleInWeek>().having((w) => w.week, 'week', 5));
    });

    test('reached_takes_precedence_over_currentWeek', () {
      final json = {
        ...example,
        'cycle': {
          ...(example['cycle']! as Map<String, Object?>),
          'reached': true,
          'currentWeek': 12,
        },
      };
      expect(
        resolvePlanCycleWeek(
          PlanProgress.fromJson(json),
          now: DateTime(2027, 2, 1),
        ),
        isA<PlanCycleDone>(),
      );
    });

    test('unknown_newPlan_reason_falls_back_to_the_generic_case', () {
      final json = {
        ...example,
        'newPlan': {
          'allowed': true,
          'reason': 'promo_2027',
          'generationsLimit': 3,
          'generationsRemaining': 3,
        },
      };
      final progress = PlanProgress.fromJson(json);
      expect(progress.newPlanAllowed, isTrue);
      expect(progress.newPlanReason, NewPlanReason.unknown);
    });
  });

  group('resolvePlanCycleWeek', () {
    final now = DateTime(2026, 11, 30, 9);

    test('should_use_currentWeek_from_backend_when_present', () {
      final week = resolvePlanCycleWeek(
        _progress(
          cycle: {'currentWeek': 7, 'startedAt': '2026-11-01T10:00:00Z'},
        ),
        now: now,
      );
      expect(
        week,
        isA<PlanCycleInWeek>()
            .having((w) => w.week, 'week', 7)
            .having((w) => w.total, 'total', 12),
      );
    });

    test('should_fall_back_to_days_since_start_when_currentWeek_is_absent', () {
      // 23/11 → 30/11 = 7 dias → semana 2.
      final week = resolvePlanCycleWeek(
        _progress(cycle: {'startedAt': '2026-11-23T12:00:00Z'}),
        now: now,
      );
      expect(week, isA<PlanCycleInWeek>().having((w) => w.week, 'week', 2));
      // Mesmo dia → semana 1.
      final first = resolvePlanCycleWeek(
        _progress(cycle: {'startedAt': '2026-11-30T08:00:00'}),
        now: now,
      );
      expect(first, isA<PlanCycleInWeek>().having((w) => w.week, 'week', 1));
    });

    test('should_clamp_fallback_to_the_cycle_length', () {
      // Ciclo de ~13 semanas reais com weeks = 12: fica em "12 de 12".
      final week = resolvePlanCycleWeek(
        _progress(cycle: {'startedAt': '2026-08-28T12:00:00Z'}),
        now: now,
      );
      expect(week, isA<PlanCycleInWeek>().having((w) => w.week, 'week', 12));
      final early = resolvePlanCycleWeek(
        _progress(cycle: {'startedAt': '2026-12-05T12:00:00Z'}),
        now: now,
      );
      expect(early, isA<PlanCycleInWeek>().having((w) => w.week, 'week', 1));
    });

    test('should_report_not_started_when_startedAt_is_null', () {
      expect(
        resolvePlanCycleWeek(_progress(cycle: {'currentWeek': null}), now: now),
        isA<PlanCycleNotStarted>(),
      );
    });

    test('should_report_done_when_cycle_reached', () {
      final week = resolvePlanCycleWeek(
        _progress(
          cycle: {
            'reached': true,
            'currentWeek': 12,
            'startedAt': '2026-08-01T12:00:00Z',
          },
        ),
        now: now,
      );
      expect(week, isA<PlanCycleDone>());
    });

    test(
      'should_clamp_out_of_range_reported_currentWeek_and_handle_zero_weeks',
      () {
        expect(
          resolvePlanCycleWeek(_progress(cycle: {'currentWeek': 99}), now: now),
          isA<PlanCycleInWeek>().having((w) => w.week, 'week', 12),
        );
        expect(
          resolvePlanCycleWeek(_progress(cycle: {'currentWeek': 0}), now: now),
          isA<PlanCycleInWeek>().having((w) => w.week, 'week', 1),
        );
        expect(
          resolvePlanCycleWeek(
            _progress(cycle: {'weeks': 0, 'currentWeek': 2}),
            now: now,
          ),
          isA<PlanCycleNotStarted>(),
        );
      },
    );

    test('should_advance_week_at_day_7_boundary_not_day_6', () {
      final day6 = resolvePlanCycleWeek(
        _progress(cycle: {'startedAt': '2026-11-24T12:00:00'}),
        now: DateTime(2026, 11, 30, 9),
      );
      expect(day6, isA<PlanCycleInWeek>().having((w) => w.week, 'week', 1));

      final day7 = resolvePlanCycleWeek(
        _progress(cycle: {'startedAt': '2026-11-23T12:00:00'}),
        now: DateTime(2026, 11, 30, 9),
      );
      expect(day7, isA<PlanCycleInWeek>().having((w) => w.week, 'week', 2));
    });
  });

  group('resolveAccountBanner', () {
    final now = DateTime(2026, 11, 30, 10);

    test('active_subscription_or_long_trial_shows_nothing', () {
      expect(
        resolveAccountBanner(
          _subscription(due: DateTime(2026, 12, 20)),
          now: now,
        ),
        isNull,
      );
      expect(
        resolveAccountBanner(
          _subscription(trial: true, due: DateTime(2026, 12, 4)),
          now: now,
        ),
        isNull,
      );
    });

    test('no_subscription_is_handled_by_the_locked_card_not_the_banner', () {
      expect(
        resolveAccountBanner(_subscription(isValid: false), now: now),
        isNull,
      );
    });

    test('grace_period_shows_the_warning_banner', () {
      final banner = resolveAccountBanner(
        _subscription(storeState: 'grace', due: DateTime(2026, 12, 5)),
        now: now,
      );
      expect(banner?.kind, AccountBannerKind.grace);
    });

    test('trial_ending_within_3_days_shows_the_neutral_banner', () {
      final banner = resolveAccountBanner(
        _subscription(trial: true, due: DateTime(2026, 12, 2, 23)),
        now: now,
      );
      expect(banner?.kind, AccountBannerKind.trialEnding);
      expect(banner?.daysLeft, 2);
      final today = resolveAccountBanner(
        _subscription(trial: true, due: DateTime(2026, 11, 30, 23)),
        now: now,
      );
      expect(today?.daysLeft, 0);
    });

    test('canceled_renewal_shows_banner_only_within_7_days', () {
      expect(
        resolveAccountBanner(
          _subscription(storeState: 'canceled', due: DateTime(2026, 12, 7)),
          now: now,
        )?.kind,
        AccountBannerKind.canceled,
      );
      expect(
        resolveAccountBanner(
          _subscription(storeState: 'canceled', due: DateTime(2026, 12, 8)),
          now: now,
        ),
        isNull,
      );
    });

    test('past_due_date_shows_nothing', () {
      expect(
        resolveAccountBanner(
          _subscription(trial: true, due: DateTime(2026, 11, 29)),
          now: now,
        ),
        isNull,
      );
    });
  });

  group('greeting', () {
    test('greetingPeriod_splits_morning_afternoon_evening', () {
      expect(greetingPeriod(DateTime(2026, 1, 1, 0)), 'morning');
      expect(greetingPeriod(DateTime(2026, 1, 1, 11, 59)), 'morning');
      expect(greetingPeriod(DateTime(2026, 1, 1, 12)), 'afternoon');
      expect(greetingPeriod(DateTime(2026, 1, 1, 17, 59)), 'afternoon');
      expect(greetingPeriod(DateTime(2026, 1, 1, 18)), 'evening');
    });

    test('firstName_takes_the_first_word_and_handles_empty', () {
      expect(firstName('  Ramon   Machado '), 'Ramon');
      expect(firstName('Zé 💪'), 'Zé');
      expect(firstName('   '), isNull);
      expect(firstName(null), isNull);
    });
  });

  group('buildWeekStrip', () {
    // Quarta, 25/11/2026 → semana de 23/11 (seg) a 29/11 (dom).
    final now = DateTime(2026, 11, 25, 20);

    test('should_start_on_monday_and_flag_today', () {
      final strip = buildWeekStrip(_frequency(), now: now);
      expect(strip.days, hasLength(7));
      expect(strip.days.first.date, DateTime(2026, 11, 23));
      expect(strip.days.last.date, DateTime(2026, 11, 29));
      expect(
        strip.days.where((d) => d.isToday).single.date,
        DateTime(2026, 11, 25),
      );
    });

    test('should_classify_each_day_as_trained_missed_rest_or_upcoming', () {
      // Quarta 25/11: seg 23 treinou, ter 24 faltou, qua 25 (hoje) sem treino, qui 26+ futuro.
      final strip = buildWeekStrip(_frequency(trainedDays: [23]), now: now);
      WeekDayStatus statusOf(int day) =>
          strip.days.firstWhere((d) => d.date.day == day).status;
      expect(statusOf(23), WeekDayStatus.trained);
      expect(statusOf(24), WeekDayStatus.missed);
      expect(statusOf(25), WeekDayStatus.upcoming);
      expect(statusOf(26), WeekDayStatus.upcoming);
    });

    test('should_mark_today_as_rest_only_when_todays_workout_is_rest', () {
      final strip = buildWeekStrip(
        _frequency(),
        now: now,
        restToday: true,
      );
      expect(
        strip.days.where((d) => d.isToday).single.status,
        WeekDayStatus.rest,
      );
      expect(statusOfDay(strip, 24), WeekDayStatus.missed);
    });

    test('should_not_claim_status_for_days_outside_the_frequency_month', () {
      // Segunda 30/11 → dom 06/12: dias de dezembro não têm dado de frequência.
      final strip = buildWeekStrip(
        _frequency(trainedDays: [30]),
        now: DateTime(2026, 11, 30, 10),
      );
      expect(statusOfDay(strip, 1), WeekDayStatus.upcoming);
      expect(statusOfDay(strip, 30), WeekDayStatus.trained);
    });

    test('should_mark_trained_days_of_the_current_week_only', () {
      final strip = buildWeekStrip(
        _frequency(trainedDays: [2, 23, 25]),
        now: now,
      );
      expect(strip.days.where((d) => d.trained).map((d) => d.date.day), [
        23,
        25,
      ]);
      expect(strip.done, 2);
    });

    test('should_use_the_weekly_count_when_the_week_crosses_months', () {
      // Segunda, 30/11 → semana até 06/12; o mês de dezembro ainda não está em trainedDays.
      final strip = buildWeekStrip(
        _frequency(
          trainedDays: [30],
          weekly: [
            {'weekStart': '2026-11-23', 'count': 4},
            {'weekStart': '2026-11-30', 'count': 1},
          ],
        ),
        now: DateTime(2026, 11, 30, 9),
      );
      expect(strip.done, 1);
      expect(strip.days.first.trained, isTrue);
    });

    test('should_prefer_weekly_count_when_previous_month_days_are_missing', () {
      // Quarta, 02/12: segunda 30/11 foi treinada, mas trainedDays já é de dezembro.
      final strip = buildWeekStrip(
        _frequency(
          trainedDays: [1],
          weekly: [
            {'weekStart': '2026-11-30', 'count': 2},
          ],
        ),
        now: DateTime(2026, 12, 2, 9),
      );
      expect(strip.days.where((d) => d.trained).length, 1);
      expect(strip.done, 2);
    });

    test('should_handle_sunday_and_year_boundary_weeks', () {
      // Sexta, 01/01/2027 → semana começou na segunda 28/12/2026 até domingo 03/01/2027.
      final strip = buildWeekStrip(
        _frequency(
          trainedDays: [1],
          weekly: [
            {'weekStart': '2026-12-28', 'count': 3},
          ],
        ),
        now: DateTime(2027, 1, 1, 10),
      );
      expect(strip.days.first.date, DateTime(2026, 12, 28));
      expect(strip.days.last.date, DateTime(2027, 1, 3));
      expect(
        strip.days.where((d) => d.isToday).single.date,
        DateTime(2027, 1, 1),
      );
      expect(strip.done, 3);

      // Domingo, 06/12/2026 → segunda foi 30/11/2026.
      final sundayStrip = buildWeekStrip(
        _frequency(trainedDays: [2, 4, 6]),
        now: DateTime(2026, 12, 6, 18),
      );
      expect(sundayStrip.days.first.date, DateTime(2026, 11, 30));
      expect(sundayStrip.days.last.isToday, isTrue);
      expect(sundayStrip.done, 3);
    });

    test('should_keep_marked_count_when_higher_than_weekly_count', () {
      final strip = buildWeekStrip(
        _frequency(
          trainedDays: [23, 24, 25],
          weekly: [
            {'weekStart': '2026-11-23', 'count': 2},
          ],
        ),
        now: now,
      );
      expect(strip.done, 3);
    });
  });

  group('resolveHomeHeroState', () {
    test('session_states_win_over_subscription_and_rest', () {
      expect(
        resolveHomeHeroState(
          inProgress: true,
          doneToday: false,
          isRest: true,
          isActive: false,
        ),
        HomeHeroState.inProgress,
      );
      expect(
        resolveHomeHeroState(
          inProgress: false,
          doneToday: true,
          isRest: false,
          isActive: false,
        ),
        HomeHeroState.done,
      );
    });

    test('locked_rest_and_todo', () {
      expect(
        resolveHomeHeroState(
          inProgress: false,
          doneToday: false,
          isRest: true,
          isActive: false,
        ),
        HomeHeroState.locked,
      );
      expect(
        resolveHomeHeroState(
          inProgress: false,
          doneToday: false,
          isRest: true,
          isActive: true,
        ),
        HomeHeroState.rest,
      );
      expect(
        resolveHomeHeroState(
          inProgress: false,
          doneToday: false,
          isRest: false,
          isActive: true,
        ),
        HomeHeroState.todo,
      );
    });
  });

  test('AppTelemetry.markAppOpen_restarts_the_app_open_timer', () {
    final telemetry = AppTelemetry.instance;
    telemetry.markAppOpen();
    final ms = telemetry.msSinceAppOpen;
    expect(ms, isNotNull);
    expect(ms, lessThan(1000));
  });
}
