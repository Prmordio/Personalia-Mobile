import '../data/app_api.dart';

/// Linha "Semana N de 12" do plano. A semana do ciclo conta a partir do primeiro treino,
/// não da segunda-feira: nunca use isto para marcar os dias do card "Sua semana".
sealed class PlanCycleWeek {
  const PlanCycleWeek();
}

class PlanCycleNotStarted extends PlanCycleWeek {
  const PlanCycleNotStarted();
}

class PlanCycleDone extends PlanCycleWeek {
  const PlanCycleDone();
}

class PlanCycleInWeek extends PlanCycleWeek {
  const PlanCycleInWeek({required this.week, required this.total});
  final int week;
  final int total;
}

/// Usa `cycle.currentWeek` do backend quando vem; sem ele (backend antigo), calcula
/// `floor((hoje − startedAt) / 7) + 1` em datas locais, limitado a 1..weeks.
PlanCycleWeek resolvePlanCycleWeek(
  PlanProgress progress, {
  required DateTime now,
}) {
  if (progress.cycleReached) return const PlanCycleDone();
  final total = progress.cycleWeeks;
  final reported = progress.currentWeek;
  if (reported != null && total > 0) {
    return PlanCycleInWeek(week: reported.clamp(1, total), total: total);
  }
  final startedAt = progress.cycleStartedAt;
  if (startedAt == null || total <= 0) return const PlanCycleNotStarted();
  final start = _localDate(startedAt);
  final today = _localDate(now);
  // Diferença em dias de calendário (UTC evita o dia de 23/25 h do horário de verão).
  final days = DateTime.utc(
    today.year,
    today.month,
    today.day,
  ).difference(DateTime.utc(start.year, start.month, start.day)).inDays;
  final week = (days ~/ 7 + 1).clamp(1, total);
  return PlanCycleInWeek(week: week, total: total);
}

DateTime _localDate(DateTime value) {
  final local = value.toLocal();
  return DateTime(local.year, local.month, local.day);
}
