import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';

/// Sugestão de carga por exercício (contrato `workout-execution` 1.0.0, ADR 0003). `null`
/// quando o backend não manda o campo (versão antiga/offline) — mesmo tratamento de
/// `no-history`: nenhuma UI, nunca "0 kg".
class LoadSuggestion {
  const LoadSuggestion.noHistory()
    : baselineWeightKg = null,
      suggestedWeightKg = null;
  const LoadSuggestion.computed({
    required double baseline,
    required double suggested,
  }) : baselineWeightKg = baseline,
       suggestedWeightKg = suggested;

  final double? baselineWeightKg;
  final double? suggestedWeightKg;

  /// `true` só para `{kind: 'computed'}` com os dois números presentes — qualquer outro
  /// `kind` (incluindo um valor novo e desconhecido) vira "sem sugestão", por contrato.
  bool get hasSuggestion => suggestedWeightKg != null;

  static LoadSuggestion? tryParse(Object? json) {
    if (json is! Map) return null;
    if (json['kind'] != 'computed') return const LoadSuggestion.noHistory();
    final baseline = (json['baselineWeightKg'] as num?)?.toDouble();
    final suggested = (json['suggestedWeightKg'] as num?)?.toDouble();
    if (baseline == null || suggested == null) {
      return const LoadSuggestion.noHistory();
    }
    return LoadSuggestion.computed(baseline: baseline, suggested: suggested);
  }

  Map<String, dynamic>? toJson() => hasSuggestion
      ? {
          'kind': 'computed',
          'baselineWeightKg': baselineWeightKg,
          'suggestedWeightKg': suggestedWeightKg,
        }
      : {'kind': 'no-history'};
}

class WorkoutExercise {
  WorkoutExercise({
    required this.nome,
    required this.series,
    required this.repeticoes,
    this.modeloDeTreino,
    this.descanso,
    this.loadSuggestion,
  });
  final String nome;
  final String? series;
  final String? repeticoes;
  final String? modeloDeTreino;
  final String? descanso;
  final LoadSuggestion? loadSuggestion;

  factory WorkoutExercise.fromJson(Map<String, dynamic> json) =>
      WorkoutExercise(
        nome: json['nome'] ?? json['name'] ?? '',
        series: json['series']?.toString(),
        repeticoes: json['repeticoes']?.toString(),
        modeloDeTreino: json['modeloDeTreino'],
        // GET /users/:id/training devolve `intervaloDescanso` ("90seg"); o treino de hoje, `descanso`.
        descanso: (json['descanso'] ?? json['intervaloDescanso'])?.toString(),
        loadSuggestion: LoadSuggestion.tryParse(json['loadSuggestion']),
      );
}

class WorkoutDay {
  WorkoutDay({required this.dayName, required this.exercises});
  final String dayName;
  final List<WorkoutExercise> exercises;

  factory WorkoutDay.fromJson(Map<String, dynamic> json) => WorkoutDay(
    dayName: json['dayName'] ?? '',
    exercises: (json['exercises'] as List? ?? [])
        .map((e) => WorkoutExercise.fromJson(e))
        .toList(),
  );
}

class CurrentWorkout {
  CurrentWorkout({this.id, required this.name, required this.days});

  /// Id do plano no backend — identifica quando um plano substituiu o anterior.
  final String? id;
  final String name;
  final List<WorkoutDay> days;
}

class LastWorkoutExercise {
  LastWorkoutExercise({required this.name, this.weight, this.observation});
  final String name;
  final String? weight;
  final String? observation;
}

class LastWorkout {
  LastWorkout({
    required this.date,
    this.startedAt,
    required this.dayName,
    required this.exercises,
    this.isToday = false,
  });
  final DateTime? date;
  final DateTime? startedAt;
  final String dayName;
  final List<LastWorkoutExercise> exercises;
  final bool isToday;

  Duration? get duration {
    if (date == null || startedAt == null) return null;
    return date!.difference(startedAt!);
  }
}

class WorkoutHistoryEntry {
  WorkoutHistoryEntry({
    required this.id,
    required this.dayName,
    this.date,
    this.startedAt,
    this.isToday = false,
    this.durationMinutes,
    required this.exercises,
  });
  final String id;
  final String dayName;
  final DateTime? date;
  final DateTime? startedAt;
  final bool isToday;
  final int? durationMinutes;
  final List<LastWorkoutExercise> exercises;

