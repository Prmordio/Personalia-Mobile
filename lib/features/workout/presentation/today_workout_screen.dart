import 'workout_session_actions.dart';
import '../state/workout_session_cache.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/remote_config/feature_flags.dart';
import '../../../core/telemetry/app_telemetry.dart';
import '../../feature_tour/presentation/screen_tour.dart';
import '../../feature_tour/state/feature_tour_store.dart';
import '../../home/data/app_api.dart';
import '../../home/state/today_workout_override.dart';
import '../data/workout_summary.dart';
import '../state/active_workout_session.dart';
import 'rest_timer_screen.dart';
import '../state/rest_timer_controller.dart';
import 'swap_exercise_screen.dart';
import 'widgets/exercise_list.dart';
import 'widgets/pr_celebration_banner.dart';
import 'widgets/today_exercise_card.dart';
import '../state/workout_live_activity.dart';
import 'workout_finish_screen.dart';

/// Um PR detectado ao finalizar um exercício, aguardando sua vez na faixa (ADR 0003, J2.6
/// do design): nunca duas faixas empilhadas, a próxima só entra quando a anterior sai.
typedef _PendingCelebration = ({
  String exerciseName,
  double weightKg,
  double previousMaxKg,
});

class TodayWorkoutScreen extends ConsumerStatefulWidget {
  const TodayWorkoutScreen({super.key, this.forceTour = false});

  /// Abre o tutorial da lista mesmo que já tenha sido visto (item "Tutorial do treino").
  final bool forceTour;

  @override
  ConsumerState<TodayWorkoutScreen> createState() => _TodayWorkoutScreenState();
}

class _TodayWorkoutScreenState extends ConsumerState<TodayWorkoutScreen> {
  bool _showFinished = false;
  bool _finishTriggered = false;
  bool _cacheReady = false;
  bool _cacheOpening = false;
  bool _cacheFailed = false;
  final _tour = ScreenTour(workoutListTourId);
  final _firstCardKey = GlobalKey();
  final _swapKey = GlobalKey();
  bool _forcedTourHandled = false;

  /// Balões do tour da lista: executar (primeiro cartão) e trocar (botão do cartão).
  List<ScreenTourStep> _listSteps(AppLocalizations l) => [
    ScreenTourStep(
      target: _firstCardKey,
      name: 'execute',
      title: l.workoutTourExecuteTitle,
      body: l.workoutTourExecuteBody,
    ),
    ScreenTourStep(
      target: _swapKey,
      name: 'swap',
      title: l.workoutTourSwapTitle,
      body: l.workoutTourSwapBody,
    ),
  ];
  List<WorkoutExercise>? _cachedExercises;
  final List<_PendingCelebration> _celebrationQueue = [];

  /// Da abertura da tela até o treino utilizável (plano + cache local prontos).
  final _readyTrace = AppTelemetry.instance.startTrace('workout_today_ready');

