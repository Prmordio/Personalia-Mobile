import '../../reports/data/reports_api.dart';

/// Situação de um dia do card "Sua semana".
enum WeekDayStatus {
  /// Treino feito.
  trained,

  /// Dia passado sem treino e sem descanso marcado.
  missed,

  /// Dia de descanso (hoje, quando o treino de hoje é descanso).
  rest,

  /// Hoje sem treino ainda, dia futuro, ou dia de outro mês (sem dado de frequência).
  upcoming,
}

class WeekStripDay {
  const WeekStripDay({
    required this.date,
    required this.trained,
    required this.isToday,
    this.status = WeekDayStatus.upcoming,
  });
  final DateTime date;
  final bool trained;
  final bool isToday;
  final WeekDayStatus status;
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
///
/// [restToday] vem do treino de hoje (`isRest`): o app não conhece os dias de descanso
/// dos outros dias da semana, então só hoje pode virar "descanso".
WeekStrip buildWeekStrip(
  FrequencyReport frequency, {
  required DateTime now,
  bool restToday = false,
}) {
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
        final trained = inMonth && frequency.trainedDays.contains(date.day);
        final isToday = date == today;
        final WeekDayStatus status;
        if (trained) {
          status = WeekDayStatus.trained;
        } else if (!inMonth) {
          // Sem dado de frequência fora do mês corrente: não afirma nada.
          status = WeekDayStatus.upcoming;
        } else if (isToday) {
          status = restToday ? WeekDayStatus.rest : WeekDayStatus.upcoming;
        } else if (date.isBefore(today)) {
          status = WeekDayStatus.missed;
        } else {
          status = WeekDayStatus.upcoming;
        }
        return WeekStripDay(
          date: date,
          trained: trained,
          isToday: isToday,
          status: status,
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
