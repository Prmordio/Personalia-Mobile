import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personalia_app/core/locale/locale_controller.dart';
import 'package:personalia_app/features/home/data/app_api.dart';
import 'package:personalia_app/features/home/presentation/widgets/no_workout_card.dart';
import 'package:personalia_app/features/home/presentation/widgets/plan_progress_card.dart';
import 'package:personalia_app/features/home/state/workout_generation_controller.dart';
import 'package:personalia_app/features/onboarding/data/onboarding_api.dart';
import 'package:personalia_app/features/onboarding/state/onboarding_controller.dart';
import 'package:personalia_app/l10n/app_localizations.dart';
import 'package:personalia_app/l10n/app_localizations_en.dart';
import 'package:personalia_app/l10n/app_localizations_es.dart';
import 'package:personalia_app/l10n/app_localizations_pt.dart';

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this._handler);

  final Object? Function(RequestOptions options) _handler;
  RequestOptions? lastRequest;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastRequest = options;
    final payload = _handler(options);
    return ResponseBody.fromString(
      jsonEncode(payload),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _MemoryLocaleStore implements LocalePreferenceStore {
  @override
  Future<String?> read() async => 'pt';

  @override
  Future<void> write(String value) async {}
}

class _FakeAppApi extends AppApi {
  _FakeAppApi() : super(Dio());

  int generateCalls = 0;
  String? lastLanguage;
  GenerationStart startResult = GenerationStart.started;
  Object? generateError;
  String generationStatus = 'running';
  PlanProgress? progress;
  int planProgressCalls = 0;

  @override
  Future<GenerationStart> generateWorkout({String? language}) async {
    generateCalls++;
    lastLanguage = language;
    if (generateError != null) throw generateError!;
    return startResult;
  }

  @override
  Future<String> getGenerationStatus() async => generationStatus;

  /// Plano atual (o que está sendo substituído) — mudar o id simula o novo plano salvo;
  /// null simula usuário ainda sem plano (1ª geração).
  String? currentPlanId = 'old-plan';

  @override
  Future<CurrentWorkout?> getCurrentWorkout() async =>
      currentPlanId == null ? null : CurrentWorkout(id: currentPlanId, name: 'Treino', days: const []);

  @override
  Future<PlanProgress> getPlanProgress() async {
    planProgressCalls++;
    return progress ?? _progress();
  }
}

PlanProgress _progress({
  bool hasPlan = true,
  int cycleWeeks = 12,
  DateTime? cycleStartedAt,
  DateTime? cycleEndsAt,
  bool cycleReached = false,
  int daysRemaining = 40,
  int trainingDaysPerWeek = 4,
  int plannedWorkouts = 48,
  int executedWorkouts = 30,
  int expectedToDate = 32,
  int completionPercentage = 63,
  int? adherencePercentage = 94,
  bool newPlanAllowed = false,
  NewPlanReason newPlanReason = NewPlanReason.cycleInProgress,
  int generationsLimit = 3,
  int generationsRemaining = 2,
}) {
  return PlanProgress(
    hasPlan: hasPlan,
    cycleWeeks: cycleWeeks,
    cycleStartedAt: cycleStartedAt,
    cycleEndsAt: cycleEndsAt,
    cycleReached: cycleReached,
    daysRemaining: daysRemaining,
    trainingDaysPerWeek: trainingDaysPerWeek,
    plannedWorkouts: plannedWorkouts,
    executedWorkouts: executedWorkouts,
    expectedToDate: expectedToDate,
    completionPercentage: completionPercentage,
    adherencePercentage: adherencePercentage,
    newPlanAllowed: newPlanAllowed,
    newPlanReason: newPlanReason,
    generationsLimit: generationsLimit,
    generationsRemaining: generationsRemaining,
  );
}

void main() {
  group('PlanProgress.fromJson', () {
    test('should_parse_the_plan_dashboard', () {
      final progress = PlanProgress.fromJson({
        'hasPlan': true,
        'planName': 'ABC',
        'cycle': {
          'weeks': 12,
          'startedAt': '2026-09-01T10:00:00.000Z',
          'endsAt': '2026-12-01T10:00:00.000Z',
          'reached': false,
          'daysRemaining': 40,
        },
        'trainingDaysPerWeek': 4,
        'plannedWorkouts': 48,
        'executedWorkouts': 30,
        'expectedToDate': 32,
        'completionPercentage': 63,
        'adherencePercentage': 94,
        'newPlan': {
          'allowed': true,
          'reason': 'subscription_renewed',
          'generationsUsed': 1,
          'generationsLimit': 3,
          'generationsRemaining': 2,
        },
      });

      expect(progress.hasPlan, isTrue);
      expect(progress.cycleWeeks, 12);
      expect(progress.cycleStarted, isTrue);
      expect(progress.cycleStartedAt, DateTime.utc(2026, 9, 1, 10));
      expect(progress.cycleEndsAt, DateTime.utc(2026, 12, 1, 10));
      expect(progress.cycleReached, isFalse);
      expect(progress.daysRemaining, 40);
      expect(progress.trainingDaysPerWeek, 4);
      expect(progress.plannedWorkouts, 48);
      expect(progress.executedWorkouts, 30);
      expect(progress.expectedToDate, 32);
      expect(progress.completionPercentage, 63);
      expect(progress.adherencePercentage, 94);
      expect(progress.newPlanAllowed, isTrue);
      expect(progress.newPlanReason, NewPlanReason.subscriptionRenewed);
      expect(progress.generationsLimit, 3);
      expect(progress.generationsRemaining, 2);
    });

    test('should_handle_a_cycle_not_started_and_unknown_reasons', () {
      final progress = PlanProgress.fromJson({
        'hasPlan': true,
        'cycle': {'weeks': 12, 'startedAt': null, 'reached': false},
        'plannedWorkouts': 36,
        'adherencePercentage': null,
        'newPlan': {'allowed': false, 'reason': 'something_new'},
      });

      expect(progress.cycleStarted, isFalse);
      expect(progress.adherencePercentage, isNull);
      expect(progress.newPlanReason, NewPlanReason.unknown);
    });

    test('should_parse_all_known_new_plan_reasons', () {
      final cases = <String?, NewPlanReason>{
        'no_plan': NewPlanReason.noPlan,
        'not_started': NewPlanReason.notStarted,
        'cycle_completed': NewPlanReason.cycleCompleted,
        'subscription_renewed': NewPlanReason.subscriptionRenewed,
        'limit': NewPlanReason.limit,
        'cycle_in_progress': NewPlanReason.cycleInProgress,
        null: NewPlanReason.unknown,
        'unexpected': NewPlanReason.unknown,
      };
      for (final entry in cases.entries) {
        final progress = PlanProgress.fromJson({
          'hasPlan': true,
          'newPlan': {'allowed': false, 'reason': entry.key},
        });
        expect(progress.newPlanReason, entry.value, reason: 'reason=${entry.key}');
      }
    });

    test('should_default_cleanly_when_cycle_and_newPlan_are_missing_or_null', () {
      for (final payload in [
        <String, dynamic>{},
        <String, dynamic>{'hasPlan': false, 'cycle': null, 'newPlan': null},
      ]) {
        final progress = PlanProgress.fromJson(payload);
        expect(progress.hasPlan, isFalse);
        expect(progress.cycleWeeks, 0);
        expect(progress.cycleStartedAt, isNull);
        expect(progress.cycleEndsAt, isNull);
        expect(progress.cycleStarted, isFalse);
        expect(progress.cycleReached, isFalse);
        expect(progress.daysRemaining, 0);
        expect(progress.trainingDaysPerWeek, 0);
        expect(progress.plannedWorkouts, 0);
        expect(progress.executedWorkouts, 0);
        expect(progress.expectedToDate, 0);
        expect(progress.completionPercentage, 0);
        expect(progress.adherencePercentage, isNull);
        expect(progress.newPlanAllowed, isFalse);
        expect(progress.newPlanReason, NewPlanReason.unknown);
        expect(progress.generationsLimit, 0);
        expect(progress.generationsRemaining, 0);
      }
    });

    test('should_handle_invalid_dates_and_double_numbers', () {
      final progress = PlanProgress.fromJson({
        'hasPlan': true,
        'cycle': {
          'weeks': 12.0,
          'startedAt': 'not-a-date',
          'endsAt': 123456,
          'daysRemaining': 15.8,
        },
        'plannedWorkouts': 36.0,
        'adherencePercentage': 87.9,
      });

      expect(progress.cycleWeeks, 12);
      expect(progress.cycleStartedAt, isNull);
      expect(progress.cycleEndsAt, isNull);
      expect(progress.daysRemaining, 15);
      expect(progress.plannedWorkouts, 36);
      expect(progress.adherencePercentage, 87);
    });

    test('should_not_throw_when_json_fields_have_bad_types', () {
      final progress = PlanProgress.fromJson({
        'hasPlan': 'true',
        'cycle': ['not', 'a', 'map'],
        'trainingDaysPerWeek': '4',
        'plannedWorkouts': true,
        'executedWorkouts': {'bad': 1},
        'expectedToDate': '10',
        'completionPercentage': '50',
        'adherencePercentage': '90',
        'newPlan': 'not-a-map',
      });

      expect(progress.hasPlan, isFalse);
      expect(progress.cycleWeeks, 0);
      expect(progress.trainingDaysPerWeek, 0);
      expect(progress.plannedWorkouts, 0);
      expect(progress.adherencePercentage, isNull);
      expect(progress.newPlanAllowed, isFalse);
      expect(progress.newPlanReason, NewPlanReason.unknown);
    });

    test('should_not_throw_when_nested_cycle_and_newPlan_fields_have_bad_types', () {
      final progress = PlanProgress.fromJson({
        'hasPlan': true,
        'cycle': {
          'weeks': '12',
          'startedAt': 12345,
          'endsAt': true,
          'reached': 'true',
          'daysRemaining': '30',
        },
        'newPlan': {
          'allowed': 1,
          'reason': 404,
          'generationsLimit': '3',
          'generationsRemaining': false,
        },
      });

      expect(progress.hasPlan, isTrue);
      expect(progress.cycleWeeks, 0);
      expect(progress.cycleStartedAt, isNull);
      expect(progress.cycleEndsAt, isNull);
      expect(progress.cycleReached, isFalse);
      expect(progress.daysRemaining, 0);
      expect(progress.newPlanAllowed, isFalse);
      expect(progress.newPlanReason, NewPlanReason.unknown);
      expect(progress.generationsLimit, 0);
      expect(progress.generationsRemaining, 0);
    });
  });

  group('AppApi plan generation and progress endpoints', () {
    test('should_map_generate_workout_responses_to_GenerationStart', () async {
      final cases = <(Object?, GenerationStart)>[
        ({'started': true}, GenerationStart.started),
        ({'started': false, 'reason': 'limit'}, GenerationStart.limitReached),
        ({'started': false, 'reason': 'cycle_in_progress'}, GenerationStart.cycleInProgress),
        ({'started': false, 'reason': 'subscription_required'}, GenerationStart.subscriptionRequired),
        // Motivo desconhecido não pode abrir o paywall para quem já assina.
        ({'started': false, 'reason': 'anything_else'}, GenerationStart.unavailable),
        ({'started': false}, GenerationStart.subscriptionRequired),
        ('ok', GenerationStart.started),
      ];

      for (final (responseBody, expected) in cases) {
        final dio = Dio();
        dio.httpClientAdapter = _StubAdapter((_) => responseBody);
        final api = AppApi(dio);

        expect(await api.generateWorkout(language: 'en'), expected, reason: 'body=$responseBody');
      }
    });

    test('should_fetch_plan_progress_from_endpoint', () async {
      final dio = Dio();
      final adapter = _StubAdapter(
        (_) => {
          'hasPlan': true,
          'cycle': {'weeks': 12, 'daysRemaining': 20, 'reached': false},
          'trainingDaysPerWeek': 3,
          'plannedWorkouts': 36,
          'executedWorkouts': 10,
          'expectedToDate': 12,
          'completionPercentage': 28,
          'adherencePercentage': 83,
          'newPlan': {
            'allowed': false,
            'reason': 'cycle_in_progress',
            'generationsLimit': 3,
            'generationsRemaining': 2,
          },
        },
      );
      dio.httpClientAdapter = adapter;
      final api = AppApi(dio);

      final progress = await api.getPlanProgress();

      expect(adapter.lastRequest?.path, '/app/workout/plan-progress');
      expect(adapter.lastRequest?.method, 'GET');
      expect(progress.hasPlan, isTrue);
      expect(progress.plannedWorkouts, 36);
      expect(progress.adherencePercentage, 83);
      expect(progress.newPlanReason, NewPlanReason.cycleInProgress);
    });

    test('should_throw_FormatException_when_plan_progress_payload_is_not_a_map', () async {
      for (final payload in <Object?>[null, const ['unexpected'], 'error-text', 42]) {
        final dio = Dio();
        dio.httpClientAdapter = _StubAdapter((_) => payload);
        final api = AppApi(dio);

        await expectLater(
          api.getPlanProgress(),
          throwsA(isA<FormatException>()),
          reason: 'payload=$payload',
        );
      }
    });

    test('should_parse_current_workout_id_only_when_string', () async {
      final cases = <(Object?, String?)>[
        ('plan-123', 'plan-123'),
        (42, null),
        (null, null),
        (true, null),
      ];

      for (final (rawId, expectedId) in cases) {
        final dio = Dio();
        dio.httpClientAdapter = _StubAdapter(
          (_) => {
            'lastWorkout': {'id': rawId, 'name': 'Treino A', 'days': []},
          },
        );
        final api = AppApi(dio);

        final workout = await api.getCurrentWorkout();
        expect(workout?.id, expectedId, reason: 'rawId=$rawId');
      }
    });
  });

  group('PlanProgressCard widget', () {
    Future<void> pumpCard(
      WidgetTester tester, {
      required Future<PlanProgress> Function(Ref) progressBuilder,
      bool isActive = true,
      _FakeAppApi? api,
      WorkoutGenerationController? controller,
      Locale locale = const Locale('pt'),
    }) async {
      final fakeApi = api ?? _FakeAppApi();
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            planProgressProvider.overrideWith(progressBuilder),
            localeProvider.overrideWith((_) => LocaleController(_MemoryLocaleStore())),
            workoutGenerationProvider.overrideWith(
              (_) =>
                  controller ??
                  WorkoutGenerationController(
                    fakeApi,
                    onWorkoutReady: () {},
                    pollInterval: const Duration(days: 1),
                    maxPollAttempts: 1,
                  ),
            ),
          ],
          child: MaterialApp(
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: SingleChildScrollView(child: PlanProgressCard(isActive: isActive))),
          ),
        ),
      );
    }

    testWidgets('should_hide_card_when_hasPlan_is_false', (tester) async {
      await pumpCard(tester, progressBuilder: (_) async => _progress(hasPlan: false));
      await tester.pumpAndSettle();

      expect(find.byType(Card), findsNothing);
    });

    testWidgets('should_hide_card_while_loading', (tester) async {
      final completer = Completer<PlanProgress>();
      await pumpCard(tester, progressBuilder: (_) => completer.future);
      await tester.pump();

      expect(find.byType(Card), findsNothing);
    });

    testWidgets('should_show_error_state_when_loading_plan_progress_fails', (tester) async {
      await pumpCard(tester, progressBuilder: (_) async => throw Exception('offline'));
      await tester.pumpAndSettle();

      expect(find.byType(Card), findsOneWidget);
      expect(find.text(AppLocalizationsPt().errLoadPlanProgress), findsOneWidget);
    });

    testWidgets('should_render_stats_progress_and_days_remaining_for_active_cycle', (tester) async {
      await pumpCard(
        tester,
        progressBuilder: (_) async => _progress(
          cycleStartedAt: DateTime.utc(2026, 9, 1),
          daysRemaining: 40,
          trainingDaysPerWeek: 4,
          plannedWorkouts: 48,
          executedWorkouts: 30,
          expectedToDate: 32,
          completionPercentage: 63,
          adherencePercentage: 94,
        ),
      );
      await tester.pumpAndSettle();

      final l = AppLocalizationsPt();
      expect(find.text(l.planProgressTitle), findsOneWidget);
      expect(find.text(l.planProgressGoal(4, 12)), findsOneWidget);
      expect(find.text('30/48'), findsOneWidget);
      expect(find.text(l.planProgressCompletion(63)), findsOneWidget);
      expect(find.text('94%'), findsOneWidget);
      expect(
        find.text('${l.planProgressExpected(32)} · ${l.planProgressDaysRemaining(40)}'),
        findsOneWidget,
      );
      final bar = tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator));
      expect(bar.value, closeTo(30 / 48, 0.001));
    });

    testWidgets('should_clamp_progress_bar_when_planned_is_zero_or_exceeded', (tester) async {
      await pumpCard(
        tester,
        progressBuilder: (_) async => _progress(plannedWorkouts: 0, executedWorkouts: 5),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).value,
        0.0,
      );

      await pumpCard(
        tester,
        progressBuilder: (_) async => _progress(plannedWorkouts: 10, executedWorkouts: 15),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).value,
        1.0,
      );
    });

    testWidgets('should_show_not_started_caption_and_dash_when_cycle_not_started', (tester) async {
      await pumpCard(
        tester,
        progressBuilder: (_) async => _progress(
          cycleStartedAt: null,
          executedWorkouts: 0,
          expectedToDate: 0,
          adherencePercentage: null,
        ),
      );
      await tester.pumpAndSettle();

      final l = AppLocalizationsPt();
      expect(find.text('—'), findsOneWidget);
      expect(find.text(l.planProgressNotStarted), findsOneWidget);
    });

    testWidgets('should_omit_days_remaining_when_cycle_is_reached', (tester) async {
      await pumpCard(
        tester,
        progressBuilder: (_) async => _progress(
          cycleStartedAt: DateTime.utc(2026, 6, 1),
          cycleReached: true,
          daysRemaining: 0,
          expectedToDate: 48,
        ),
      );
      await tester.pumpAndSettle();

      final l = AppLocalizationsPt();
      expect(find.text(l.planProgressExpected(48)), findsOneWidget);
      expect(find.textContaining(l.planProgressDaysRemaining(0)), findsNothing);
    });

    testWidgets('should_color_adherence_by_thresholds', (tester) async {
      final cases = <(int?, Color?)>[
        (80, Colors.green),
        (79, Colors.amber.shade800),
        (50, Colors.amber.shade800),
        (49, Colors.red),
        (null, null),
      ];
      for (final (adherence, expectedColor) in cases) {
        await pumpCard(
          tester,
          progressBuilder: (_) async => _progress(adherencePercentage: adherence),
        );
        await tester.pumpAndSettle();

        final label = adherence != null ? '$adherence%' : '—';
        final text = tester.widget<Text>(find.text(label));
        expect(text.style?.color, expectedColor, reason: 'adherence=$adherence');
      }
    });

    testWidgets('should_show_highlighted_button_for_cycle_completed_and_subscription_renewed', (tester) async {
      final l = AppLocalizationsPt();
      for (final (reason, expectedHighlight) in [
        (NewPlanReason.cycleCompleted, l.planProgressCycleDone),
        (NewPlanReason.subscriptionRenewed, l.planProgressRenewed),
      ]) {
        await pumpCard(
          tester,
          progressBuilder: (_) async => _progress(
            newPlanAllowed: true,
            newPlanReason: reason,
            generationsLimit: 3,
            generationsRemaining: 2,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(expectedHighlight), findsOneWidget);
        expect(find.widgetWithText(FilledButton, l.newPlanButton), findsOneWidget);
        expect(find.text(l.planProgressGenerationsLeft(2, 3)), findsOneWidget);
      }
    });

    testWidgets('should_show_swap_text_button_when_not_started', (tester) async {
      final l = AppLocalizationsPt();
      await pumpCard(
        tester,
        progressBuilder: (_) async => _progress(
          cycleStartedAt: null,
          adherencePercentage: null,
          newPlanAllowed: true,
          newPlanReason: NewPlanReason.notStarted,
          generationsLimit: 3,
          generationsRemaining: 3,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.widgetWithText(TextButton, l.newPlanSwapButton), findsOneWidget);
      expect(find.text(l.planProgressGenerationsLeft(3, 3)), findsOneWidget);
      expect(find.byType(FilledButton), findsNothing);
    });

    testWidgets('should_generate_a_replacement_when_swap_is_confirmed', (tester) async {
      final l = AppLocalizationsPt();
      final api = _FakeAppApi()..startResult = GenerationStart.started;
      final controller = WorkoutGenerationController(
        api,
        onWorkoutReady: () {},
        pollInterval: const Duration(milliseconds: 10),
        maxPollAttempts: 1,
      );
      await pumpCard(
        tester,
        api: api,
        controller: controller,
        progressBuilder: (_) async => _progress(
          cycleStartedAt: null,
          newPlanAllowed: true,
          newPlanReason: NewPlanReason.notStarted,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(TextButton, l.newPlanSwapButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.newPlanConfirmAction));
      await tester.pump();

      expect(api.generateCalls, 1);
      expect(find.text(l.newPlanGenerating), findsOneWidget);
      // Esgota o único poll (status 'running' → timedOut) para não deixar timer pendente.
      await tester.pump(const Duration(milliseconds: 20));
      await tester.pumpAndSettle();
    });

    testWidgets('should_refresh_plan_progress_when_generation_is_blocked', (tester) async {
      final l = AppLocalizationsPt();
      for (final result in [GenerationStart.limitReached, GenerationStart.cycleInProgress]) {
        var builds = 0;
        final api = _FakeAppApi()..startResult = result;
        await pumpCard(
          tester,
          api: api,
          progressBuilder: (_) async {
            builds++;
            return _progress(newPlanAllowed: true, newPlanReason: NewPlanReason.cycleCompleted);
          },
        );
        await tester.pumpAndSettle();
        expect(builds, 1);

        await tester.tap(find.text(l.newPlanButton));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l.newPlanConfirmAction));
        await tester.pumpAndSettle();

        expect(builds, 2, reason: 'result=$result');
      }
    });

    testWidgets('should_open_subscription_dialog_when_replacement_needs_subscription', (tester) async {
      final l = AppLocalizationsPt();
      final api = _FakeAppApi()..startResult = GenerationStart.subscriptionRequired;
      await pumpCard(
        tester,
        api: api,
        progressBuilder: (_) async => _progress(newPlanAllowed: true, newPlanReason: NewPlanReason.subscriptionRenewed),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text(l.newPlanButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.newPlanConfirmAction));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(api.generateCalls, 1);
      expect(find.byType(AlertDialog), findsOneWidget);
    });

    testWidgets('should_hide_a_stale_failure_when_no_new_plan_is_allowed', (tester) async {
      final l = AppLocalizationsPt();
      final api = _FakeAppApi()
        ..startResult = GenerationStart.started
        ..generationStatus = 'failed';
      final controller = WorkoutGenerationController(
        api,
        onWorkoutReady: () {},
        pollInterval: const Duration(milliseconds: 10),
        maxPollAttempts: 2,
      );
      await controller.generate(replacingPlan: true);
      await tester.pump(const Duration(milliseconds: 20));
      expect(controller.state, WorkoutGenerationStatus.failed);

      await pumpCard(
        tester,
        api: api,
        controller: controller,
        progressBuilder: (_) async => _progress(newPlanAllowed: false, newPlanReason: NewPlanReason.limit),
      );
      await tester.pumpAndSettle();

      expect(find.text(l.newPlanFailed), findsNothing);
      expect(find.text(l.newPlanLimitReached), findsOneWidget);
    });

    testWidgets('should_not_show_first_generation_timeout_on_the_plan_card', (tester) async {
      final l = AppLocalizationsPt();
      final api = _FakeAppApi()
        ..currentPlanId = null
        ..startResult = GenerationStart.started
        ..generationStatus = 'running';
      final controller = WorkoutGenerationController(
        api,
        onWorkoutReady: () {},
        pollInterval: const Duration(milliseconds: 10),
        maxPollAttempts: 1,
      );
      // 1ª geração (NoWorkoutCard), não troca de plano.
      await controller.generate();
      await tester.pump(const Duration(milliseconds: 20));
      expect(controller.state, WorkoutGenerationStatus.timedOut);
      expect(controller.isReplacingPlan, isFalse);

      await pumpCard(
        tester,
        api: api,
        controller: controller,
        progressBuilder: (_) async => _progress(newPlanAllowed: true, newPlanReason: NewPlanReason.cycleCompleted),
      );
      await tester.pumpAndSettle();

      expect(find.text(l.noWorkoutTimedOutTitle), findsNothing);
      expect(find.text(l.newPlanButton), findsOneWidget);
    });

    testWidgets('should_not_show_first_generation_failure_on_the_plan_card', (tester) async {
      final l = AppLocalizationsPt();
      final api = _FakeAppApi()
        ..currentPlanId = null
        ..startResult = GenerationStart.started
        ..generationStatus = 'failed';
      final controller = WorkoutGenerationController(
        api,
        onWorkoutReady: () {},
        pollInterval: const Duration(milliseconds: 10),
        maxPollAttempts: 1,
      );
      await controller.generate();
      await tester.pump(const Duration(milliseconds: 20));
      expect(controller.state, WorkoutGenerationStatus.failed);
      expect(controller.isReplacingPlan, isFalse);

      await pumpCard(
        tester,
        api: api,
        controller: controller,
        progressBuilder: (_) async => _progress(newPlanAllowed: true, newPlanReason: NewPlanReason.cycleCompleted),
      );
      await tester.pumpAndSettle();

      expect(find.text(l.newPlanFailed), findsNothing);
      expect(find.text(l.newPlanButton), findsOneWidget);
    });

    testWidgets('should_show_limit_message_when_monthly_limit_reached', (tester) async {
      final l = AppLocalizationsPt();
      await pumpCard(
        tester,
        progressBuilder: (_) async => _progress(
          newPlanAllowed: false,
          newPlanReason: NewPlanReason.limit,
          generationsRemaining: 0,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(l.newPlanLimitReached), findsOneWidget);
      expect(find.byType(FilledButton), findsNothing);
      expect(find.byType(TextButton), findsNothing);
    });

    testWidgets('should_hide_new_plan_actions_when_inactive_or_cycle_in_progress', (tester) async {
      final l = AppLocalizationsPt();
      await pumpCard(
        tester,
        isActive: false,
        progressBuilder: (_) async => _progress(
          newPlanAllowed: true,
          newPlanReason: NewPlanReason.cycleCompleted,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(l.newPlanButton), findsNothing);

      await pumpCard(
        tester,
        isActive: true,
        progressBuilder: (_) async => _progress(
          newPlanAllowed: false,
          newPlanReason: NewPlanReason.cycleInProgress,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(FilledButton), findsNothing);
      expect(find.byType(TextButton), findsNothing);
    });

    testWidgets('should_confirm_before_generating_and_show_generating_indicator', (tester) async {
      final l = AppLocalizationsPt();
      final api = _FakeAppApi()..startResult = GenerationStart.started;
      final controller = WorkoutGenerationController(
        api,
        onWorkoutReady: () {},
        pollInterval: const Duration(days: 1),
        maxPollAttempts: 1,
      );

      await pumpCard(
        tester,
        api: api,
        controller: controller,
        progressBuilder: (_) async => _progress(
          newPlanAllowed: true,
          newPlanReason: NewPlanReason.cycleCompleted,
        ),
      );
      await tester.pumpAndSettle();

      // Canceling the confirmation dialog must not start generation.
      await tester.tap(find.widgetWithText(FilledButton, l.newPlanButton));
      await tester.pumpAndSettle();
      expect(find.text(l.newPlanConfirmTitle), findsOneWidget);
      await tester.tap(find.text(l.cancelar));
      await tester.pumpAndSettle();
      expect(api.generateCalls, 0);

      // Confirming starts replacement generation and switches to progress indicator.
      await tester.tap(find.widgetWithText(FilledButton, l.newPlanButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.newPlanConfirmAction));
      await tester.pump();

      expect(api.generateCalls, 1);
      expect(find.text(l.newPlanGenerating), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Dispose controller before test ends so no pending timer remains.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(days: 1));
    });

    testWidgets('should_show_snackbars_for_limit_cycle_in_progress_and_failed_start', (tester) async {
      final l = AppLocalizationsPt();
      final cases = <(GenerationStart?, Object?, String)>[
        (GenerationStart.limitReached, null, l.newPlanLimitReached),
        (GenerationStart.cycleInProgress, null, l.newPlanLocked),
        (GenerationStart.unavailable, null, l.errCannotStartGeneration),
        (null, Exception('network'), l.errCannotStartGeneration),
      ];

      for (final (startResult, error, expectedMessage) in cases) {
        final api = _FakeAppApi()
          ..startResult = startResult ?? GenerationStart.started
          ..generateError = error;

        await pumpCard(
          tester,
          api: api,
          progressBuilder: (_) async => _progress(
            newPlanAllowed: true,
            newPlanReason: NewPlanReason.subscriptionRenewed,
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.widgetWithText(FilledButton, l.newPlanButton));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l.newPlanConfirmAction));
        await tester.pumpAndSettle();

        expect(find.text(expectedMessage), findsOneWidget, reason: 'expected=$expectedMessage');
      }
    });

    testWidgets('should_show_failed_message_when_generation_fails', (tester) async {
      final l = AppLocalizationsPt();
      final api = _FakeAppApi()
        ..startResult = GenerationStart.started
        ..generationStatus = 'failed';
      final controller = WorkoutGenerationController(
        api,
        onWorkoutReady: () {},
        pollInterval: const Duration(milliseconds: 10),
        maxPollAttempts: 2,
      );
      await controller.generate(replacingPlan: true);
      await tester.pump(const Duration(milliseconds: 20));
      expect(controller.state, WorkoutGenerationStatus.failed);

      await pumpCard(
        tester,
        api: api,
        controller: controller,
        progressBuilder: (_) async => _progress(
          newPlanAllowed: true,
          newPlanReason: NewPlanReason.cycleCompleted,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(l.newPlanFailed), findsOneWidget);
    });

    testWidgets('should_offer_check_again_instead_of_generate_when_replacement_times_out', (tester) async {
      final l = AppLocalizationsPt();
      final api = _FakeAppApi()
        ..startResult = GenerationStart.started
        ..generationStatus = 'running';
      final controller = WorkoutGenerationController(
        api,
        onWorkoutReady: () {},
        pollInterval: const Duration(milliseconds: 10),
        maxPollAttempts: 1,
      );
      await controller.generate(replacingPlan: true);
      await tester.pump(const Duration(milliseconds: 20));
      expect(controller.state, WorkoutGenerationStatus.timedOut);

      await pumpCard(
        tester,
        api: api,
        controller: controller,
        progressBuilder: (_) async => _progress(
          newPlanAllowed: true,
          newPlanReason: NewPlanReason.cycleCompleted,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(l.noWorkoutTimedOutTitle), findsOneWidget);
      expect(find.text(l.newPlanButton), findsNothing);

      await tester.tap(find.text(l.btnCheckAgain));
      await tester.pump(const Duration(milliseconds: 20));
      // Só reconsultou o status — não disparou uma segunda geração.
      expect(api.generateCalls, 1);
      await tester.pumpAndSettle();
    });

    testWidgets(
      'should_show_failed_message_and_generate_button_when_check_again_sees_expired_status_with_old_plan',
      (tester) async {
        final l = AppLocalizationsPt();
        final api = _FakeAppApi()
          ..startResult = GenerationStart.started
          ..generationStatus = 'running';
        var readyCalls = 0;
        final controller = WorkoutGenerationController(
          api,
          onWorkoutReady: () => readyCalls++,
          pollInterval: const Duration(milliseconds: 10),
          maxPollAttempts: 1,
        );
        await controller.generate(replacingPlan: true);
        await tester.pump(const Duration(milliseconds: 20));
        expect(controller.state, WorkoutGenerationStatus.timedOut);

        await pumpCard(
          tester,
          api: api,
          controller: controller,
          progressBuilder: (_) async => _progress(
            newPlanAllowed: true,
            newPlanReason: NewPlanReason.cycleCompleted,
          ),
        );
        await tester.pumpAndSettle();

        // Status expirou no Redis ('idle'), mas o plano antigo ainda é o ativo.
        api.generationStatus = 'idle';
        await tester.tap(find.text(l.btnCheckAgain));
        await tester.pump(const Duration(milliseconds: 20));
        await tester.pumpAndSettle();

        expect(controller.state, WorkoutGenerationStatus.failed);
        expect(readyCalls, 0);
        expect(api.generateCalls, 1);
        expect(find.text(l.newPlanFailed), findsOneWidget);
        expect(find.widgetWithText(FilledButton, l.newPlanButton), findsOneWidget);
      },
    );
  });

  group('NoWorkoutCard limit and cycle snackbars', () {
    testWidgets('should_show_snackbars_for_limitReached_and_cycleInProgress', (tester) async {
      final l = AppLocalizationsPt();
      for (final (result, expectedMessage) in [
        (GenerationStart.limitReached, l.newPlanLimitReached),
        (GenerationStart.cycleInProgress, l.newPlanLocked),
      ]) {
        final api = _FakeAppApi()..startResult = result;
        await tester.pumpWidget(
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              localeProvider.overrideWith((_) => LocaleController(_MemoryLocaleStore())),
              workoutGenerationProvider.overrideWith(
                (_) => WorkoutGenerationController(
                  api,
                  onWorkoutReady: () {},
                  pollInterval: Duration.zero,
                  maxPollAttempts: 1,
                ),
              ),
            ],
            child: const MaterialApp(
              locale: Locale('pt'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(body: NoWorkoutCard()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text(l.generateWorkoutButton));
        await tester.pumpAndSettle();

        expect(find.text(expectedMessage), findsOneWidget, reason: 'result=$result');
      }
    });
  });

  group('OnboardingController non-started outcomes', () {
    test('should_advance_to_done_for_any_non_started_generation_outcome', () async {
      for (final startResult in [
        GenerationStart.subscriptionRequired,
        GenerationStart.limitReached,
        GenerationStart.cycleInProgress,
        GenerationStart.unavailable,
      ]) {
        final api = _FakeAppApi()..startResult = startResult;
        final controller = OnboardingController(OnboardingApi(Dio()), api);

        controller.proceedToGenerate();
        await pumpEventQueue();

        expect(controller.state.step, OnboardingStep.done, reason: 'start=$startResult');
        expect(controller.state.loading, isFalse, reason: 'start=$startResult');
      }
    });
  });

  group('l10n completeness across pt, en, es', () {
    test('should_provide_non_empty_plan_progress_and_new_plan_strings_in_all_locales', () {
      final locales = <AppLocalizations>[
        AppLocalizationsPt(),
        AppLocalizationsEn(),
        AppLocalizationsEs(),
      ];

      for (final l in locales) {
        final values = <String, String>{
          'planProgressTitle': l.planProgressTitle,
          'planProgressCompletion': l.planProgressCompletion(63),
          'planProgressGoal': l.planProgressGoal(4, 12),
          'planProgressAdherence': l.planProgressAdherence,
          'planProgressExpected': l.planProgressExpected(16),
          'planProgressNotStarted': l.planProgressNotStarted,
          'planProgressDaysRemaining': l.planProgressDaysRemaining(40),
          'planProgressCycleDone': l.planProgressCycleDone,
          'planProgressRenewed': l.planProgressRenewed,
          'planProgressGenerationsLeft': l.planProgressGenerationsLeft(2, 3),
          'newPlanButton': l.newPlanButton,
          'newPlanSwapButton': l.newPlanSwapButton,
          'newPlanGenerating': l.newPlanGenerating,
          'newPlanFailed': l.newPlanFailed,
          'newPlanConfirmTitle': l.newPlanConfirmTitle,
          'newPlanConfirmBody': l.newPlanConfirmBody,
          'newPlanConfirmAction': l.newPlanConfirmAction,
          'newPlanLimitReached': l.newPlanLimitReached,
          'newPlanLocked': l.newPlanLocked,
          'errLoadPlanProgress': l.errLoadPlanProgress,
        };

        for (final entry in values.entries) {
          expect(
            entry.value.trim(),
            isNotEmpty,
            reason: 'locale=${l.localeName} key=${entry.key}',
          );
        }
        expect(l.planProgressCompletion(63), contains('63'));
        expect(l.planProgressGoal(4, 12), allOf(contains('4'), contains('12')));
        expect(l.planProgressExpected(16), contains('16'));
        expect(l.planProgressDaysRemaining(40), contains('40'));
        expect(l.planProgressGenerationsLeft(2, 3), allOf(contains('2'), contains('3')));
      }
    });

    test('should_use_singular_and_plural_forms_in_all_locales', () {
      expect(AppLocalizationsPt().planProgressExpected(1), '1 treino esperado até hoje');
      expect(AppLocalizationsPt().planProgressExpected(2), '2 treinos esperados até hoje');
      expect(AppLocalizationsPt().planProgressDaysRemaining(1), 'Falta 1 dia para concluir o ciclo');
      expect(AppLocalizationsPt().planProgressDaysRemaining(5), 'Faltam 5 dias para concluir o ciclo');

      expect(AppLocalizationsEn().planProgressExpected(1), '1 workout expected so far');
      expect(AppLocalizationsEn().planProgressExpected(2), '2 workouts expected so far');
      expect(AppLocalizationsEn().planProgressDaysRemaining(1), '1 day left in the cycle');
      expect(AppLocalizationsEn().planProgressDaysRemaining(5), '5 days left in the cycle');

      expect(AppLocalizationsEs().planProgressExpected(1), '1 entrenamiento esperado hasta hoy');
      expect(AppLocalizationsEs().planProgressExpected(2), '2 entrenamientos esperados hasta hoy');
      expect(AppLocalizationsEs().planProgressDaysRemaining(1), 'Falta 1 día para completar el ciclo');
      expect(AppLocalizationsEs().planProgressDaysRemaining(5), 'Faltan 5 días para completar el ciclo');
    });
  });
}