  @override
  void initState() {
    super.initState();
    ref.listenManual<AsyncValue<TodayWorkout>>(effectiveTodayWorkoutProvider, (
      _,
      next,
    ) {
      if (next.hasError) {
        _readyTrace.stop(attributes: {'outcome': 'error'});
      } else if (next.asData?.value.isRest == true) {
        _readyTrace.stop(attributes: {'outcome': 'rest_day'});
      }
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    _readyTrace.stop(attributes: {'outcome': 'abandoned'});
    super.dispose();
  }

  Map<String, dynamic> _exerciseData(WorkoutExercise e) => {
    'nome': e.nome,
    'series': e.series,
    'repeticoes': e.repeticoes,
    'descanso': e.descanso,
    'modeloDeTreino': e.modeloDeTreino,
    // Sem isto, reabrir a tela com o plano restaurado do cache (`_cachedExercises`) perderia
    // a sugestão de carga — ela só vem no payload fresco de `GET /workout/today` (ADR 0003).
    'loadSuggestion': e.loadSuggestion?.toJson(),
  };
  Future<void> _restoreCachedPlan(TodayWorkout today) async {
    try {
      final cache = ref.read(workoutSessionCacheProvider);
      await cache.open(
        today.dayName,
        today.exercises.map(_exerciseData).toList(),
      );
      if (!mounted) return;
      final native = ref.read(workoutLiveProvider);
      if (native != null && native.data['day'] == today.dayName) {
        cache.mergeNative(native.data);
      } else if (native != null) {
        await ref.read(workoutLiveProvider.notifier).end();
      }
      if (!mounted) return;
      _cachedExercises =
          ((cache.active?['originalPlan'] ?? cache.active?['plan']) as List)
              .map(
                (e) => WorkoutExercise.fromJson(
                  Map<String, dynamic>.from(e as Map),
                ),
              )
              .toList();
      _sessionSwaps.clear();
      final swaps = cache.active?['swaps'] as Map? ?? {};
      for (final entry in swaps.entries) {
        _sessionSwaps[entry.key as String] = WorkoutExercise.fromJson(
          Map<String, dynamic>.from(entry.value as Map),
        );
      }
      ref.invalidate(restTimerProvider);
      if (cache.startedAt != null) {
        ref
            .read(activeWorkoutSessionProvider.notifier)
            .state = ActiveWorkoutSession(
          dayName: today.dayName,
          startedAt: cache.startedAt!,
        );
      } else {
        ref.read(activeWorkoutSessionProvider.notifier).state = null;
      }
      setState(() {
        _cacheReady = true;
        _cacheFailed = false;
      });
      _readyTrace.stop(attributes: {'outcome': 'ready'});
    } catch (_) {
      _readyTrace.stop(attributes: {'outcome': 'cache_failed'});
      if (mounted) {
        setState(() {
          _cacheFailed = true;
        });
      }
    } finally {
      _cacheOpening = false;
    }
  }

  final Map<String, WorkoutExercise> _sessionSwaps = {};

  void _openFinishScreen(List<WorkoutExercise> exercises, String dayName) {
    if (!_cacheReady ||
        ref.read(workoutSessionCacheProvider).activeId == null) {
      return;
    }
    final session = ref.read(activeWorkoutSessionProvider);
    final summary = WorkoutSummary.fromProviders(
      dayName: dayName,
      sessionId: ref.read(workoutSessionCacheProvider).activeId,
      startedAt:
          session?.startedAt ??
          ref.read(workoutSessionCacheProvider).startedAt ??
          DateTime.now(),
      exercises: exercises
          .map(_effectiveFor)
          .map(
            (e) => (
              nome: e.nome,
              series: e.series,
              repeticoes: e.repeticoes,
              descanso: e.descanso,
            ),
          )
          .toList(),
      readState: (key) => ref.read(restTimerProvider(key)),
    );
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => WorkoutFinishScreen(summary: summary)),
    );
  }

