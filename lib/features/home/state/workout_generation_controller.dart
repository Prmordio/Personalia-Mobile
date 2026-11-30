import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/app_api.dart';

/// - requesting: aguardando a resposta do POST /app/workout/generate;
/// - generating: backend aceitou — consultando o treino até ele aparecer;
/// - failed: o backend avisou que a geração terminou sem treino (ex.: falha no agente);
/// - timedOut: passou do tempo normal sem aparecer (o treino ainda pode chegar depois).
enum WorkoutGenerationStatus { idle, requesting, generating, failed, timedOut }

enum GenerateOutcome { started, subscriptionRequired, limitReached, cycleInProgress, alreadyRunning, failed }

/// Mantém o "Gerar meu treino" travado do clique até o treino ficar pronto — mesmo trocando
/// de aba (provider não é autoDispose). Usa polling em vez de websocket: é um evento único
/// de 1–2 min, e o polling já passa pelo gateway sem infraestrutura extra.
class WorkoutGenerationController extends StateNotifier<WorkoutGenerationStatus> {
  WorkoutGenerationController(
    this._api, {
    required this.onWorkoutReady,
    this.pollInterval = const Duration(seconds: 3),
    // ~10 min: com o modelo local a geração já levou ~5 min (o backend guarda o status por 10).
    this.maxPollAttempts = 200,
  }) : super(WorkoutGenerationStatus.idle);

  final AppApi _api;
  final void Function() onWorkoutReady;
  final Duration pollInterval;
  final int maxPollAttempts;

  /// Troca de plano: o plano anterior segue ativo até o novo ser salvo, então "pronto" é o id do
  /// plano atual mudar — não a existência de um treino nem o status do backend sozinho (o status
  /// expira no Redis em 10 min, e 'idle' depois disso não prova que o novo plano foi salvo).
  bool _replacingPlan = false;
  String? _replacedPlanId;

  /// true enquanto o status atual se refere a uma troca de plano (e não à 1ª geração).
  bool get isReplacingPlan => _replacingPlan;

  bool get isBusy =>
      state == WorkoutGenerationStatus.requesting || state == WorkoutGenerationStatus.generating;

  Future<GenerateOutcome> generate({String language = 'pt-BR', bool replacingPlan = false}) async {
    if (isBusy) return GenerateOutcome.alreadyRunning;

    _replacingPlan = replacingPlan;
    _replacedPlanId = null;
    state = WorkoutGenerationStatus.requesting;
    final GenerationStart started;
    try {
      // Sem saber qual plano está sendo substituído não dá para reconhecer o novo: não gera.
      if (replacingPlan) {
        _replacedPlanId = (await _api.getCurrentWorkout())?.id;
        if (!mounted) return GenerateOutcome.failed;
        if (_replacedPlanId == null) {
          state = WorkoutGenerationStatus.idle;
          return GenerateOutcome.failed;
        }
      }
      started = await _api.generateWorkout(language: language);
    } catch (_) {
      if (mounted) state = WorkoutGenerationStatus.idle;
      return GenerateOutcome.failed;
    }
    if (!mounted) return GenerateOutcome.failed;

    if (started != GenerationStart.started) {
      state = WorkoutGenerationStatus.idle;
      return switch (started) {
        GenerationStart.limitReached => GenerateOutcome.limitReached,
        GenerationStart.cycleInProgress => GenerateOutcome.cycleInProgress,
        GenerationStart.subscriptionRequired => GenerateOutcome.subscriptionRequired,
        _ => GenerateOutcome.failed,
      };
    }

    state = WorkoutGenerationStatus.generating;
    unawaited(_pollUntilReady());
    return GenerateOutcome.started;
  }

  /// "Verificar novamente" depois do timeout — só consulta, não dispara outra geração.
  Future<void> checkAgain() async {
    if (isBusy) return;
    state = WorkoutGenerationStatus.generating;
    await _pollUntilReady();
  }

  Future<void> _pollUntilReady() async {
    for (var attempt = 0; attempt < maxPollAttempts; attempt++) {
      await Future.delayed(pollInterval);
      if (!mounted) return;
      try {
        if (_replacingPlan) {
          if (await _replacementFinished()) return;
          continue;
        }
        if (await _hasWorkout()) return;
        final status = await _api.getGenerationStatus();
        if (!mounted) return;
        // 'idle' sem treino: o status foi limpo — confirma o treino de novo antes de desistir
        // (ele pode ter sido salvo entre as duas consultas).
        if (status == 'failed' || (status == 'idle' && !await _hasWorkout())) {
          if (mounted && state == WorkoutGenerationStatus.generating) state = WorkoutGenerationStatus.failed;
          return;
        }
        if (!mounted || state != WorkoutGenerationStatus.generating) return;
      } catch (_) {
        // Erro transitório de rede não interrompe a espera.
      }
    }
    if (mounted) state = WorkoutGenerationStatus.timedOut;
  }

  /// Troca de plano: pronto quando o id do plano atual muda. 'failed' — ou 'idle' sem plano novo
  /// (status limpo/expirado sem salvar) — termina como falha, mantendo o plano anterior.
  Future<bool> _replacementFinished() async {
    if (await _newPlanSaved()) return true;
    final status = await _api.getGenerationStatus();
    if (!mounted || state != WorkoutGenerationStatus.generating) return true;
    // 'idle': confirma o plano de novo — ele pode ter sido salvo entre as duas consultas.
    if (status == 'failed' || (status == 'idle' && !await _newPlanSaved())) {
      if (mounted && state == WorkoutGenerationStatus.generating) state = WorkoutGenerationStatus.failed;
      return true;
    }
    return !mounted || state != WorkoutGenerationStatus.generating;
  }

  /// true (e libera o botão) se o plano atual já não é o que estava sendo substituído.
  Future<bool> _newPlanSaved() async {
    final current = await _api.getCurrentWorkout();
    if (!mounted || state != WorkoutGenerationStatus.generating) return true;
    if (current == null || current.id == null || current.id == _replacedPlanId) return false;
    state = WorkoutGenerationStatus.idle;
    onWorkoutReady();
    return true;
  }

  /// true (e libera o botão) se o treino já apareceu.
  Future<bool> _hasWorkout() async {
    if (await _api.getCurrentWorkout() == null) return false;
    if (mounted) {
      state = WorkoutGenerationStatus.idle;
      onWorkoutReady();
    }
    return true;
  }
}

final workoutGenerationProvider =
    StateNotifierProvider<WorkoutGenerationController, WorkoutGenerationStatus>((ref) {
  return WorkoutGenerationController(
    ref.watch(appApiProvider),
    onWorkoutReady: () {
      ref.invalidate(currentWorkoutProvider);
      ref.invalidate(todayWorkoutProvider);
      ref.invalidate(progressProvider);
      ref.invalidate(planProgressProvider);
    },
  );
});
