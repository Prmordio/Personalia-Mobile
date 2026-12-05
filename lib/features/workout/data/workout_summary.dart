import '../state/rest_timer_controller.dart';

/// Peso digitado em texto livre (ex. `"50,5 kg"`, `"10kg"`, `"7.5"`) para kg. Mesma
/// normalização do backend (`parseLogWeightKg`, ADR 0003 D7): troca a vírgula decimal por
/// ponto ANTES de remover o resto, nunca a remove direto — `"50,5"` tem que virar `50.5`,
/// não `505`. Texto sem nenhum dígito reconhecível cai em `0`, sem lançar.
double parseWorkoutWeightKg(String weight) =>
    double.tryParse(
      weight.replaceAll(',', '.').replaceAll(RegExp(r'[^0-9.]'), ''),
    ) ??
    0;

class ExerciseSummary {
  const ExerciseSummary({
    required this.nome,
    required this.weight,
    required this.completedSets,
    required this.totalSets,
    required this.finished,
    this.reps,
    this.observation,
  });
  final String nome;
  final String weight;
  final int completedSets;
  final int totalSets;
  final bool finished;
  final String? reps;
  final String? observation;

  double get weightValue => parseWorkoutWeightKg(weight);
  int get repsValue =>
      int.tryParse(RegExp(r'(\d+)').firstMatch(reps ?? '')?.group(1) ?? '0') ??
      0;
  double get volume =>
      weightValue * completedSets * (repsValue > 0 ? repsValue : 1);
}

class WorkoutSummary {
  const WorkoutSummary({
    required this.dayName,
    required this.startedAt,
    required this.finishedAt,
    required this.exercises,
    this.sessionId,
  });
  final String? sessionId;
  final String dayName;
  final DateTime startedAt;
  final DateTime finishedAt;
  final List<ExerciseSummary> exercises;

  Duration get duration => finishedAt.difference(startedAt);

  /// Faixa de duração para o Analytics (baixa cardinalidade, sem o tempo exato).
  String get durationBucket {
    final minutes = duration.inMinutes;
    if (minutes < 20) return 'lt_20';
    if (minutes < 40) return '20_40';
    if (minutes < 60) return '40_60';
    return 'gte_60';
  }

  String get durationFormatted {
    final d = duration;
    final h = d.inHours;
    final m = d.inMinutes % 60;
    if (h > 0) return '${h}h ${m.toString().padLeft(2, '0')}min';
    return '${m}min';
  }

  int get totalExercises => exercises.length;
  int get completedCount => exercises.where((e) => e.finished).length;

  double get totalVolume =>
      exercises.fold(0.0, (sum, e) => sum + (e.finished ? e.volume : 0));

  String get totalVolumeFormatted {
    final v = totalVolume;
    if (v <= 0) return '—';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)} t';
    return '${v.toStringAsFixed(0)} kg';
  }

  /// Constrói o summary a partir dos providers de cada exercício.
  static WorkoutSummary fromProviders({
    required String dayName,
    String? sessionId,
    required DateTime startedAt,
    required List<
      ({String nome, String? series, String? repeticoes, String? descanso})
    >
    exercises,
    required RestTimerState Function((String, int, int)) readState,
  }) {
    final now = DateTime.now();
    final summaries = exercises.map((ex) {
      final totalSecs = parseRestSeconds(ex.descanso);
      final totalSets = parseSetsCount(ex.series);
      final state = readState((ex.nome, totalSecs, totalSets));
      return ExerciseSummary(
        nome: ex.nome,
        weight: state.weight,
        completedSets: state.completedSets,
        totalSets: totalSets,
        finished: state.finished,
        reps: ex.repeticoes,
        observation: state.observation.isEmpty ? null : state.observation,
      );
    }).toList();
    return WorkoutSummary(
      sessionId: sessionId,
      dayName: dayName,
      startedAt: startedAt,
      finishedAt: now,
      exercises: summaries,
    );
  }
}
