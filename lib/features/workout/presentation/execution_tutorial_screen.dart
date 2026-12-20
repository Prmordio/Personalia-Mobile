import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../feature_tour/presentation/screen_tour.dart';
import '../../feature_tour/state/feature_tour_store.dart';
import 'widgets/workout_action_button.dart';

/// Tela de exemplo da execução: um exercício fictício, sem sessão, sem timer real e sem
/// gravação. Serve para o tutorial da execução, que sempre encontra os três alvos (séries,
/// timer e peso), mesmo sem treino pendente. Nada que aparece aqui é salvo.
class ExecutionTutorialScreen extends ConsumerStatefulWidget {
  const ExecutionTutorialScreen({
    super.key,
    this.source = 'menu',
    this.returnWhenDone = false,
  });

  /// `auto` (primeira vez, aberta pela execução real), `help` (ícone) ou `menu`.
  final String source;

  /// Volta para a tela anterior ao fechar o tutorial (uso do automático).
  final bool returnWhenDone;

  @override
  ConsumerState<ExecutionTutorialScreen> createState() =>
      _ExecutionTutorialScreenState();
}

class _ExecutionTutorialScreenState
    extends ConsumerState<ExecutionTutorialScreen> {
  final _tour = ScreenTour(workoutExecutionTourId);
  final _setsKey = GlobalKey();
  final _timerKey = GlobalKey();
  final _weightKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start(widget.source));
  }

  List<ScreenTourStep> _steps(AppLocalizations l) => [
    ScreenTourStep(
      target: _setsKey,
      name: 'sets',
      title: l.executionTourSetsTitle,
      body: l.executionTourSetsBody,
    ),
    ScreenTourStep(
      target: _timerKey,
      name: 'timer',
      title: l.executionTourTimerTitle,
      body: l.executionTourTimerBody,
    ),
    ScreenTourStep(
      target: _weightKey,
      name: 'weight',
      title: l.executionTourWeightTitle,
      body: l.executionTourWeightBody,
    ),
  ];

  Future<void> _start(String source) async {
    final store = await ref.read(featureTourStoreProvider.future);
    if (!mounted) return;
    await _tour.start(
      context,
      steps: _steps(context.l10n),
      source: source,
      store: store,
      onClosed: () {
        if (widget.returnWhenDone && mounted) Navigator.of(context).pop();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.tutorialExecutionTitle),
        actions: [
          IconButton(
            tooltip: l.tourHelpTooltip,
            icon: const Icon(Icons.help_outline),
            onPressed: () => _start('help'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(l.tutorialExecutionNotice),
          ),
          const SizedBox(height: 16),
          Text(
            l.tutorialSampleExercise,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 24,
            runSpacing: 8,
            children: [
              WorkoutStat(l.restStatSeries, '3'),
              WorkoutStat(l.restStatReps, '10'),
              WorkoutStat(l.restStatRest, '60 s'),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              WorkoutActionButton(
                icon: Icons.search,
                label: l.restBtnVideos,
                color: const Color(0xFF2196F3),
                onPressed: () {},
              ),
            ],
          ),
          const SizedBox(height: 16),
          KeyedSubtree(
            key: _setsKey,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < 3; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: CircleAvatar(
                      radius: 16,
                      backgroundColor: i == 0
                          ? Colors.green.shade600
                          : scheme.surfaceContainerHighest,
                      child: i == 0
                          ? const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 18,
                            )
                          : Text('${i + 1}'),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: IconButton(
              key: _timerKey,
              iconSize: 56,
              tooltip: l.restPause,
              onPressed: () {},
              icon: const Icon(Icons.play_circle_fill),
            ),
          ),
          const SizedBox(height: 12),
          KeyedSubtree(
            key: _weightKey,
            child: TextField(
              decoration: InputDecoration(
                labelText: l.restWeightLabel,
                prefixIcon: const Icon(Icons.fitness_center),
                border: const OutlineInputBorder(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
