import 'package:flutter_test/flutter_test.dart';
import 'package:personalia_app/features/workout/data/workout_summary.dart';

// ADR 0003, D7: o parser de peso digitado em pt-BR tinha que trocar a vírgula decimal
// por ponto antes de descartar o resto — removê-la direto transforma "50,5" em "505".
void main() {
  ExerciseSummary summary(String weight, {int sets = 1, String? reps}) =>
      ExerciseSummary(
        nome: 'Supino reto',
        weight: weight,
        completedSets: sets,
        totalSets: sets,
        finished: true,
        reps: reps,
      );

  group('ExerciseSummary.weightValue', () {
    test('troca a vírgula decimal por ponto em vez de removê-la', () {
      expect(summary('50,5 kg').weightValue, 50.5);
    });

    test('aceita peso sem separador decimal e com "kg" colado', () {
      expect(summary('10kg').weightValue, 10);
    });

    test('aceita peso já com ponto decimal (locale en)', () {
      expect(summary('7.5').weightValue, 7.5);
    });

    test('aceita espaço entre o número e a unidade', () {
      expect(summary('82,5 kg').weightValue, 82.5);
    });

    test('texto sem nenhum dígito cai em 0, sem lançar', () {
      expect(summary('—').weightValue, 0);
      expect(summary('').weightValue, 0);
    });
  });

  group('ExerciseSummary.volume', () {
    test('usa o peso corrigido (vírgula) no cálculo de volume', () {
      final s = summary('50,5 kg', sets: 4, reps: '10');
      expect(s.volume, 50.5 * 4 * 10);
    });

    test('volume com peso em ponto (en) e reps padrão quando ausente', () {
      final s = summary('7.5', sets: 3);
      expect(s.volume, 7.5 * 3 * 1);
    });
  });
}
