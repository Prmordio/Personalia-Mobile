import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:personalia_app/core/locale/locale_controller.dart';
import 'package:personalia_app/core/remote_config/feature_flags.dart';
import 'package:personalia_app/core/theme/theme_mode_controller.dart';
import 'package:personalia_app/features/account/state/account_providers.dart';
import 'package:personalia_app/features/auth/state/biometric_login_service.dart';
import 'package:personalia_app/features/home/data/app_api.dart';
import 'package:personalia_app/features/home/domain/account_banner.dart';
import 'package:personalia_app/features/home/presentation/home_screen.dart';
import 'package:personalia_app/features/home/presentation/widgets/account_banner.dart';
import 'package:personalia_app/features/home/presentation/widgets/home_skeleton.dart';
import 'package:personalia_app/features/home/presentation/widgets/plan_event_card.dart';
import 'package:personalia_app/features/home/presentation/widgets/tip_card.dart';
import 'package:personalia_app/features/home/presentation/widgets/today_workout_card.dart';
import 'package:personalia_app/features/home/presentation/widgets/week_strip_card.dart';
import 'package:personalia_app/features/home/state/feature_access.dart';
import 'package:personalia_app/features/home/state/today_workout_override.dart';
import 'package:personalia_app/features/home/state/workout_generation_controller.dart';
import 'package:personalia_app/features/menu/presentation/menu_screen.dart';
import 'package:personalia_app/features/onboarding/data/onboarding_api.dart';
import 'package:personalia_app/features/reports/data/reports_api.dart';
import 'package:personalia_app/features/reports/presentation/body_report_screen.dart';
import 'package:personalia_app/features/reports/presentation/reports_screen.dart';
import 'package:personalia_app/features/workout/presentation/current_workout_screen.dart';
import 'package:personalia_app/features/workout/state/active_workout_session.dart';
import 'package:personalia_app/features/workout/state/completed_workout_session.dart';
import 'package:personalia_app/features/workout/state/rest_timer_controller.dart';
import 'package:personalia_app/features/workout/state/workout_session_cache.dart';
import 'package:personalia_app/l10n/app_localizations.dart';
import 'package:personalia_app/l10n/app_localizations_pt.dart';

final l = AppLocalizationsPt();

class _MemoryStore implements WorkoutCacheStore {
  final values = <String, String>{};
  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> write(String key, String value) async => values[key] = value;
}

class _MemoryPrefs implements ThemePreferenceStore, LocalePreferenceStore {
  @override
  Future<String?> read() async => null;
  @override
  Future<void> write(String value) async {}
}

class _NoBiometrics extends Fake implements BiometricLoginService {
  @override
  Future<bool> isEnabled() async => false;
  @override
  Future<bool> canEnable() async => false;
}

class _FakeAppApi extends AppApi {
  _FakeAppApi() : super(Dio());
  int generateCalls = 0;
  GenerationStart startResult = GenerationStart.limitReached;
  double? savedWeight;
  double? savedHeight;

  @override
  Future<CurrentWorkout?> getCurrentWorkout() async =>
      CurrentWorkout(id: 'old', name: 'Plano', days: const []);

  @override
  Future<GenerationStart> generateWorkout({String? language}) async {
    generateCalls++;
    return startResult;
  }

  @override
  Future<String> getGenerationStatus() async => 'running';

  @override
  Future<void> updateProgress({double? weight, double? height}) async {
    savedWeight = weight;
    savedHeight = height;
  }
}

Future<void> _pump(
  WidgetTester tester,
  Widget child,
  List<Override> overrides, {
  bool settle = true,
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        locale: const Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump();
  }
}

WeeklySummary _summary({
  int executed = 1,
  int planned = 6,
  num? pct,
  String? basis,
}) => WeeklySummary(
  weekPeriod: '24/11 - 30/11',
  workoutsExecuted: executed,
  workoutsPlanned: planned,
  trainingTimeMinutes: 52,
  totalTonnageKg: 5214.4,
  tonnageEvolutionPercentage: pct,
  tonnageComparisonBasis: basis,
);

PlanProgress _progress({
  bool allowed = false,
  NewPlanReason reason = NewPlanReason.cycleInProgress,
  int? currentWeek = 2,
  bool reached = false,
}) => PlanProgress(
  hasPlan: true,
  cycleWeeks: 12,
  cycleStartedAt: DateTime(2026, 11, 20),
  cycleReached: reached,
  currentWeek: currentWeek,
  daysRemaining: 60,
  trainingDaysPerWeek: 6,
  plannedWorkouts: 72,
  executedWorkouts: 7,
  expectedToDate: 8,
  completionPercentage: 9,
  adherencePercentage: 87,
  newPlanAllowed: allowed,
  newPlanReason: reason,
  generationsLimit: 3,
  generationsRemaining: 3,
);

