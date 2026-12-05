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
    test('subscription_required opens the paywall with its own source', () async {
      final api = _FakeAppApi()..startResult = GenerationStart.subscriptionRequired;
      final controller = OnboardingController(OnboardingApi(Dio()), api);

      controller.proceedToGenerate();
      await pumpEventQueue();

      expect(controller.state.step, OnboardingStep.paywall);
      expect(controller.state.paywallSource, paywallSourceSubscriptionRequired);
      expect(controller.state.loading, isFalse);
    });

    test('should_advance_to_done_for_any_other_non_started_generation_outcome', () async {
      for (final startResult in [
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
          'planProgressCompletion': l.planProgressCompletion(63),
          'planProgressAdherence': l.planProgressAdherence,
          'planProgressExpected': l.planProgressExpected(16),
          'planProgressNotStarted': l.planProgressNotStarted,
          'planProgressDaysRemaining': l.planProgressDaysRemaining(40),
          'planProgressRenewed': l.planProgressRenewed,
          'planProgressGenerationsLeft': l.planProgressGenerationsLeft(2, 3),
          'newPlanButton': l.newPlanButton,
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
