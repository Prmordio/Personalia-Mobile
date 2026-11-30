import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personalia_app/features/home/data/app_api.dart';
import 'package:personalia_app/features/home/state/workout_generation_controller.dart';

class _FakeAppApi extends AppApi {
  _FakeAppApi() : super(Dio());

  int generateCalls = 0;
  GenerationStart started = GenerationStart.started;
  Object? generateError;
  Completer<void>? generateGate;
  int pollsUntilReady = 2;
  int polls = 0;
  String generationStatus = 'running';

  @override
  Future<GenerationStart> generateWorkout({String? language}) async {
    generateCalls++;
    if (generateGate != null) await generateGate!.future;
    if (generateError != null) throw generateError!;
    return started;
  }

  /// Status devolvidos em sequência (o último se repete); vazio → [generationStatus].
  List<String> statusSequence = [];
  int statusCalls = 0;
  int failStatusCallsRemaining = 0;

  /// Troca de plano: ids do plano atual devolvidos em sequência (o último se repete). Vazio →
  /// comportamento da 1ª geração (sem plano até [pollsUntilReady]).
  List<String?> planIdSequence = [];
  Object? currentWorkoutError;
  int failCurrentWorkoutAfterFirstRemaining = 0;
  Completer<void>? currentWorkoutGate;
  Completer<void>? statusGate;

  @override
  Future<String> getGenerationStatus() async {
    statusCalls++;
    if (statusGate != null) await statusGate!.future;
    if (failStatusCallsRemaining > 0) {
      failStatusCallsRemaining--;
      throw Exception('transient network error');
    }
    if (statusSequence.isEmpty) return generationStatus;
    return statusSequence[(statusCalls - 1).clamp(0, statusSequence.length - 1)];
  }

  @override
  Future<CurrentWorkout?> getCurrentWorkout() async {
    polls++;
    if (currentWorkoutGate != null && polls > 1) await currentWorkoutGate!.future;
    if (currentWorkoutError != null) throw currentWorkoutError!;
    if (polls > 1 && failCurrentWorkoutAfterFirstRemaining > 0) {
      failCurrentWorkoutAfterFirstRemaining--;
      throw Exception('transient workout read error');
    }
    if (planIdSequence.isNotEmpty) {
      final id = planIdSequence[(polls - 1).clamp(0, planIdSequence.length - 1)];
      return CurrentWorkout(id: id, name: 'Treino', days: const []);
    }
    return polls >= pollsUntilReady ? CurrentWorkout(id: 'plan', name: 'Treino', days: const []) : null;
  }
}