  Future<void> _confirmFinish(
    List<WorkoutExercise> exercises,
    String dayName,
    bool allDone,
  ) async {
    if (allDone) {
      _openFinishScreen(exercises, dayName);
      return;
    }
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l.finishWorkoutTitle),
        content: Text(l.finishWorkoutConfirmMsg),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.cancelar),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.sim),
          ),
        ],
      ),
    );
    if (ok == true && mounted) _openFinishScreen(exercises, dayName);
  }

  Future<void> _handleSwapExercise(WorkoutExercise exercise) async {
    final alt = await context.push<ExerciseAlternative>(
      '/workout/swap-exercise',
      extra: SwapExerciseArgs(exercise: exercise, source: SwapSource.todayList),
    );
    if (alt != null && mounted) {
      setState(() {
        _sessionSwaps[exercise.nome.trim().toLowerCase()] = WorkoutExercise(
          nome: alt.nome,
          series: alt.series ?? exercise.series,
          repeticoes: alt.repeticoes ?? exercise.repeticoes,
          modeloDeTreino: exercise.modeloDeTreino,
          descanso: exercise.descanso,
        );
      });
      await ref
          .read(workoutSessionCacheProvider)
          .swap(exercise.nome, _exerciseData(_effectiveFor(exercise)));
    }
  }

  Future<void> _handleStartExercise(
    WorkoutExercise original,
    WorkoutExercise effective,
    String? lastWeight,
    String? lastObservation,
    String? dayName,
    List<WorkoutExercise> allExercises,
  ) async {
    final editingFinished = ref
        .read(
          restTimerProvider(restTimerKeyFor(effective)),
        )
        .finished;
    // Verifica se outro exercício está em andamento (iniciado mas não finalizado).
    for (final ex in allExercises) {
      if (editingFinished) break;
      final eff = _effectiveFor(ex);
      if (eff.nome.trim().toLowerCase() ==
          effective.nome.trim().toLowerCase()) {
        continue;
      }
      final ts = ref.read(restTimerProvider(restTimerKeyFor(eff)));
      if (!isCardioExercise(eff) &&
          ts.completedSets > 0 &&
          ts.weight.trim().isEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.restWeightHint)));
        return;
      }
      final live = ref.read(workoutLiveProvider);
      final executing = live?.name == eff.nome && live?.phase != 'ready';
      if ((ts.completedSets > 0 || executing) && !ts.finished) {
        final l = context.l10n;
        final confirm = await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: Text(l.exerciseInProgressTitle),
            content: Text(l.exerciseInProgressMsg(eff.nome, effective.nome)),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(l.cancelar),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFFF6B35),
                ),
                onPressed: () => Navigator.pop(context, true),
                child: Text(l.sim),
              ),
            ],
          ),
        );
        if (confirm != true || !mounted) return;
        break;
      }
    }

    await context.push(
      '/workout/rest-timer',
      extra: RestTimerArgs(
        exercise: effective,
        lastWeight: lastWeight,
        lastObservation: lastObservation,
        dayName: dayName,
        upcomingExercises: allExercises
            .skipWhile((e) => e.nome != original.nome)
            .skip(1)
            .map(_effectiveFor)
            .takeWhile((e) => !isCardioExercise(e))
            .where(
              (e) =>
                  ref
                      .read(
                        restTimerProvider(restTimerKeyFor(e)),
                      )
                      .completedSets <
                  parseSetsCount(e.series),
            )
            .toList(),
      ),
    );
    if (!mounted) return;

    final timerState = ref.read(restTimerProvider(restTimerKeyFor(effective)));
    // A celebração nunca é suprimida por idade/saúde (ADR 0003, D4) — só o kill-switch
    // (item 7) desliga tudo de uma vez, incluindo o que já tenha chegado no estado.
    if (timerState.isPersonalRecord &&
        ref.read(featureFlagsProvider).loadProgressionEnabled) {
      ref
          .read(restTimerProvider(restTimerKeyFor(effective)).notifier)
          .acknowledgePersonalRecord();
      final becomesVisible = _celebrationQueue.isEmpty;
      setState(() {
        _celebrationQueue.add((
          exerciseName: effective.nome,
          weightKg: parseWorkoutWeightKg(timerState.weight),
          previousMaxKg: timerState.previousMaxKg ?? 0,
        ));
      });
      // Fila nunca empilhada (ADR 0003, J2.6): só conta "exibida" quem está no topo agora;
      // uma 2ª+ entrada só dispara o evento quando virar a visível, em _dismissCelebration.
      if (becomesVisible) _trackCelebrationViewed();
    }
    final wasSwapped = _sessionSwaps.containsKey(
      original.nome.trim().toLowerCase(),
    );

    if (timerState.finished && wasSwapped) {
      await _askPermanentSwap(original, effective);
    }
  }

  // Sem exerciseId/nome de propósito: convenção do app (ver .github/TELEMETRY.md) é nunca
  // mandar exercício/id para o Analytics, só valores fechados.
  void _trackCelebrationViewed() {
    AppTelemetry.instance.event('personal_record_celebration_viewed');
  }

  void _dismissCelebration() {
    if (_celebrationQueue.isEmpty) return;
    setState(() => _celebrationQueue.removeAt(0));
    if (_celebrationQueue.isNotEmpty) {
      _trackCelebrationViewed();
    }
  }

  Future<void> _askPermanentSwap(
    WorkoutExercise original,
    WorkoutExercise effective,
  ) async {
    if (!mounted) return;
    final l = context.l10n;
    final isPermanent = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l.makePermanentTitle),
        content: Text(l.makePermanentMsg(original.nome, effective.nome)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.btnThisTimeOnly),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.btnYesChangePlan),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (isPermanent != true) return;

    try {
      await ref
          .read(appApiProvider)
          .swapExercisePermanently(
            originalExerciseName: original.nome,
            newName: effective.nome,
            newSeries: effective.series,
            newReps: effective.repeticoes,
          );
      ref.invalidate(todayWorkoutProvider);
      ref.invalidate(currentWorkoutProvider);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.errChangePlan)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tourStore = ref.watch(featureTourStoreProvider).asData?.value;
    if (widget.forceTour && !_forcedTourHandled) {
      _forcedTourHandled = true;
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _tour.start(
          context,
          steps: _listSteps(context.l10n),
          source: 'menu',
          store: tourStore,
        );
      });
    }
    final todayAsync = ref.watch(effectiveTodayWorkoutProvider);
    final historyAsync = ref.watch(workoutHistoryProvider);
    final lastWeights = <String, String>{};
    final lastObservations = <String, String>{};
    final history = historyAsync.asData?.value ?? [];
    for (final workout in history.reversed) {
      for (final ex in workout.exercises) {
        if (ex.weight != null) {
          lastWeights[ex.name.trim().toLowerCase()] = ex.weight!;
        }
        if (ex.observation != null && ex.observation!.isNotEmpty) {
          lastObservations[ex.name.trim().toLowerCase()] = ex.observation!;
        }
      }
    }

    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.todayWorkoutTitle),
        actions: [
          IconButton(
            tooltip: l.tourHelpTooltip,
            icon: const Icon(Icons.help_outline),
            onPressed: () => _tour.start(
              context,
              steps: _listSteps(l),
              source: 'help',
              store: tourStore,
            ),
          ),
          if (_cacheReady)
            IconButton(
              tooltip: l.cancelWorkoutLabel,
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                if (await cancelWorkoutSession(context, ref) &&
                    context.mounted) {
                  context.pop();
                }
              },
            ),
        ],
      ),
      body: Column(
        children: [
          if (_celebrationQueue.isNotEmpty)
            PrCelebrationBanner(
              key: ValueKey(
                'pr-celebration-${_celebrationQueue.first.exerciseName}-${_celebrationQueue.length}',
              ),
              exerciseName: _celebrationQueue.first.exerciseName,
              weightKg: _celebrationQueue.first.weightKg,
              previousMaxKg: _celebrationQueue.first.previousMaxKg,
              onDismissed: _dismissCelebration,
            ),
          Expanded(
            child: todayAsync.when(
              data: (today) {
          if (today.isRest) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(l.workoutRestDay, textAlign: TextAlign.center),
              ),
            );
          }

          if (!_cacheReady) {
            if (!_cacheOpening && !_cacheFailed) {
              _cacheOpening = true;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) _restoreCachedPlan(today);
              });
            }
            return Center(
              child: _cacheFailed
                  ? TextButton(
                      onPressed: () => setState(() => _cacheFailed = false),
                      child: Text(l.genericError),
                    )
                  : const CircularProgressIndicator(),
            );
          }
          final exercises = _cachedExercises ?? today.exercises;

          final timerStates = {
            for (final ex in exercises)
              ex.nome: ref.watch(
                restTimerProvider(restTimerKeyFor(_effectiveFor(ex))),
              ),
          };

          // Recover full counters left by older lock-screen sessions, including
          // exercises no longer present in the native queue. An active final
          // rest must finish before its exercise is moved out of the list.
          final live = ref.watch(workoutLiveProvider);
          for (final ex in exercises) {
            final effective = _effectiveFor(ex);
            final timer = timerStates[ex.nome]!;
            final resting =
                live?.name == effective.nome && live?.phase == 'rest';
            if (!isCardioExercise(effective) &&
                !timer.finished &&
                timer.weight.trim().isNotEmpty &&
                timer.completedSets >= parseSetsCount(effective.series) &&
                !resting) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!mounted) return;
                final key = (
                  effective.nome,
                  parseRestSeconds(effective.descanso),
                  parseSetsCount(effective.series),
                );
                final current = ref.read(restTimerProvider(key));
                final active = ref.read(workoutLiveProvider);
                if (!current.finished &&
                    current.weight.trim().isNotEmpty &&
                    current.completedSets >= key.$3 &&
                    !(active?.name == effective.nome &&
                        active?.phase == 'rest')) {
                  ref.read(restTimerProvider(key).notifier).finish();
                }
              });
            }
          }

          final pending = exercises
              .where((e) => !timerStates[e.nome]!.finished)
              .toList();
          final finished = exercises
              .where((e) => timerStates[e.nome]!.finished)
              .toList();
          final allDone = exercises.isNotEmpty && pending.isEmpty;
          _tour.maybeAuto(
            context,
            steps: () => _listSteps(context.l10n),
            store: tourStore,
          );
          if (!allDone) _finishTriggered = false;

          if (allDone &&
              !_finishTriggered &&
              (ModalRoute.of(context)?.isCurrent ?? false)) {
            _finishTriggered = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _openFinishScreen(exercises, today.dayName);
            });
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            children: [
              Text(
                today.dayName,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (today.focusLabel.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  today.focusLabel,
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
              const SizedBox(height: 16),
              if (exercises.isEmpty) Text(l.todayNoExercises),
              for (final ex in pending)
                TodayExerciseCard(
                  tourCardKey: identical(ex, pending.first)
                      ? _firstCardKey
                      : null,
                  tourSwapKey: identical(ex, pending.first) ? _swapKey : null,
                  exercise: ex,
                  effectiveExercise: _effectiveFor(ex),
                  isSwapped: _sessionSwaps.containsKey(
                    ex.nome.trim().toLowerCase(),
                  ),
                  lastWeight:
                      lastWeights[_effectiveFor(ex).nome.trim().toLowerCase()],
                  lastObservation:
                      lastObservations[_effectiveFor(
                        ex,
                      ).nome.trim().toLowerCase()],
                  dayName: today.dayName,
                  onSwap: () => _handleSwapExercise(ex),
                  onStart: (eff, lastW, lastObs, day) => _handleStartExercise(
                    ex,
                    eff,
                    lastW,
                    lastObs,
                    day,
                    exercises,
                  ),
                ),
              if (finished.isNotEmpty) ...[
                const SizedBox(height: 8),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => setState(() => _showFinished = !_showFinished),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 4,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _showFinished ? Icons.expand_less : Icons.expand_more,
                          color: Colors.green,
                          size: 20,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _showFinished
                              ? l.hideCompleted(finished.length)
                              : l.showCompleted(finished.length),
                          style: const TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.w500,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_showFinished)
                  for (final ex in finished)
                    TodayExerciseCard(
                      exercise: ex,
                      effectiveExercise: _effectiveFor(ex),
                      isSwapped: _sessionSwaps.containsKey(
                        ex.nome.trim().toLowerCase(),
                      ),
                      lastWeight:
                          lastWeights[_effectiveFor(
                            ex,
                          ).nome.trim().toLowerCase()],
                      lastObservation:
                          lastObservations[_effectiveFor(
                            ex,
                          ).nome.trim().toLowerCase()],
                      dayName: today.dayName,
                      onSwap: () => _handleSwapExercise(ex),
                      onStart: (eff, lastW, lastObs, day) =>
                          _handleStartExercise(
                            ex,
                            eff,
                            lastW,
                            lastObs,
                            day,
                            exercises,
                          ),
                    ),
              ],
            ],
          );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, s) => Center(child: Text(l.errLoadTodayWorkout)),
            ),
          ),
        ],
      ),
      floatingActionButton:
          _cacheReady &&
              ref.read(workoutSessionCacheProvider).activeId != null &&
              todayAsync.asData?.value != null &&
              !todayAsync.value!.isRest &&
              todayAsync.value!.exercises.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: () {
                if (!_cacheReady ||
                    ref.read(workoutSessionCacheProvider).activeId == null) {
                  return;
                }
                final today = todayAsync.value!;
                final exercises = _cachedExercises ?? today.exercises;
                final timerStates = {
                  for (final ex in exercises)
                    ex.nome: ref.read(
                      restTimerProvider(restTimerKeyFor(_effectiveFor(ex))),
                    ),
                };
                final allDone =
                    exercises.isNotEmpty &&
                    exercises.every((e) => timerStates[e.nome]!.finished);
                _confirmFinish(exercises, today.dayName, allDone);
              },
              backgroundColor: Colors.green,
              icon: const Icon(Icons.emoji_events),
              label: Text(l.btnFinishWorkout),
            )
          : null,
    );
  }

  WorkoutExercise _effectiveFor(WorkoutExercise original) =>
      _sessionSwaps[original.nome.trim().toLowerCase()] ?? original;
}