  factory WorkoutHistoryEntry.fromJson(Map<String, dynamic> data) =>
      WorkoutHistoryEntry(
        id: data['id'] ?? '',
        dayName: data['dayName'] ?? '',
        date: data['date'] != null ? DateTime.tryParse(data['date']) : null,
        startedAt: data['startedAt'] != null
            ? DateTime.tryParse(data['startedAt'])
            : null,
        isToday: data['isToday'] == true,
        durationMinutes: data['durationMinutes'] as int?,
        exercises: (data['exercises'] as List? ?? [])
            .map(
              (e) => LastWorkoutExercise(
                name: e['name'] ?? '',
                weight: e['weight']?.toString(),
                observation: e['observation'],
              ),
            )
            .toList(),
      );
}

/// `isPersonalRecord`/`previousMaxKg` da response de `PUT .../exercises/:logId` (ADR 0003).
class ExercisePersonalRecord {
  const ExercisePersonalRecord({
    required this.isPersonalRecord,
    this.previousMaxKg,
  });
  final bool isPersonalRecord;
  final double? previousMaxKg;

  factory ExercisePersonalRecord.fromJson(Map<String, dynamic>? json) =>
      ExercisePersonalRecord(
        isPersonalRecord: json?['isPersonalRecord'] == true,
        previousMaxKg: (json?['previousMaxKg'] as num?)?.toDouble(),
      );
}

/// Um item de `personalRecords[]` da response de `PATCH .../finish` (ADR 0003).
class SessionPersonalRecord {
  const SessionPersonalRecord({
    required this.exerciseName,
    required this.currentKg,
    required this.previousMaxKg,
  });
  final String exerciseName;
  final double currentKg;
  final double previousMaxKg;

  factory SessionPersonalRecord.fromJson(Map<String, dynamic> json) =>
      SessionPersonalRecord(
        exerciseName: json['exerciseName'] ?? '',
        currentKg: (json['currentKg'] as num?)?.toDouble() ?? 0,
        previousMaxKg: (json['previousMaxKg'] as num?)?.toDouble() ?? 0,
      );

  static List<SessionPersonalRecord> listFrom(Object? json) =>
      (json as List? ?? [])
          .map(
            (e) => SessionPersonalRecord.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList();
}

class DailyTip {
  DailyTip({required this.categoria, required this.texto});
  final String? categoria;
  final String? texto;
}

class ReferralInfo {
  ReferralInfo({required this.eligible, this.code, this.inviteLink});
  final bool eligible;
  final String? code;
  final String? inviteLink;
}

class TodayWorkout {
  TodayWorkout({
    required this.isRest,
    required this.dayName,
    required this.focusLabel,
    required this.exercises,
  });
  final bool isRest;
  final String dayName;
  final String focusLabel;
  final List<WorkoutExercise> exercises;

  factory TodayWorkout.fromJson(Map<String, dynamic> json) => TodayWorkout(
    isRest: json['isRest'] ?? false,
    dayName: json['dayName'] ?? '',
    focusLabel: json['focusLabel'] ?? '',
    exercises: (json['exercises'] as List? ?? [])
        .map((e) => WorkoutExercise.fromJson(e))
        .toList(),
  );
}

class ProgressInfo {
  ProgressInfo({
    this.currentWeight,
    this.currentHeight,
    this.weightLostPercent,
  });
  final num? currentWeight;
  final num? currentHeight;
  final num? weightLostPercent;
}

/// Período grátis da loja em andamento (`storeTrial`, contrato `subscription` 1.1.0).
class StoreTrialInfo {
  const StoreTrialInfo({
    required this.endsAt,
    required this.willRenew,
    this.productId,
  });

  /// Fim do período grátis = 1ª cobrança.
  final DateTime endsAt;

  /// `false` quando o usuário desligou a renovação na loja.
  final bool willRenew;
  final String? productId;

  /// `null` se o campo vier ausente/nulo (backend antigo) ou malformado.
  static StoreTrialInfo? tryParse(Object? json) {
    if (json is! Map) return null;
    final endsAt = json['endsAt'];
    final parsed = endsAt is String ? DateTime.tryParse(endsAt) : null;
    if (parsed == null) return null;
    final productId = json['productId'];
    return StoreTrialInfo(
      endsAt: parsed,
      willRenew: json['willRenew'] == true,
      productId: productId is String ? productId : null,
    );
  }
}

class SubscriptionInfo {
  SubscriptionInfo({
    required this.isValid,
    this.status,
    this.dueDate,
    required this.isFreeTrial,
    this.provider,
    this.storeState,
    this.storeTrial,
  });
  final bool isValid;
  final String? status;

