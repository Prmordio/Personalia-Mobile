import '../data/reports_api.dart';

/// Como mostrar a comparação de tonelagem do "Resumo da semana".
sealed class WeeklyComparison {
  const WeeklyComparison();
}

/// Sem linha de comparação (percentual ausente).
class WeeklyComparisonHidden extends WeeklyComparison {
  const WeeklyComparisonHidden();
}

/// Backend antigo e menos de 2 treinos na semana: a comparação ainda não diz nada.
class WeeklyComparisonNotYet extends WeeklyComparison {
  const WeeklyComparisonNotYet();
}

/// Variação de tonelagem; [samePeriod] = comparada com o mesmo trecho da semana anterior.
class WeeklyComparisonChange extends WeeklyComparison {
  const WeeklyComparisonChange({
    required this.percentage,
    required this.samePeriod,
  });
  final num percentage;
  final bool samePeriod;

  bool get isUp => percentage >= 0;
}

const _samePeriodBasis = 'same_period';

/// Regra do ADR 0001 (item 3): com `tonnageComparisonBasis == 'same_period'` o backend já
/// compara períodos equivalentes; sem o campo (backend antigo), comparar uma semana pela
/// metade com a anterior inteira só faz sentido a partir do 2º treino.
WeeklyComparison resolveWeeklyComparison(WeeklySummary summary) {
  final percentage = summary.tonnageEvolutionPercentage;
  if (summary.tonnageComparisonBasis == _samePeriodBasis) {
    return percentage == null
        ? const WeeklyComparisonHidden()
        : WeeklyComparisonChange(percentage: percentage, samePeriod: true);
  }
  if (summary.workoutsExecuted < 2) return const WeeklyComparisonNotYet();
  return percentage == null
      ? const WeeklyComparisonHidden()
      : WeeklyComparisonChange(percentage: percentage, samePeriod: false);
}