void main() {
  late _FakeAppApi api;
  late int readyCalls;
  late WorkoutGenerationController controller;

  setUp(() {
    api = _FakeAppApi();
    readyCalls = 0;
    controller = WorkoutGenerationController(
      api,
      onWorkoutReady: () => readyCalls++,
      pollInterval: Duration.zero,
      maxPollAttempts: 5,
    );
  });

  test('should_lock_the_button_while_waiting_for_the_request', () async {
    api.generateGate = Completer<void>();

    final first = controller.generate();
    expect(controller.state, WorkoutGenerationStatus.requesting);

    expect(await controller.generate(), GenerateOutcome.alreadyRunning);
    expect(api.generateCalls, 1);

    api.generateGate!.complete();
    expect(await first, GenerateOutcome.started);
  });

  test('should_poll_until_the_workout_is_ready_and_unlock', () async {
    expect(await controller.generate(), GenerateOutcome.started);
    expect(controller.state, WorkoutGenerationStatus.generating);

    await pumpEventQueue();

    expect(controller.state, WorkoutGenerationStatus.idle);
    expect(readyCalls, 1);
  });

  test('should_ignore_taps_while_generating', () async {
    api.pollsUntilReady = 100;
    await controller.generate();

    expect(await controller.generate(), GenerateOutcome.alreadyRunning);
    expect(api.generateCalls, 1);
  });

  test('should_unlock_and_report_when_subscription_is_required', () async {
    api.started = GenerationStart.subscriptionRequired;

    expect(await controller.generate(), GenerateOutcome.subscriptionRequired);
    expect(controller.state, WorkoutGenerationStatus.idle);
    expect(api.polls, 0);
  });

  test('should_unlock_when_the_request_fails', () async {
    api.generateError = Exception('network');

    expect(await controller.generate(), GenerateOutcome.failed);
    expect(controller.state, WorkoutGenerationStatus.idle);
  });

  test('should_time_out_and_allow_checking_again_without_generating_again', () async {
    api.pollsUntilReady = 7;
    await controller.generate();
    await pumpEventQueue();
    expect(controller.state, WorkoutGenerationStatus.timedOut);

    await controller.checkAgain();

    expect(controller.state, WorkoutGenerationStatus.idle);
    expect(readyCalls, 1);
    expect(api.generateCalls, 1);
  });

  test('should_stop_waiting_and_unlock_when_the_backend_reports_failure', () async {
    api.pollsUntilReady = 100;
    api.generationStatus = 'failed';

    await controller.generate();
    await pumpEventQueue();

    expect(controller.state, WorkoutGenerationStatus.failed);
    expect(controller.isBusy, isFalse);
    expect(readyCalls, 0);
  });

  test('should_allow_generating_again_after_a_failure', () async {
    api.pollsUntilReady = 100;
    api.generationStatus = 'failed';
    await controller.generate();
    await pumpEventQueue();

    expect(await controller.generate(), GenerateOutcome.started);
    expect(api.generateCalls, 2);
  });

  test('should_not_report_failure_when_the_workout_appears_as_the_status_is_cleared', () async {
    api.pollsUntilReady = 2;
    api.generationStatus = 'idle';

    await controller.generate();
    await pumpEventQueue();

    expect(controller.state, WorkoutGenerationStatus.idle);
    expect(readyCalls, 1);
  });

  group('troca de plano (já existe um plano ativo)', () {
    // 1ª consulta = baseline lida antes do POST; o plano anterior ('old') segue ativo.

    test('should_be_ready_only_when_the_current_plan_id_changes', () async {
      api.planIdSequence = ['old', 'old', 'old', 'new'];

      await controller.generate(replacingPlan: true);
      await pumpEventQueue();

      expect(controller.state, WorkoutGenerationStatus.idle);
      expect(readyCalls, 1);
    });

    test('should_report_failure_and_keep_the_old_plan', () async {
      api.planIdSequence = ['old'];
      api.statusSequence = ['running', 'failed'];

      await controller.generate(replacingPlan: true);
      await pumpEventQueue();

      expect(controller.state, WorkoutGenerationStatus.failed);
      expect(readyCalls, 0);
    });

    test('should_not_report_success_when_status_is_idle_but_the_old_plan_is_still_active', () async {
      // Status limpo/expirado no Redis sem o novo plano salvo.
      api.planIdSequence = ['old'];
      api.generationStatus = 'idle';

      await controller.generate(replacingPlan: true);
      await pumpEventQueue();

      expect(controller.state, WorkoutGenerationStatus.failed);
      expect(readyCalls, 0);
    });

    test('should_be_ready_when_the_new_plan_is_saved_as_the_status_is_cleared', () async {
      api.planIdSequence = ['old', 'old', 'new'];
      api.generationStatus = 'idle';

      await controller.generate(replacingPlan: true);
      await pumpEventQueue();

      expect(controller.state, WorkoutGenerationStatus.idle);
      expect(readyCalls, 1);
    });

    test('should_not_start_generating_when_the_current_plan_cannot_be_read', () async {
      api.currentWorkoutError = Exception('network');

      expect(await controller.generate(replacingPlan: true), GenerateOutcome.failed);
      expect(controller.state, WorkoutGenerationStatus.idle);
      expect(api.generateCalls, 0);
    });

    test('should_ignore_transient_network_errors_while_replacing_plan', () async {
      api.failStatusCallsRemaining = 2;
      api.planIdSequence = ['old', 'old', 'old', 'old', 'new'];

      await controller.generate(replacingPlan: true);
      await pumpEventQueue();

      expect(controller.state, WorkoutGenerationStatus.idle);
      expect(readyCalls, 1);
    });

    test('should_time_out_replacement_and_resume_in_replacement_mode_on_check_again', () async {
      api.planIdSequence = ['old', 'old', 'old', 'old', 'old', 'old', 'new'];

      await controller.generate(replacingPlan: true);
      await pumpEventQueue();
      expect(controller.state, WorkoutGenerationStatus.timedOut);
      expect(readyCalls, 0);

      await controller.checkAgain();

      expect(controller.state, WorkoutGenerationStatus.idle);
      expect(readyCalls, 1);
      expect(api.generateCalls, 1);
    });

    test('should_not_report_success_on_check_again_after_the_status_expired', () async {
      // Timeout (~10 min) ≈ TTL do status: depois dele o backend responde 'idle' mesmo sem plano novo.
      api.planIdSequence = ['old'];
      await controller.generate(replacingPlan: true);
      await pumpEventQueue();
      expect(controller.state, WorkoutGenerationStatus.timedOut);

      api.generationStatus = 'idle';
      await controller.checkAgain();

      expect(controller.state, WorkoutGenerationStatus.failed);
      expect(readyCalls, 0);
    });

    test('should_reset_replacement_mode_on_subsequent_initial_generation', () async {
      api.planIdSequence = ['old', 'new'];
      await controller.generate(replacingPlan: true);
      await pumpEventQueue();
      expect(readyCalls, 1);

      // 1ª geração: sem plano → 'idle' é falha, não sucesso.
      api.planIdSequence = [];
      api.polls = 0;
      api.pollsUntilReady = 100;
      api.statusSequence = ['idle'];
      await controller.generate(replacingPlan: false);
      await pumpEventQueue();

      expect(controller.state, WorkoutGenerationStatus.failed);
      expect(readyCalls, 1);
    });

    test('should_never_treat_a_null_plan_id_as_a_saved_replacement', () async {
      api.planIdSequence = ['old', null, null];
      api.generationStatus = 'idle';

      await controller.generate(replacingPlan: true);
      await pumpEventQueue();

      expect(controller.state, WorkoutGenerationStatus.failed);
      expect(readyCalls, 0);
    });

    test('should_ignore_transient_current_workout_errors_while_replacing_plan', () async {
      api.planIdSequence = ['old', 'ignored-1', 'ignored-2', 'new'];
      api.failCurrentWorkoutAfterFirstRemaining = 2;

      await controller.generate(replacingPlan: true);
      await pumpEventQueue();

      expect(controller.state, WorkoutGenerationStatus.idle);
      expect(readyCalls, 1);
    });

    test('should_stop_safely_when_disposed_while_polling_replacement_plan', () async {
      api.planIdSequence = ['old', 'new'];
      api.currentWorkoutGate = Completer<void>();

      await controller.generate(replacingPlan: true);
      await pumpEventQueue();
      controller.dispose();
      api.currentWorkoutGate!.complete();
      await pumpEventQueue();

      expect(readyCalls, 0);
    });

    test('should_stop_safely_when_disposed_while_polling_replacement_status', () async {
      api.planIdSequence = ['old'];
      api.generationStatus = 'failed';
      api.statusGate = Completer<void>();

      await controller.generate(replacingPlan: true);
      await pumpEventQueue();
      controller.dispose();
      api.statusGate!.complete();
      await pumpEventQueue();

      expect(readyCalls, 0);
    });
  });

  test('should_report_the_monthly_limit_without_polling', () async {
    api.planIdSequence = ['old'];
    api.started = GenerationStart.limitReached;

    expect(await controller.generate(replacingPlan: true), GenerateOutcome.limitReached);
    expect(controller.state, WorkoutGenerationStatus.idle);
    expect(api.statusCalls, 0);
  });

  test('should_report_a_plan_cycle_in_progress', () async {
    api.planIdSequence = ['old'];
    api.started = GenerationStart.cycleInProgress;

    expect(await controller.generate(replacingPlan: true), GenerateOutcome.cycleInProgress);
    expect(controller.state, WorkoutGenerationStatus.idle);
  });

  test('should_not_open_the_paywall_for_an_unknown_block_reason', () async {
    api.started = GenerationStart.unavailable;

    expect(await controller.generate(), GenerateOutcome.failed);
    expect(controller.state, WorkoutGenerationStatus.idle);
  });

  group('troca de plano sem plano atual identificável', () {
    test('should_not_generate_when_there_is_no_current_plan', () async {
      api.pollsUntilReady = 100; // getCurrentWorkout() → null

      expect(await controller.generate(replacingPlan: true), GenerateOutcome.failed);
      expect(controller.state, WorkoutGenerationStatus.idle);
      expect(api.generateCalls, 0);
    });

    test('should_not_generate_when_the_current_plan_has_no_id', () async {
      api.planIdSequence = [null];

      expect(await controller.generate(replacingPlan: true), GenerateOutcome.failed);
      expect(controller.state, WorkoutGenerationStatus.idle);
      expect(api.generateCalls, 0);
    });
  });
}
