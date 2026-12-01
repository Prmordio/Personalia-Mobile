import '../../reports/data/reports_api.dart';

class WeekStripDay {
  const WeekStripDay({
    required this.date,
    required this.trained,
    required this.isToday,
  });
  final DateTime date;
  final bool trained;
  final bool isToday;
}

class WeekStrip {
  const WeekStrip({required this.days, required this.done});

  /// Segunda → domingo da semana corrente.
  final List<WeekStripDay> days;
  final int done;
}

/// Semana corrente (seg→dom, igual ao "Resumo da semana") a partir do relatório de
/// frequência. `trainedDays` só traz o mês corrente: dias de outro mês na mesma semana não
/// são marcados, mas o contador usa `weekly` (contagem da semana) quando disponível.
WeekStrip buildWeekStrip(FrequencyReport frequency, {required DateTime now}) {
  final today = DateTime(now.year, now.month, now.day);
  // Aritmética de calendário (não `subtract(Duration)`): num dia de 23 h do horário de verão
  // subtrair 24 h cairia no dia anterior e deslocaria a faixa inteira.
  final monday = DateTime(
    today.year,
    today.month,
    today.day - (today.weekday - DateTime.monday),
  );
  final days = [
    for (var i = 0; i < 7; i++)
      () {
        final date = DateTime(monday.year, monday.month, monday.day + i);
        final inMonth = date.year == today.year && date.month == today.month;
        return WeekStripDay(
          date: date,
          trained: inMonth && frequency.trainedDays.contains(date.day),
          isToday: date == today,
        );
      }(),
  ];
  final marked = days.where((d) => d.trained).length;
  final weekCount = frequency.weekly
      .where((w) {
        final start = w.weekStart;
        return start.year == monday.year &&
            start.month == monday.month &&
            start.day == monday.day;
      })
      .map((w) => w.count)
      .firstOrNull;
  return WeekStrip(
    days: days,
    done: weekCount != null && weekCount > marked ? weekCount : marked,
  );
}