TodayWorkout _today({bool rest = false}) => TodayWorkout(
  isRest: rest,
  dayName: rest ? 'Descanso' : 'Treino A',
  focusLabel: rest ? '' : 'Peito, ombros e tríceps',
  exercises: const [],
);

CurrentWorkout _plan() => CurrentWorkout(
  id: 'p1',
  name: 'Plano',
  days: [
    WorkoutDay(dayName: 'Treino A', exercises: const []),
    WorkoutDay(dayName: 'Treino B', exercises: const []),
  ],
);

List<Override> _heroOverrides({CompletedWorkoutSession? completed}) => [
  workoutSessionCacheProvider.overrideWithValue(
    WorkoutSessionCache(_MemoryStore(), () async => null),
  ),
  lastWorkoutProvider.overrideWith((ref) async => null),
  if (completed != null)
    completedWorkoutSessionProvider.overrideWith((ref) => completed),
];

void main() {
  group('ReportsScreen weekly summary', () {
    Future<void> pumpReports(WidgetTester tester, WeeklySummary summary) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            weeklySummaryProvider.overrideWith((ref) async => summary),
          ],
          child: const MaterialApp(
            locale: Locale('pt'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: ReportsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets(
      'formats_workouts_and_tonnage_by_locale_and_shows_not_yet_with_one_workout',
      (tester) async {
        await pumpReports(tester, _summary(executed: 1, pct: 40));
        expect(find.text('1 de 6'), findsOneWidget);
        expect(find.text('5.214 kg'), findsOneWidget);
        expect(find.text(l.weeklyCompareNotYet), findsOneWidget);
        expect(find.textContaining('📈'), findsNothing);
      },
    );

    testWidgets(
      'uses_same_period_text_with_trend_icon_when_backend_sends_the_basis',
      (tester) async {
        await pumpReports(
          tester,
          _summary(executed: 1, pct: -8, basis: 'same_period'),
        );
        expect(
          find.text(l.tonnageEvolutionSamePeriodDown('-8')),
          findsOneWidget,
        );
        expect(find.byIcon(Icons.trending_down), findsOneWidget);
      },
    );

    testWidgets('hides_the_comparison_when_percentage_is_null', (tester) async {
      await pumpReports(tester, _summary(executed: 3, pct: null));
      // A lista de relatórios já usa trending_up ("Evolução de carga"): checar pelo texto.
      expect(find.textContaining('de tonelagem vs.'), findsNothing);
      expect(find.text(l.weeklyCompareNotYet), findsNothing);
    });
  });

  group('WeekStripCard', () {
    final frequency = FrequencyReport.fromJson({
      'month': {
        'trainedDays': [23, 25],
      },
      'weekly': [
        {'weekStart': '2026-11-23', 'count': 2},
      ],
    });

    testWidgets('shows_counter_days_and_plan_week_footer', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pump(tester, WeekStripCard(now: DateTime(2026, 11, 25, 10)), [
        frequencyReportProvider.overrideWith((ref) async => frequency),
        weeklySummaryProvider.overrideWith(
          (ref) async => _summary(executed: 2),
        ),
        planProgressProvider.overrideWith(
          (ref) async => _progress(currentWeek: 2),
        ),
      ]);
      expect(find.text(l.homeWeekCount(2, 6)), findsOneWidget);
      expect(find.text(l.homeWeekPlanWeek(2, 12)), findsOneWidget);
      expect(find.byIcon(Icons.check), findsNWidgets(2));
      // O card é um único botão: o leitor de tela lê o resumo e cada dia (com "hoje").
      expect(
        find.bySemanticsLabel(
          RegExp(
            r'^Sua semana: 2 de 6 treinos\..*quarta-feira: treino feito, hoje',
            dotAll: true,
          ),
        ),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('shows_plan_done_footer_when_cycle_reached', (tester) async {
      await _pump(tester, WeekStripCard(now: DateTime(2026, 11, 25, 10)), [
        frequencyReportProvider.overrideWith((ref) async => frequency),
        weeklySummaryProvider.overrideWith((ref) async => _summary()),
        planProgressProvider.overrideWith(
          (ref) async => _progress(reached: true),
        ),
      ]);
      expect(find.text(l.homeWeekPlanDone), findsOneWidget);
    });

    testWidgets('disappears_when_frequency_fails', (tester) async {
      await _pump(tester, WeekStripCard(now: DateTime(2026, 11, 25, 10)), [
        frequencyReportProvider.overrideWith(
          (ref) async => throw Exception('offline'),
        ),
        weeklySummaryProvider.overrideWith((ref) async => _summary()),
        planProgressProvider.overrideWith((ref) async => _progress()),
      ]);
      expect(find.text(l.homeWeekTitle), findsNothing);
    });
  });

  group('TodayWorkoutCard', () {
    testWidgets('todo_shows_a_single_start_button_and_links', (tester) async {
      await _pump(
        tester,
        TodayWorkoutCard(todayAsync: AsyncValue.data(_today()), plan: _plan()),
        _heroOverrides(),
      );
      expect(find.text(l.homeTodayOverline.toUpperCase()), findsOneWidget);
      expect(find.text('Treino A'), findsOneWidget);
      expect(
        find.widgetWithText(ElevatedButton, l.workoutStart),
        findsOneWidget,
      );
      expect(find.text(l.btnSwitchWorkout), findsOneWidget);
      expect(find.text(l.homeViewPlan), findsOneWidget);
    });

    testWidgets('locked_disables_start_with_a_lock_icon', (tester) async {
      await _pump(
        tester,
        TodayWorkoutCard(
          todayAsync: AsyncValue.data(_today()),
          plan: _plan(),
          isActive: false,
        ),
        _heroOverrides(),
      );
      final button = tester.widget<ButtonStyleButton>(
        find.byWidgetPredicate(
          (w) =>
              w is ButtonStyleButton && w.onPressed == null && w is! TextButton,
        ),
      );
      expect(button.onPressed, isNull);
      expect(find.byIcon(Icons.lock_outline), findsOneWidget);
    });

    testWidgets('rest_day_shows_next_workout_and_train_anyway', (tester) async {
      await _pump(
        tester,
        TodayWorkoutCard(
          todayAsync: AsyncValue.data(_today(rest: true)),
          plan: _plan(),
        ),
        _heroOverrides(),
      );
      expect(find.text(l.homeRestTitle), findsOneWidget);
      expect(find.text(l.homeRestMessage('Treino A')), findsOneWidget);
      expect(find.text(l.homeRestTrainAnyway), findsOneWidget);
      expect(find.byType(ElevatedButton), findsNothing);
    });

    testWidgets('done_today_has_no_filled_button', (tester) async {
      final completed = CompletedWorkoutSession(
        dayName: 'Treino A',
        completedAt: DateTime.now(),
        duration: const Duration(minutes: 52),
        completedCount: 8,
        totalCount: 8,
      );
      await _pump(
        tester,
        TodayWorkoutCard(todayAsync: AsyncValue.data(_today()), plan: _plan()),
        _heroOverrides(completed: completed),
      );
      expect(find.text(l.homeDoneChip), findsOneWidget);
      expect(find.text('52min'), findsOneWidget);
      expect(find.text(l.btnTrainAgain), findsOneWidget);
      expect(find.byType(ElevatedButton), findsNothing);
    });
  });

  group('PlanEventCard', () {
    testWidgets('shows_cycle_completed_and_confirms_before_generating', (
      tester,
    ) async {
      final api = _FakeAppApi();
      await _pump(tester, const PlanEventCard(), [
        planProgressProvider.overrideWith(
          (ref) async =>
              _progress(allowed: true, reason: NewPlanReason.cycleCompleted),
        ),
        workoutGenerationProvider.overrideWith(
          (ref) => WorkoutGenerationController(
            api,
            onWorkoutReady: () {},
            pollInterval: const Duration(days: 1),
          ),
        ),
        localeProvider.overrideWith((ref) => LocaleController(_MemoryPrefs())),
      ]);
      expect(find.text(l.homeCycleDoneTitle(12)), findsOneWidget);

      await tester.tap(find.text(l.newPlanButton));
      await tester.pumpAndSettle();
      expect(find.text(l.newPlanConfirmTitle), findsOneWidget);
      await tester.tap(find.text(l.newPlanConfirmAction));
      await tester.pumpAndSettle();
      expect(api.generateCalls, 1);
    });

    testWidgets('hidden_while_the_cycle_is_in_progress', (tester) async {
      await _pump(tester, const PlanEventCard(), [
        planProgressProvider.overrideWith((ref) async => _progress()),
      ]);
      expect(find.byType(Card), findsNothing);
    });
  });

  group('AccountBanner', () {
    testWidgets('grace_banner_names_the_store', (tester) async {
      final subscription = SubscriptionInfo(
        isValid: true,
        isFreeTrial: false,
        storeState: 'grace',
        provider: 'google',
        dueDate: DateTime(2026, 12, 5),
      );
      await _pump(
        tester,
        AccountBanner(
          subscription: subscription,
          banner: const AccountBannerInfo(kind: AccountBannerKind.grace),
        ),
        const [],
      );
      expect(find.text(l.subscriptionPaymentPending), findsOneWidget);
      expect(find.textContaining('Google Play'), findsOneWidget);
    });

    testWidgets('trial_banner_uses_plural_days', (tester) async {
      final subscription = SubscriptionInfo(
        isValid: true,
        isFreeTrial: true,
        dueDate: DateTime(2026, 12, 2),
      );
      await _pump(
        tester,
        AccountBanner(
          subscription: subscription,
          banner: const AccountBannerInfo(
            kind: AccountBannerKind.trialEnding,
            daysLeft: 2,
          ),
        ),
        const [],
      );
      expect(find.text(l.subscriptionTrialEndsSoon(2)), findsOneWidget);
      expect(
        l.subscriptionTrialEndsSoon(1),
        'Seu período grátis termina amanhã',
      );
    });
  });

  testWidgets('TipCard_collapses_long_tips_with_read_more', (tester) async {
    final tip = DailyTip(
      categoria: null,
      texto: List.filled(40, 'Mantenha 1 a 2 repetições de reserva.').join(' '),
    );
    await _pump(tester, TipCard(tip: tip), const []);
    expect(find.text(l.homeTipReadMore), findsOneWidget);
    await tester.tap(find.text(l.homeTipReadMore));
    await tester.pumpAndSettle();
    expect(find.text(l.homeTipReadLess), findsOneWidget);
  });

  group('MenuScreen', () {
    Future<void> pumpMenu(
      WidgetTester tester,
      SubscriptionInfo subscription,
    ) async {
      tester.view.physicalSize = const Size(1200, 2600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            biometricLoginServiceProvider.overrideWithValue(_NoBiometrics()),
            themeModeProvider.overrideWith(
              (ref) => ThemeModeController(_MemoryPrefs()),
            ),
            localeProvider.overrideWith(
              (ref) => LocaleController(_MemoryPrefs()),
            ),
            subscriptionProvider.overrideWith((ref) async => subscription),
            featureFlagsProvider.overrideWithValue(
              const FeatureFlags(assistantEnabled: true),
            ),
          ],
          child: const MaterialApp(
            locale: Locale('pt'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: MenuScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('groups_items_in_sections_without_ask_doubt', (tester) async {
      await pumpMenu(
        tester,
        SubscriptionInfo(
          isValid: true,
          isFreeTrial: false,
          dueDate: DateTime(2026, 12, 20),
        ),
      );
      expect(find.text(l.menuSectionTraining), findsOneWidget);
      expect(find.text(l.menuSectionAccount), findsOneWidget);
      expect(find.text(l.menuSectionApp), findsOneWidget);
      expect(find.text('Tirar dúvidas'), findsNothing);
      expect(find.text(l.menuSubscription), findsOneWidget);
      expect(find.textContaining('Ativa · renova em'), findsOneWidget);
    });

    testWidgets('pending_payment_row_shows_warning_icon_and_status_text', (
      tester,
    ) async {
      await pumpMenu(
        tester,
        SubscriptionInfo(
          isValid: true,
          isFreeTrial: false,
          storeState: 'grace',
          dueDate: DateTime(2026, 12, 5),
        ),
      );
      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
      expect(
        find.textContaining('Pagamento pendente · atualize até'),
        findsOneWidget,
      );
    });
  });

  group('ReportsScreen English locale formatting', () {
    testWidgets('formats_tonnage_with_english_thousands_separator', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            weeklySummaryProvider.overrideWith(
              (ref) async => _summary(executed: 2, pct: 12, basis: 'same_period'),
            ),
          ],
          child: const MaterialApp(
            locale: Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: ReportsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('5,214 kg'), findsOneWidget);
      expect(find.text('2 of 6'), findsOneWidget);
    });
  });

  group('TodayWorkoutCard session regressions and accessibility', () {
    testWidgets('in_progress_shows_exercise_progress_bar_continue_and_cancel', (
      tester,
    ) async {
      final ex1 = WorkoutExercise(nome: 'Supino', series: '3', repeticoes: '10', descanso: '60s');
      final ex2 = WorkoutExercise(nome: 'Crucifixo', series: '3', repeticoes: '12', descanso: '60s');
      final today = TodayWorkout(
        isRest: false,
        dayName: 'Treino A',
        focusLabel: 'Peito',
        exercises: [ex1, ex2],
      );
      final timerKey1 = restTimerKeyFor(ex1);

      final container = ProviderContainer(
        overrides: [
          ..._heroOverrides(),
          activeWorkoutSessionProvider.overrideWith(
            (ref) => ActiveWorkoutSession(
              dayName: 'Treino A',
              startedAt: DateTime.now(),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      container.read(restTimerProvider(timerKey1).notifier).state =
          const RestTimerState(
            remaining: 0,
            completedSets: 3,
            running: false,
            finished: true,
          );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            locale: const Locale('pt'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: SingleChildScrollView(
                child: TodayWorkoutCard(
                  todayAsync: AsyncValue.data(today),
                  plan: _plan(),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(l.workoutStatusInProgress), findsOneWidget);
      expect(find.text(l.homeExercisesDone(1, 2)), findsOneWidget);
      final bar = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(bar.value, closeTo(0.5, 0.001));
      expect(
        find.widgetWithText(ElevatedButton, l.btnContinueWorkout),
        findsOneWidget,
      );
      expect(find.text(l.cancelWorkoutLabel), findsOneWidget);
      expect(find.text(l.homeViewPlan), findsOneWidget);
    });

    testWidgets(
      'done_train_again_rotates_to_next_non_rest_day_and_clears_completed_session',
      (tester) async {
        final plan = CurrentWorkout(
          id: 'p1',
          name: 'ABC',
          days: [
            WorkoutDay(dayName: 'Treino A', exercises: const []),
            WorkoutDay(dayName: 'Descanso', exercises: const []),
            WorkoutDay(dayName: 'Treino B', exercises: const []),
          ],
        );
        final completed = CompletedWorkoutSession(
          dayName: 'Treino A',
          completedAt: DateTime.now(),
          duration: const Duration(minutes: 45),
          completedCount: 5,
          totalCount: 5,
        );
        String? navigatedTo;
        final router = GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) => Scaffold(
                body: TodayWorkoutCard(
                  todayAsync: AsyncValue.data(_today()),
                  plan: plan,
                ),
              ),
            ),
            GoRoute(
              path: '/workout/today',
              builder: (_, _) {
                navigatedTo = '/workout/today';
                return const Scaffold(body: Text('Today'));
              },
            ),
          ],
        );

        final container = ProviderContainer(
          overrides: _heroOverrides(completed: completed),
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp.router(
              locale: const Locale('pt'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              routerConfig: router,
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text(l.btnTrainAgain));
        await tester.pumpAndSettle();

        expect(container.read(todayDayOverrideProvider)?.dayName, 'Treino B');
        expect(container.read(completedWorkoutSessionProvider), isNull);
        expect(navigatedTo, '/workout/today');
      },
    );

    testWidgets(
      'done_switch_workout_opens_day_picker_and_sets_today_override',
      (tester) async {
        final completed = CompletedWorkoutSession(
          dayName: 'Treino A',
          completedAt: DateTime.now(),
          duration: const Duration(minutes: 52),
          completedCount: 8,
          totalCount: 8,
        );
        String? navigatedTo;
        final router = GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) => Scaffold(
                body: TodayWorkoutCard(
                  todayAsync: AsyncValue.data(_today()),
                  plan: _plan(),
                ),
              ),
            ),
            GoRoute(
              path: '/workout/today',
              builder: (_, _) {
                navigatedTo = '/workout/today';
                return const Scaffold(body: Text('Today'));
              },
            ),
          ],
        );

        final container = ProviderContainer(
          overrides: _heroOverrides(completed: completed),
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp.router(
              locale: const Locale('pt'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              routerConfig: router,
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text(l.btnSwitchWorkout));
        await tester.pumpAndSettle();
        expect(find.text(l.chooseWorkoutDayTitle), findsOneWidget);

        await tester.tap(find.text('Treino B'));
        await tester.pumpAndSettle();

        expect(container.read(todayDayOverrideProvider)?.dayName, 'Treino B');
        expect(navigatedTo, '/workout/today');
      },
    );

    testWidgets(
      'rest_train_anyway_opens_day_picker_and_sets_today_override',
      (tester) async {
        String? navigatedTo;
        final router = GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) => Scaffold(
                body: TodayWorkoutCard(
                  todayAsync: AsyncValue.data(_today(rest: true)),
                  plan: _plan(),
                ),
              ),
            ),
            GoRoute(
              path: '/workout/today',
              builder: (_, _) {
                navigatedTo = '/workout/today';
                return const Scaffold(body: Text('Today'));
              },
            ),
          ],
        );

        final container = ProviderContainer(overrides: _heroOverrides());
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp.router(
              locale: const Locale('pt'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              routerConfig: router,
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text(l.homeRestTrainAnyway));
        await tester.pumpAndSettle();
        expect(find.text(l.chooseWorkoutDayTitle), findsOneWidget);

        await tester.tap(find.text('Treino B'));
        await tester.pumpAndSettle();

        expect(container.read(todayDayOverrideProvider)?.dayName, 'Treino B');
        expect(navigatedTo, '/workout/today');
      },
    );

    testWidgets('font_200_percent_stacks_hero_links_without_overflow', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: _heroOverrides(),
          child: MaterialApp(
            locale: const Locale('pt'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: const TextScaler.linear(2.0),
              ),
              child: child!,
            ),
            home: Scaffold(
              body: SingleChildScrollView(
                child: TodayWorkoutCard(
                  todayAsync: AsyncValue.data(_today()),
                  plan: _plan(),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final switchTop = tester.getTopLeft(find.text(l.btnSwitchWorkout)).dy;
      final viewPlanTop = tester.getTopLeft(find.text(l.homeViewPlan)).dy;
      expect(viewPlanTop, greaterThan(switchTop));
      expect(tester.takeException(), isNull);
    });
  });

  group('PlanEventCard edge cases', () {
    testWidgets(
      'does_not_claim_cycle_completed_when_generating_a_not_started_plan_swap',
      (tester) async {
        final api = _FakeAppApi()..startResult = GenerationStart.started;
        final controller = WorkoutGenerationController(
          api,
          onWorkoutReady: () {},
          pollInterval: const Duration(days: 1),
        );
        await controller.generate(replacingPlan: true);

        await _pump(
          tester,
          const PlanEventCard(),
          [
            planProgressProvider.overrideWith(
              (ref) async => _progress(
                allowed: true,
                reason: NewPlanReason.notStarted,
                currentWeek: null,
              ),
            ),
            workoutGenerationProvider.overrideWith((ref) => controller),
          ],
          settle: false,
        );

        // Não pode anunciar "Você completou as 12 semanas!" para um plano recém-criado.
        expect(find.text(l.homeCycleDoneTitle(12)), findsNothing);
        expect(find.text(l.homeCycleDoneOverline.toUpperCase()), findsNothing);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(days: 1));
      },
    );
  });

  group('CurrentWorkoutScreen plan menu and cycle header', () {
    Future<void> pumpPlanScreen(
      WidgetTester tester, {
      required PlanProgress progress,
      required _FakeAppApi api,
      WorkoutGenerationController? controller,
      TargetPlatform platform = TargetPlatform.android,
      bool settle = true,
    }) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            currentWorkoutProvider.overrideWith((ref) async => _plan()),
            planProgressProvider.overrideWith((ref) async => progress),
            localeProvider.overrideWith(
              (ref) => LocaleController(_MemoryPrefs()),
            ),
            workoutGenerationProvider.overrideWith(
              (ref) =>
                  controller ??
                  WorkoutGenerationController(
                    api,
                    onWorkoutReady: () {},
                    pollInterval: const Duration(days: 1),
                  ),
            ),
          ],
          child: MaterialApp(
            locale: const Locale('pt'),
            theme: ThemeData(platform: platform),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const CurrentWorkoutScreen(),
          ),
        ),
      );
      if (settle) {
        await tester.pumpAndSettle();
      } else {
        await tester.pump();
        await tester.pump();
      }
    }

    testWidgets(
      'header_shows_cycle_week_progress_and_adherence_levels_and_not_started',
      (tester) async {
        final api = _FakeAppApi();
        await pumpPlanScreen(tester, api: api, progress: _progress(currentWeek: 3));
        expect(find.text(l.planProgressWeek(3, 12)), findsOneWidget);
        expect(find.text(l.planProgressCount(7, 72)), findsOneWidget);
        expect(
          find.text(
            l.planAdherenceSummary(
              l.planProgressAdherence,
              87,
              l.planAdherenceLevel('good'),
            ),
          ),
          findsOneWidget,
        );

        await pumpPlanScreen(
          tester,
          api: api,
          progress: PlanProgress(
            hasPlan: true,
            cycleWeeks: 12,
            cycleStartedAt: null,
            cycleReached: false,
            currentWeek: null,
            daysRemaining: 84,
            trainingDaysPerWeek: 4,
            plannedWorkouts: 48,
            executedWorkouts: 0,
            expectedToDate: 0,
            completionPercentage: 0,
            adherencePercentage: null,
            newPlanAllowed: true,
            newPlanReason: NewPlanReason.notStarted,
            generationsLimit: 3,
            generationsRemaining: 3,
          ),
        );
        expect(find.text(l.planProgressNotStarted), findsOneWidget);
      },
    );

    testWidgets(
      'android_menu_confirms_regenerate_and_shows_disable_reasons',
      (tester) async {
        final api = _FakeAppApi();
        await pumpPlanScreen(
          tester,
          api: api,
          progress: _progress(allowed: true, reason: NewPlanReason.notStarted),
        );

        await tester.tap(find.byTooltip(l.planMenuTooltip));
        await tester.pumpAndSettle();
        expect(find.text(l.planMenuRegenerate), findsOneWidget);
        expect(find.text(l.planProgressGenerationsLeft(3, 3)), findsOneWidget);
        expect(find.text(l.planMenuDownloadPdf), findsOneWidget);

        await tester.tap(find.text(l.planMenuRegenerate));
        await tester.pumpAndSettle();
        expect(find.text(l.newPlanConfirmTitle), findsOneWidget);
        await tester.tap(find.text(l.cancelar));
        await tester.pumpAndSettle();
        expect(api.generateCalls, 0);

        await tester.tap(find.byTooltip(l.planMenuTooltip));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l.planMenuRegenerate));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l.newPlanConfirmAction));
        await tester.pumpAndSettle();
        expect(api.generateCalls, 1);

        // Bloqueado por limite mensal.
        await pumpPlanScreen(
          tester,
          api: api,
          progress: _progress(allowed: false, reason: NewPlanReason.limit),
        );
        await tester.tap(find.byTooltip(l.planMenuTooltip));
        await tester.pumpAndSettle();
        expect(find.text(l.newPlanLimitReached), findsOneWidget);

        // Bloqueado por ciclo em andamento.
        await pumpPlanScreen(
          tester,
          api: api,
          progress: _progress(
            allowed: false,
            reason: NewPlanReason.cycleInProgress,
          ),
        );
        await tester.tap(find.byTooltip(l.planMenuTooltip));
        await tester.pumpAndSettle();
        expect(find.text(l.newPlanLockedShort), findsOneWidget);
      },
    );

    testWidgets(
      'android_menu_does_not_say_cycle_locked_when_disabled_because_generating',
      (tester) async {
        final api = _FakeAppApi()..startResult = GenerationStart.started;
        final controller = WorkoutGenerationController(
          api,
          onWorkoutReady: () {},
          pollInterval: const Duration(days: 1),
        );
        await controller.generate(replacingPlan: true);

        await pumpPlanScreen(
          tester,
          api: api,
          controller: controller,
          progress: _progress(allowed: true, reason: NewPlanReason.notStarted),
          settle: false,
        );

        await tester.tap(find.byTooltip(l.planMenuTooltip));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Enquanto está gerando, o motivo é "Gerando seu novo plano…" (não "Liberado ao concluir...").
        expect(find.text(l.newPlanLockedShort), findsNothing);
        expect(
          find.descendant(
            of: find.byWidgetPredicate((w) => w is PopupMenuItem),
            matching: find.text(l.newPlanGenerating),
          ),
          findsOneWidget,
        );

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(days: 1));
      },
    );

    testWidgets(
      'ios_menu_uses_cupertino_action_sheet_and_moves_disabled_reason_to_message',
      (tester) async {
        final api = _FakeAppApi();
        await pumpPlanScreen(
          tester,
          api: api,
          platform: TargetPlatform.iOS,
          progress: _progress(allowed: true, reason: NewPlanReason.notStarted),
        );

        await tester.tap(find.byTooltip(l.planMenuTooltip));
        await tester.pumpAndSettle();
        expect(find.byType(CupertinoActionSheet), findsOneWidget);
        expect(find.text(l.planMenuRegenerate), findsOneWidget);
        expect(find.text(l.planMenuDownloadPdf), findsOneWidget);
        expect(find.text(l.cancelar), findsOneWidget);
        await tester.tap(find.text(l.cancelar));
        await tester.pumpAndSettle();

        // Desabilitado no iOS: omite a ação de regenerar e põe o motivo na mensagem.
        await pumpPlanScreen(
          tester,
          api: api,
          platform: TargetPlatform.iOS,
          progress: _progress(allowed: false, reason: NewPlanReason.limit),
        );
        await tester.tap(find.byTooltip(l.planMenuTooltip));
        await tester.pumpAndSettle();
        expect(find.byType(CupertinoActionSheet), findsOneWidget);
        expect(find.text(l.planMenuRegenerate), findsNothing);
        expect(find.text(l.newPlanLimitReached), findsOneWidget);
        expect(find.text(l.planMenuDownloadPdf), findsOneWidget);
      },
    );
  });

  group('BodyReportScreen and UpdateMeasuresDialog', () {
    testWidgets(
      'shows_last_weigh_in_ignoring_null_weight_neutral_delta_and_saves_measures',
      (tester) async {
        final api = _FakeAppApi();
        var bodyBuilds = 0;
        final report = BodyReport(
          weight: 80,
          height: 178,
          bmi: 25.2,
          bmiCategory: 'Normal',
          weightChange: 1.5,
          history: [
            (date: DateTime(2026, 10, 10), weight: 78.5),
            (date: DateTime(2026, 11, 20), weight: 80.0),
            // Entrada só de altura (sem peso) não pode sobrescrever "Atualizado em".
            (date: DateTime(2026, 11, 28), weight: null),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appApiProvider.overrideWithValue(api),
              bodyReportProvider.overrideWith((ref) async {
                bodyBuilds++;
                return report;
              }),
            ],
            child: const MaterialApp(
              locale: Locale('pt'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: BodyReportScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(l.reportBodyUpdatedAt('20/11')), findsOneWidget);
        expect(find.text(l.reportBodyUpdatedAt('28/11')), findsNothing);
        final deltaText = tester.widget<Text>(find.text('+1,5 kg'));
        expect(deltaText.style?.color, isNot(Colors.red));
        expect(deltaText.style?.color, isNot(Colors.green));

        await tester.tap(find.text(l.measuresUpdateButton));
        await tester.pumpAndSettle();
        expect(find.text(l.measuresPurposeNote), findsOneWidget);
        await tester.tap(find.text(l.salvar));
        await tester.pumpAndSettle();

        expect(api.savedWeight, 80.0);
        expect(api.savedHeight, 178.0);
        expect(bodyBuilds, 2);
      },
    );

    testWidgets('shows_empty_hint_and_update_button_when_no_measures', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            bodyReportProvider.overrideWith(
              (ref) async => BodyReport(history: const []),
            ),
          ],
          child: const MaterialApp(
            locale: Locale('pt'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: BodyReportScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(l.reportBodyEmptyHint), findsOneWidget);
      expect(find.text(l.measuresUpdateButton), findsOneWidget);
    });
  });

  group('HomeScreen states and regressions', () {
    List<Override> homeOverrides({
      required Future<CurrentWorkout?> Function(Ref) workout,
      Future<TodayWorkout> Function(Ref)? today,
      SubscriptionInfo? subscription,
      bool isActive = true,
      String? userName = 'Ramon Machado',
      WorkoutSessionCache? cache,
    }) => [
      currentWorkoutProvider.overrideWith(workout),
      effectiveTodayWorkoutProvider.overrideWith(
        today ?? (_) async => _today(),
      ),
      subscriptionProvider.overrideWith(
        (_) async =>
            subscription ??
            SubscriptionInfo(
              isValid: isActive,
              isFreeTrial: false,
              dueDate: DateTime(2026, 12, 20),
            ),
      ),
      featureAccessProvider.overrideWithValue(isActive),
      planProgressProvider.overrideWith((_) async => _progress()),
      weeklySummaryProvider.overrideWith((_) async => _summary()),
      frequencyReportProvider.overrideWith(
        (_) async => FrequencyReport.fromJson(const {}),
      ),
      todayTipProvider.overrideWith(
        (_) async => DailyTip(categoria: null, texto: null),
      ),
      lastWorkoutProvider.overrideWith((_) async => null),
      accountStatusProvider.overrideWith(
        (_) async => OnboardingStatus(
          profile: OnboardingProfile(name: userName),
          disclaimerAccepted: true,
          anamnesis: null,
          trainingPreferences: null,
          nextStep: 'DONE',
          completed: true,
        ),
      ),
      workoutSessionCacheProvider.overrideWithValue(
        cache ?? WorkoutSessionCache(_MemoryStore(), () async => null),
      ),
      localeProvider.overrideWith((_) => LocaleController(_MemoryPrefs())),
    ];

    testWidgets('shows_skeleton_while_loading_and_first_name_in_greeting', (
      tester,
    ) async {
      final completer = Completer<CurrentWorkout?>();
      await tester.pumpWidget(
        ProviderScope(
          overrides: homeOverrides(workout: (_) => completer.future),
          child: const MaterialApp(
            locale: Locale('pt'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: HomeScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(find.byType(HomeSkeleton), findsOneWidget);
      expect(find.textContaining('Ramon'), findsOneWidget);
      expect(find.textContaining('Machado'), findsNothing);
    });

    testWidgets('shows_error_card_with_retry_when_workout_load_fails', (
      tester,
    ) async {
      var attempts = 0;
      await tester.pumpWidget(
        ProviderScope(
          overrides: homeOverrides(
            workout: (_) async {
              attempts++;
              throw Exception('offline');
            },
          ),
          child: const MaterialApp(
            locale: Locale('pt'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: HomeScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(HomeErrorCard), findsOneWidget);
      expect(find.text(l.errLoadWorkout), findsOneWidget);
      expect(attempts, 1);

      await tester.tap(find.text(l.btnRetry));
      await tester.pumpAndSettle();
      expect(attempts, 2);
    });

    testWidgets('keeps_offline_cached_in_progress_hero_when_workout_errors', (
      tester,
    ) async {
      final store = _MemoryStore();
      // JWT com payload {"sub":"u1"} para o cache vincular a conta.
      const token = 'eyJhbGciOiJub25lIn0.eyJzdWIiOiJ1MSJ9.sig';
      final cache = WorkoutSessionCache(store, () async => token);
      await cache.open('Treino A', const []);

      await tester.pumpWidget(
        ProviderScope(
          overrides: homeOverrides(
            workout: (_) async => throw Exception('offline'),
            cache: cache,
          ),
          child: const MaterialApp(
            locale: Locale('pt'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: HomeScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(HomeErrorCard), findsNothing);
      expect(find.text(l.workoutStatusInProgress), findsOneWidget);
      expect(find.text(l.btnContinueWorkout), findsOneWidget);
    });

    testWidgets(
      'never_shows_two_enabled_orange_elevated_buttons_when_locked_without_plan',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: homeOverrides(
              workout: (_) async => null,
              isActive: false,
            ),
            child: const MaterialApp(
              locale: Locale('pt'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: HomeScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final enabledElevated = tester
            .widgetList<ElevatedButton>(find.byType(ElevatedButton))
            .where((b) => b.onPressed != null)
            .toList();
        expect(enabledElevated.length, lessThanOrEqualTo(1));
      },
    );
  });
}
