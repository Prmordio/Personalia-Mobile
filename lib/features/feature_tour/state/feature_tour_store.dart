import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tour da Início (abas e FAB do assistente).
const shellTourId = 'shell';

/// Tour da lista do treino do dia (executar e trocar exercício).
const workoutListTourId = 'workout_list';

/// Tour da tela de execução (séries, timer e peso).
const workoutExecutionTourId = 'workout_execution';

/// Guarda, por tour, se ele já foi visto neste aparelho. O flag controla só a exibição
/// automática; os gatilhos manuais (ajuda e Menu) sempre abrem o tour.
class FeatureTourStore {
  FeatureTourStore(this._prefs);

  final SharedPreferences _prefs;

  /// O tour da Início mantém a chave original, para quem já o viu não o recebe de novo.
  static String keyFor(String tourId) => tourId == shellTourId
      ? 'feature_tour_seen_v1'
      : 'feature_tour_seen_v1_$tourId';

  bool seen([String tourId = shellTourId]) =>
      _prefs.getBool(keyFor(tourId)) ?? false;

  Future<void> markSeen([String tourId = shellTourId]) =>
      _prefs.setBool(keyFor(tourId), true);
}

final featureTourStoreProvider = FutureProvider<FeatureTourStore>(
  (ref) async => FeatureTourStore(await SharedPreferences.getInstance()),
);

/// Incrementado pelo Menu para exibir o tour da Início de novo, mesmo que já tenha sido visto.
final featureTourReplayProvider = StateProvider<int>((ref) => 0);