  /// Próxima cobrança (`active`), fim da carência (`grace`) ou fim do acesso (`canceled`).
  final DateTime? dueDate;
  final bool isFreeTrial;

  /// 'google' | 'apple' em assinaturas de loja; null no Mercado Pago.
  final String? provider;

  /// Estado informado pela loja: active, grace, canceled, on_hold, paused, pending, expired, revoked.
  final String? storeState;

  /// Trial de 7 dias da loja. [isFreeTrial] continua sendo só o trial antigo do backend.
  final StoreTrialInfo? storeTrial;

  /// Cobrança da renovação falhou; a loja mantém o acesso até [dueDate].
  bool get isInGracePeriod => isValid && storeState == 'grace';

  /// Renovação desligada pelo usuário; acesso até [dueDate], sem nova cobrança.
  bool get isRenewalCanceled => isValid && storeState == 'canceled';

  factory SubscriptionInfo.fromJson(Map<String, dynamic> json) =>
      SubscriptionInfo(
        isValid: json['isValid'] ?? false,
        status: json['status'],
        dueDate: json['dueDate'] != null
            ? DateTime.tryParse(json['dueDate'])
            : null,
        isFreeTrial: json['isFreeTrial'] ?? false,
        provider: json['provider'] as String?,
        storeState: json['storeState'] as String?,
        storeTrial: StoreTrialInfo.tryParse(json['storeTrial']),
      );
}

/// Resultado do POST /app/workout/generate.
/// - limitReached: já gerou 3 planos no mês;
/// - cycleInProgress: plano em andamento — novo plano só ao concluir o ciclo ou renovar a assinatura;
/// - unavailable: recusa com motivo desconhecido (backend mais novo) — não abre o paywall.
enum GenerationStart {
  started,
  subscriptionRequired,
  limitReached,
  cycleInProgress,
  unavailable,
}

/// Por que um novo plano está (ou não) liberado — espelha a política do backend.
enum NewPlanReason {
  noPlan,
  notStarted,
  cycleCompleted,
  subscriptionRenewed,
  limit,
  cycleInProgress,
  unknown,
}

NewPlanReason _newPlanReasonFrom(String? value) => switch (value) {
  'no_plan' => NewPlanReason.noPlan,
  'not_started' => NewPlanReason.notStarted,
  'cycle_completed' => NewPlanReason.cycleCompleted,
  'subscription_renewed' => NewPlanReason.subscriptionRenewed,
  'limit' => NewPlanReason.limit,
  'cycle_in_progress' => NewPlanReason.cycleInProgress,
  _ => NewPlanReason.unknown,
};

/// Dashboard do plano (GET /app/workout/plan-progress): ciclo de 3 meses = 12 semanas × meta semanal.
class PlanProgress {
  PlanProgress({
    required this.hasPlan,
    required this.cycleWeeks,
    this.cycleStartedAt,
    this.cycleEndsAt,
    required this.cycleReached,
    this.currentWeek,
    required this.daysRemaining,
    required this.trainingDaysPerWeek,
    required this.plannedWorkouts,
    required this.executedWorkouts,
    required this.expectedToDate,
    required this.completionPercentage,
    this.adherencePercentage,
    required this.newPlanAllowed,
    required this.newPlanReason,
    required this.generationsLimit,
    required this.generationsRemaining,
  });

  final bool hasPlan;
  final int cycleWeeks;
  final DateTime? cycleStartedAt;
  final DateTime? cycleEndsAt;
  final bool cycleReached;

  /// Semana do ciclo (1..[cycleWeeks]) informada pelo backend; `null` antes do primeiro
  /// treino ou em backends antigos (ver `resolvePlanCycleWeek`).
  final int? currentWeek;
  final int daysRemaining;
  final int trainingDaysPerWeek;
  final int plannedWorkouts;
  final int executedWorkouts;
  final int expectedToDate;
  final int completionPercentage;

  /// Executados ÷ esperados até hoje; null antes do primeiro treino concluído.
  final int? adherencePercentage;
  final bool newPlanAllowed;
  final NewPlanReason newPlanReason;
  final int generationsLimit;
  final int generationsRemaining;

