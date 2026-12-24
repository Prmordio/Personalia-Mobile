import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/telemetry/app_telemetry.dart';
import '../data/execution_analysis_api.dart';
import '../data/execution_recorder.dart';
import '../data/keyframe_extractor.dart';
import '../data/remote_rule_set_repository.dart';
import '../domain/exercise_rule_set.dart';
import '../domain/execution_report.dart';
import '../domain/execution_rule_catalog.dart';
import '../domain/keyframe_selector.dart';
import '../domain/pose_frame.dart';
import '../domain/rule_engine.dart';

enum ExecutionPhase { idle, analyzing, noReps, result }

class ExecutionAnalysisState {
  const ExecutionAnalysisState({
    this.phase = ExecutionPhase.idle,
    this.exerciseName = '',
    this.videoPath,
    this.frames = const [],
    this.report,
    this.feedback,
    this.feedbackLoading = false,
    this.feedbackFailed = false,
  });

  final ExecutionPhase phase;
  final String exerciseName;
  final String? videoPath;
  final List<PoseFrame> frames;
  final ExecutionReport? report;
  final ExecutionFeedback? feedback;

  /// Resultado medido aparece na hora; o texto da IA chega depois (ou não — fallback local).
  final bool feedbackLoading;
  final bool feedbackFailed;

  ExecutionAnalysisState copyWith({
    ExecutionPhase? phase,
    ExecutionReport? report,
    ExecutionFeedback? feedback,
    bool? feedbackLoading,
    bool? feedbackFailed,
  }) =>
      ExecutionAnalysisState(
        phase: phase ?? this.phase,
        exerciseName: exerciseName,
        videoPath: videoPath,
        frames: frames,
        report: report ?? this.report,
        feedback: feedback ?? this.feedback,
        feedbackLoading: feedbackLoading ?? this.feedbackLoading,
        feedbackFailed: feedbackFailed ?? this.feedbackFailed,
      );
}

/// Orquestra a análise depois da gravação: regras on-device (instantâneo) → keyframes →
/// feedback da IA. Não conhece câmera nem ML Kit.
class ExecutionAnalysisController extends StateNotifier<ExecutionAnalysisState> {
  ExecutionAnalysisController({
    required this._ruleSets,
    required this._keyframes,
    required this._api,
  })  : super(const ExecutionAnalysisState());

  final RuleSetRepository _ruleSets;
  final KeyframeExtractor _keyframes;
  final ExecutionAnalysisApi _api;

  Future<void> analyze({
    required String exerciseKey,
    required String exerciseName,
    required RecordedSet recorded,
    required String language,
  }) async {
    state = ExecutionAnalysisState(
      phase: ExecutionPhase.analyzing,
      exerciseName: exerciseName,
      videoPath: recorded.videoPath,
      frames: recorded.frames,
    );

    final ruleSet = await _ruleSets.load(exerciseKey);
    final report = RuleEngine(ruleSet).evaluate(recorded.frames);
    _trackCompleted(report);
    if (!report.hasReps) {
      state = state.copyWith(phase: ExecutionPhase.noReps, report: report);
      return;
    }
    state = state.copyWith(phase: ExecutionPhase.result, report: report, feedbackLoading: true);

    try {
      final frames = await _keyframes.extract(recorded.videoPath, selectKeyframes(report));
      final feedback = await _api.submit(
        exerciseName: exerciseName,
        report: report,
        keyframes: frames,
        language: language,
      );
      if (!mounted) return;
      _trackFeedback(ok: feedback.feedback != null);
      state = state.copyWith(feedback: feedback, feedbackLoading: false, feedbackFailed: feedback.feedback == null);
    } catch (e) {
      debugPrint('execution feedback failed: $e');
      if (!mounted) return;
      _trackFeedback(ok: false);
      state = state.copyWith(feedbackLoading: false, feedbackFailed: true);
    }
  }

  void _trackCompleted(ExecutionReport report) {
    AppTelemetry.instance.event('execution_analysis_completed', {
      'outcome': report.hasReps ? 'result' : 'no_reps',
      'reps': report.reps.length,
      'issues': report.issues.length,
      'duration_s': report.durationMs ~/ 1000,
      if (report.hasReps) 'score': report.score,
    });
  }

  void _trackFeedback({required bool ok}) =>
      AppTelemetry.instance.event('execution_analysis_feedback', {'outcome': ok ? 'ok' : 'failed'});
}

final ruleSetRepositoryProvider =
    Provider<RuleSetRepository>((ref) => RemoteRuleSetRepository(ref.watch(apiClientProvider).dio));

/// Catálogo de regras publicadas — decide quais exercícios mostram o botão "Analisar".
final executionRuleCatalogProvider =
    FutureProvider<ExecutionRuleCatalog>((ref) => ref.watch(ruleSetRepositoryProvider).catalog());
final keyframeExtractorProvider = Provider<KeyframeExtractor>((ref) => const KeyframeExtractor());

final executionAnalysisProvider =
    StateNotifierProvider.autoDispose<ExecutionAnalysisController, ExecutionAnalysisState>(
  (ref) => ExecutionAnalysisController(
    ruleSets: ref.watch(ruleSetRepositoryProvider),
    keyframes: ref.watch(keyframeExtractorProvider),
    api: ref.watch(executionAnalysisApiProvider),
  ),
);