  bool get cycleStarted => cycleStartedAt != null;

  factory PlanProgress.fromJson(Map<String, dynamic> json) {
    // Checagem por tipo (não `as`): payload inesperado degrada para defaults em vez de lançar.
    Map<String, dynamic> asMap(Object? v) =>
        v is Map ? v.cast<String, dynamic>() : const {};
    int? asIntOrNull(Object? v) => v is num ? v.toInt() : null;
    int asInt(Object? v) => asIntOrNull(v) ?? 0;
    DateTime? asDate(Object? v) => v is String ? DateTime.tryParse(v) : null;
    final cycle = asMap(json['cycle']);
    final newPlan = asMap(json['newPlan']);
    final reason = newPlan['reason'];
    return PlanProgress(
      hasPlan: json['hasPlan'] == true,
      cycleWeeks: asInt(cycle['weeks']),
      cycleStartedAt: asDate(cycle['startedAt']),
      cycleEndsAt: asDate(cycle['endsAt']),
      cycleReached: cycle['reached'] == true,
      currentWeek: asIntOrNull(cycle['currentWeek']),
      daysRemaining: asInt(cycle['daysRemaining']),
      trainingDaysPerWeek: asInt(json['trainingDaysPerWeek']),
      plannedWorkouts: asInt(json['plannedWorkouts']),
      executedWorkouts: asInt(json['executedWorkouts']),
      expectedToDate: asInt(json['expectedToDate']),
      completionPercentage: asInt(json['completionPercentage']),
      adherencePercentage: asIntOrNull(json['adherencePercentage']),
      newPlanAllowed: newPlan['allowed'] == true,
      newPlanReason: _newPlanReasonFrom(reason is String ? reason : null),
      generationsLimit: asInt(newPlan['generationsLimit']),
      generationsRemaining: asInt(newPlan['generationsRemaining']),
    );
  }
}

class ExerciseVideo {
  ExerciseVideo({
    this.title,
    this.url,
    this.thumbnail,
    this.duration,
    this.views,
  });
  final String? title;
  final String? url;
  final String? thumbnail;
  final String? duration;
  final String? views;

  factory ExerciseVideo.fromJson(Map<String, dynamic> json) => ExerciseVideo(
    title: json['title'],
    url: json['url'],
    thumbnail: json['thumbnail'],
    duration: json['duration'],
    views: json['views'],
  );
}

class ExerciseAlternative {
  ExerciseAlternative({required this.nome, this.series, this.repeticoes});
  final String nome;
  final String? series;
  final String? repeticoes;

  factory ExerciseAlternative.fromJson(Map<String, dynamic> json) =>
      ExerciseAlternative(
        nome: json['nome'] ?? json['name'] ?? '',
        series: json['series']?.toString(),
        repeticoes: json['repeticoes']?.toString(),
      );
}

class AppApi {
  AppApi(this._dio);
  final Dio _dio;

  Future<CurrentWorkout?> getCurrentWorkout() async {
    final response = await _dio.get('/app/workout/current');
    final data = response.data;
    if (data == null || data['lastWorkout'] == null) return null;
    final workout = data['lastWorkout'];
    final id = workout['id'];
    return CurrentWorkout(
      id: id is String ? id : null,
      name: workout['name'] ?? 'Treino',
      days: (workout['days'] as List? ?? [])
          .map((d) => WorkoutDay.fromJson(d))
          .toList(),
    );
  }

  Future<LastWorkout?> getLastWorkout() async {
    final response = await _dio.get('/app/workout/last');
    final data = response.data;
    if (data == null) return null;
    return LastWorkout(
      date: data['date'] != null ? DateTime.tryParse(data['date']) : null,
      startedAt: data['startedAt'] != null
          ? DateTime.tryParse(data['startedAt'])
          : null,
      isToday: data['isToday'] == true,
      dayName: data['dayName'] ?? '',
      exercises: (data['exercises'] as List? ?? [])
          .map(
            (e) => LastWorkoutExercise(
              name: e['name'] ?? '',
              weight: e['weight']?.toString(),
              observation: e['observation'],
            ),
          )
          .toList(),
    );
  }

  Future<void> logWorkout({
    required String dayName,
    required DateTime startedAt,
    required DateTime endedAt,
    String? mood,
    String? sessionId,
    String? ownerId,
    required List<Map<String, dynamic>> exercises,
  }) async {
    await _dio.post(
      '/app/workout/log',
      data: {
        'sessionId': ?sessionId,
        'ownerId': ?ownerId,
        'dayName': dayName,
        'startedAt': startedAt.toIso8601String(),
        'endedAt': endedAt.toIso8601String(),
        'mood': mood,
        'exercises': exercises,
      },
    );
  }

  /// Devolve a response de `exercise` (`isPersonalRecord`/`previousMaxKg`) e `finish`
  /// (`personalRecords[]`) — `null` para as demais ações, que não têm UI dependente da
  /// response (ADR 0003). O chamador decide se espera por ela ou dispara e esquece.
  Future<Map<String, dynamic>?> syncCachedWorkout(
    Map<String, dynamic> payload,
  ) async {
    final action = payload['_action'];
    if (action == null) {
      // Previously staged whole-workout payloads remain deliverable after upgrade.
      await _dio.post('/app/workout/log', data: payload);
      return null;
    }
    final session = Uri.encodeComponent(payload['sessionId'] as String);
    final path = '/app/workout/sessions/$session';
    final body = Map<String, dynamic>.from(payload)..remove('_action');
    switch (action) {
      case 'start':
        await _dio.post(path, data: body);
        return null;
      case 'exercise':
        final response = await _dio.put(
          '$path/exercises/${Uri.encodeComponent(payload['logId'] as String)}',
          data: body,
        );
        return response.data is Map
            ? Map<String, dynamic>.from(response.data as Map)
            : null;
      case 'removeExercise':
        await _dio.delete(
          '$path/exercises/${Uri.encodeComponent(payload['logId'] as String)}',
        );
        return null;
      case 'finish':
        // Also trim finish operations already queued by an earlier app version.
        final response = await _dio.patch(
          path,
          data: {
            'ownerId': payload['ownerId'],
            'endedAt': payload['endedAt'],
            'mood': payload['mood'],
            'feedback': payload['feedback'],
          },
        );
        return response.data is Map
            ? Map<String, dynamic>.from(response.data as Map)
            : null;
      case 'cancel':
        await _dio.delete(path);
        return null;
      default:
        throw StateError('Unknown workout operation');
    }
  }

  /// Fora `started`, nada é gerado: sem assinatura o app oferece o "Assinar"; nos demais
  /// casos explica por que o novo plano ainda não está liberado.
  Future<GenerationStart> generateWorkout({String? language}) async {
    final response = await _dio.post(
      '/app/workout/generate',
      data: {'language': language ?? 'pt-BR'},
    );
    final data = response.data;
    if (data is! Map || data['started'] != false) {
      return GenerationStart.started;
    }
    return switch (data['reason']) {
      'limit' => GenerationStart.limitReached,
      'cycle_in_progress' => GenerationStart.cycleInProgress,
      // Sem motivo = backend antigo, que só recusava por falta de assinatura.
      'subscription_required' || null => GenerationStart.subscriptionRequired,
      _ => GenerationStart.unavailable,
    };
  }

  Future<PlanProgress> getPlanProgress() async {
    final response = await _dio.get('/app/workout/plan-progress');
    final data = response.data;
    if (data is! Map) {
      throw const FormatException(
        'Unexpected /app/workout/plan-progress payload',
      );
    }
    return PlanProgress.fromJson(data.cast<String, dynamic>());
  }

  /// Fire-and-forget: notifica o backend que o timer de descanso local terminou para
  /// disparar push FCM (multi-device, complementa a notificação local do app).
  Future<void> fireRestTimerPush() async {
    try {
      await _dio.post('/app/workout/rest-timer-push');
    } catch (_) {}
  }

  /// 'idle' | 'running' | 'failed' — 'failed' quando a última geração terminou sem treino.
  Future<String> getGenerationStatus() async {
    final response = await _dio.get('/app/workout/generation');
    return (response.data?['status'] as String?) ?? 'idle';
  }

  /// Link do Mercado Pago para assinar; null se a assinatura já está ativa.
  Future<String?> getCheckoutUrl() async {
    final response = await _dio.post('/app/subscription/checkout');
    return response.data['paymentUrl'] as String?;
  }

  Future<DailyTip> getTodayTip() async {
    final response = await _dio.get('/app/tips/today');
    return DailyTip(
      categoria: response.data['categoria'],
      texto: response.data['texto'],
    );
  }

  Future<ReferralInfo> getReferral() async {
    final response = await _dio.get('/app/referral');
    return ReferralInfo(
      eligible: response.data['eligible'] ?? false,
      code: response.data['code'],
      inviteLink: response.data['inviteLink'],
    );
  }

  Future<TodayWorkout> getTodayWorkout() async {
    final response = await _dio.get('/app/workout/today');
    return TodayWorkout.fromJson(response.data);
  }

  Future<ProgressInfo> getProgress() async {
    final response = await _dio.get('/app/progress');
    return ProgressInfo(
      currentWeight: response.data['currentWeight'],
      currentHeight: response.data['currentHeight'],
      weightLostPercent: response.data['weightLostPercent'],
    );
  }

  Future<List<WorkoutHistoryEntry>> getWorkoutHistory() async {
    final response = await _dio.get('/app/workout/history');
    return (response.data as List? ?? [])
        .map((e) => WorkoutHistoryEntry.fromJson(e))
        .toList();
  }

  Future<void> updateProgress({double? weight, double? height}) async {
    await _dio.put(
      '/app/progress',
      data: {'weight': ?weight, 'height': ?height},
    );
  }

  Future<SubscriptionInfo> getSubscription() async {
    final response = await _dio.get('/app/subscription');
    return SubscriptionInfo.fromJson(response.data);
  }

  Future<List<ExerciseVideo>> getExerciseVideos(String name) async {
    final response = await _dio.get(
      '/agent/exercise-video',
      queryParameters: {'name': name},
    );
    return (response.data['videos'] as List? ?? [])
        .map((v) => ExerciseVideo.fromJson(v))
        .toList();
  }

  Future<List<ExerciseAlternative>> getExerciseAlternatives({
    required String exerciseName,
    String series = '3',
    String reps = '12',
    bool isCardio = false,
  }) async {
    final response = await _dio.post(
      '/app/workout/exercise/alternatives',
      data: {
        'exerciseName': exerciseName,
        'series': series,
        'reps': reps,
        'isCardio': isCardio,
      },
    );
    return (response.data['alternatives'] as List? ?? [])
        .map((a) => ExerciseAlternative.fromJson(a))
        .toList();
  }

  Future<void> swapExercisePermanently({
    required String originalExerciseName,
    required String newName,
    String? newSeries,
    String? newReps,
  }) async {
    await _dio.post(
      '/app/workout/exercise/swap/permanent',
      data: {
        'originalExerciseName': originalExerciseName,
        'newName': newName,
        'newSeries': ?newSeries,
        'newReps': ?newReps,
      },
    );
  }
}

final appApiProvider = Provider<AppApi>(
  (ref) => AppApi(ref.watch(apiClientProvider).dio),
);

final currentWorkoutProvider = FutureProvider.autoDispose<CurrentWorkout?>((
  ref,
) {
  return ref.watch(appApiProvider).getCurrentWorkout();
});

final lastWorkoutProvider = FutureProvider.autoDispose<LastWorkout?>((ref) {
  return ref.watch(appApiProvider).getLastWorkout();
});

final todayTipProvider = FutureProvider.autoDispose<DailyTip>((ref) {
  return ref.watch(appApiProvider).getTodayTip();
});

final referralProvider = FutureProvider.autoDispose<ReferralInfo>((ref) {
  return ref.watch(appApiProvider).getReferral();
});

final todayWorkoutProvider = FutureProvider.autoDispose<TodayWorkout>((ref) {
  return ref.watch(appApiProvider).getTodayWorkout();
});

final progressProvider = FutureProvider.autoDispose<ProgressInfo>((ref) {
  return ref.watch(appApiProvider).getProgress();
});

final exerciseVideosProvider = FutureProvider.autoDispose
    .family<List<ExerciseVideo>, String>((ref, name) {
      return ref.watch(appApiProvider).getExerciseVideos(name);
    });

final planProgressProvider = FutureProvider.autoDispose<PlanProgress>((ref) {
  return ref.watch(appApiProvider).getPlanProgress();
});

final subscriptionProvider = FutureProvider.autoDispose<SubscriptionInfo>((
  ref,
) {
  return ref.watch(appApiProvider).getSubscription();
});

final workoutHistoryProvider =
    FutureProvider.autoDispose<List<WorkoutHistoryEntry>>((ref) {
      return ref.watch(appApiProvider).getWorkoutHistory();
    });
