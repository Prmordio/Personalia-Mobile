import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/remote_config/app_remote_config.dart';
import '../../../core/telemetry/app_telemetry.dart';
import '../../../core/telemetry/user_telemetry_sync.dart' show jwtSubject;
import '../../../core/providers.dart';
import '../../home/data/app_api.dart';
import '../../home/state/feature_access.dart';
import '../data/age_block_store.dart';
import '../data/onboarding_api.dart';
import '../domain/age_policy.dart';

/// Origem do paywall mostrado dentro do onboarding (`paywall_viewed.source`).
const paywallSourceOnboarding = 'onboarding';
const paywallSourceSubscriptionRequired = 'subscription_required';

enum OnboardingStep {
  name,
  disclaimer,
  gender,
  birthDate,
  weight,
  height,
  profileConfirmation,
  mainGoal,
  healthConditions,
  activityLevel,
  anamnesisConfirmation,
  trainingDuration,
  trainingDays,
  gymTime,
  cardio,
  trainingFocus,

  /// Paywall em tela cheia (substitui o antigo anúncio do trial do backend).
  paywall,
  generating,
  done,
}

class OnboardingState {
  const OnboardingState({
    this.step = OnboardingStep.name,
    this.loading = false,
    this.error,
    this.fieldErrors = const {},
    this.resumed = false,
    this.name = '',
    this.gender,
    this.birthDate,
    this.weight,
    this.height,
    this.email = '',
    this.disclaimerAccepted = false,
    this.cpf = '',
    this.mainGoal,
    this.hasDiseases,
    this.diseases = '',
    this.hasPhysicalLimitations,
    this.physicalLimitations = '',
    this.physicalActivityLevel,
    this.minTrainingDuration,
    this.maxTrainingDuration,
    this.trainingDaysPerWeek,
    this.wantsCardio,
    this.trainingFocus,
    this.preferredGymTime,
    this.generationTimedOut = false,
    this.ageBlocked = false,
    this.guardianAcknowledged = false,
    this.paywallSource = paywallSourceOnboarding,
  });

  final OnboardingStep step;
  final bool loading;
  final String? error;
  final Map<String, String> fieldErrors;
  final bool resumed;

  // Perfil (nome → CPF → disclaimer → o restante)
  final String name;
  final String? gender;
  final DateTime? birthDate;
  final num? weight;
  final num? height;
  final String email;

  // Termos. O CPF saiu do onboarding: só é reenviado se a conta antiga já tinha um.
  final bool disclaimerAccepted;
  final String cpf;

  /// Ciência dos responsáveis (menores de 18).
  final bool guardianAcknowledged;

  // Anamnese
  final String? mainGoal;
  final bool? hasDiseases;
  final String diseases;
  final bool? hasPhysicalLimitations;
  final String physicalLimitations;
  final String? physicalActivityLevel;

  // Preferências de treino
  final int? minTrainingDuration;
  final int? maxTrainingDuration;
  final int? trainingDaysPerWeek;
  final bool? wantsCardio;
  final String? trainingFocus;
  final String? preferredGymTime;

  final bool generationTimedOut;

  /// O backend recusou a idade (`AGE_BELOW_MINIMUM`): só resta sair (e apagar a conta).
  final bool ageBlocked;

  /// `source` do paywall do onboarding: `onboarding` ou `subscription_required`.
  final String paywallSource;

  /// Menor de 18 pela data informada (só no aparelho; nunca vai para analytics).
  bool isMinorAt(DateTime today) =>
      birthDate != null && ageOn(birthDate!, today) < adultAge;

  OnboardingState copyWith({
    OnboardingStep? step,
    bool? loading,
    String? error,
    Map<String, String>? fieldErrors,
    bool? resumed,
    String? name,
    String? gender,
    DateTime? birthDate,
    num? weight,
    num? height,
    String? email,
    bool? disclaimerAccepted,
    String? cpf,
    String? mainGoal,
    bool? hasDiseases,
    String? diseases,
    bool? hasPhysicalLimitations,
    String? physicalLimitations,
    String? physicalActivityLevel,
    int? minTrainingDuration,
    int? maxTrainingDuration,
    int? trainingDaysPerWeek,
    bool? wantsCardio,
    String? trainingFocus,
    String? preferredGymTime,
    bool clearPreferredGymTime = false,
    bool? generationTimedOut,
    bool? ageBlocked,
    bool? guardianAcknowledged,
    String? paywallSource,
  }) {
    return OnboardingState(
      step: step ?? this.step,
      loading: loading ?? this.loading,
      error: error,
      fieldErrors: fieldErrors ?? this.fieldErrors,
      resumed: resumed ?? this.resumed,
      name: name ?? this.name,
      gender: gender ?? this.gender,
      birthDate: birthDate ?? this.birthDate,
      weight: weight ?? this.weight,
      height: height ?? this.height,
      email: email ?? this.email,
      disclaimerAccepted: disclaimerAccepted ?? this.disclaimerAccepted,
      cpf: cpf ?? this.cpf,
      mainGoal: mainGoal ?? this.mainGoal,
      hasDiseases: hasDiseases ?? this.hasDiseases,
      diseases: diseases ?? this.diseases,
      hasPhysicalLimitations:
          hasPhysicalLimitations ?? this.hasPhysicalLimitations,
      physicalLimitations: physicalLimitations ?? this.physicalLimitations,
      physicalActivityLevel:
          physicalActivityLevel ?? this.physicalActivityLevel,
      minTrainingDuration: minTrainingDuration ?? this.minTrainingDuration,
      maxTrainingDuration: maxTrainingDuration ?? this.maxTrainingDuration,
      trainingDaysPerWeek: trainingDaysPerWeek ?? this.trainingDaysPerWeek,
      wantsCardio: wantsCardio ?? this.wantsCardio,
      trainingFocus: trainingFocus ?? this.trainingFocus,
      preferredGymTime: clearPreferredGymTime
          ? null
          : (preferredGymTime ?? this.preferredGymTime),
      generationTimedOut: generationTimedOut ?? this.generationTimedOut,
      ageBlocked: ageBlocked ?? this.ageBlocked,
      guardianAcknowledged: guardianAcknowledged ?? this.guardianAcknowledged,
      paywallSource: paywallSource ?? this.paywallSource,
    );
  }
}

const _anamnesisOrder = [
  OnboardingStep.mainGoal,
  OnboardingStep.healthConditions,
  OnboardingStep.activityLevel,
];

/// `true` quando o paywall do fim do onboarding deve ser pulado: assinatura válida ou conta
/// na allowlist `unlimited_access_email_hashes` (ex.: conta demo da revisão da Apple).
typedef HasPaidAccess = Future<bool> Function(String email);

/// `sub` do JWT da sessão atual (dono da marca de bloqueio por idade); `null` sem sessão.
typedef ReadUserId = Future<String?> Function();

class OnboardingController extends StateNotifier<OnboardingState> {
  OnboardingController(
    this._api,
    this._appApi, {
    AgeBlockStore? ageBlockStore,
    HasPaidAccess? hasPaidAccess,
    ReadUserId? readUserId,
    DateTime Function()? clock,
  }) : _ageBlockStore = ageBlockStore ?? AgeBlockStore(),
       _hasPaidAccess = hasPaidAccess ?? ((_) async => false),
       _readUserId = readUserId ?? (() async => null),
       _clock = clock ?? DateTime.now,
       super(const OnboardingState());

  final OnboardingApi _api;
  final AppApi _appApi;
  final AgeBlockStore _ageBlockStore;
  final HasPaidAccess _hasPaidAccess;
  final ReadUserId _readUserId;
  final DateTime Function() _clock;

  Future<String?> _userId() async {
    try {
      return await _readUserId();
    } catch (_) {
      return null;
    }
  }

  /// Carrega o status atual (chamado ao entrar na wizard) e pula pro passo certo,
  /// pré-preenchendo o que já foi salvo — cobre o caso do usuário fechar o app no meio.
  Future<void> resume() async {
    state = state.copyWith(loading: true, error: null);
    // Bloqueio por idade sobrevive ao app fechado: volta direto para a tela de saída.
    final blocked = await _ageBlockStore.isBlockedFor(await _userId());
    // A wizard pode ter sido fechada (logout, invalidate) enquanto esperava.
    if (!mounted) return;
    if (blocked) {
      state = state.copyWith(loading: false, resumed: true, ageBlocked: true);
      return;
    }
    try {
      final status = await _api.getStatus();
      if (!mounted) return;
      final p = status.profile;
      final a = status.anamnesis;
      final t = status.trainingPreferences;
      state = state.copyWith(
        loading: false,
        resumed: true,
        name: p.name ?? '',
        gender: p.gender,
        birthDate: p.birthDate != null ? _parseBrDate(p.birthDate!) : null,
        weight: p.weight,
        height: p.height,
        email: p.email ?? '',
        cpf: p.cpf ?? '',
        disclaimerAccepted: status.disclaimerAccepted,
        guardianAcknowledged: status.guardianAcknowledged == true,
        mainGoal: a?.mainGoal,
        hasDiseases: a?.hasDiseases,
        diseases: a?.diseases ?? '',
        hasPhysicalLimitations: a?.hasPhysicalLimitations,
        physicalLimitations: a?.physicalLimitations ?? '',
        physicalActivityLevel: a?.physicalActivityLevel,
        minTrainingDuration: t?.minTrainingDuration,
        maxTrainingDuration: t?.maxTrainingDuration,
        trainingDaysPerWeek: t?.trainingDaysPerWeek,
        wantsCardio: t?.wantsCardio,
        trainingFocus: t?.trainingFocus,
        preferredGymTime: t?.preferredGymTime,
        step: _stepFor(status.nextStep),
      );
    } catch (_) {
      // Falha ao consultar o status: segue do início (perfil) em vez de travar a wizard.
      if (mounted) state = state.copyWith(loading: false, resumed: true);
    }
  }

  OnboardingStep _stepFor(String nextStep) {
    switch (nextStep) {
      // "Termos pendentes" (o nome é legado: não implica CPF). Os termos ficam no Perfil 2/2.
      case 'ANAMNESIS':
        return OnboardingStep.mainGoal;
      case 'TRAINING_PREFERENCES':
        return OnboardingStep.trainingDuration;
      case 'DONE':
        return OnboardingStep.done;
      default:
        return OnboardingStep.name;
    }
  }

  DateTime? _parseBrDate(String ddMMyyyy) => parseBrDate(ddMMyyyy);

  String _formatBrDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

  void clearError() =>
      state = state.copyWith(error: null, fieldErrors: const {});

  void goTo(OnboardingStep step) => state = state.copyWith(step: step);

  // --- Nome → Disclaimer ---

  void setName(String value) =>
      state = state.copyWith(name: value, step: OnboardingStep.disclaimer);

  void setDisclaimerAccepted(bool value) =>
      state = state.copyWith(disclaimerAccepted: value);

  void confirmDisclaimer() {
    if (!state.disclaimerAccepted) return;
    state = state.copyWith(step: OnboardingStep.gender);
  }

  // --- Resto do perfil ---

  void setGender(String value) =>
      state = state.copyWith(gender: value, step: OnboardingStep.birthDate);

  /// Só guarda a data escolhida no picker — o avanço de passo acontece em [confirmBirthDate],
  /// disparado pelo botão "Continuar" (o picker sozinho não deve pular de tela).
  void pickBirthDate(DateTime value) =>
      state = state.copyWith(birthDate: value);

  void confirmBirthDate() {
    if (state.birthDate == null) return;
    state = state.copyWith(step: OnboardingStep.weight);
  }

  void setWeight(num value) =>
      state = state.copyWith(weight: value, step: OnboardingStep.height);

  void setHeight(num value) => state = state.copyWith(
    height: value,
    step: OnboardingStep.profileConfirmation,
  );

  /// Confirma perfil + termos juntos (Perfil 1/2 e 2/2, um único ponto de envio). Ordem
  /// importa: o endpoint de disclaimer exige name/email já persistidos, por isso o perfil
  /// vai primeiro. A idade mínima não é checada aqui: quem decide é o backend
  /// (`AGE_BELOW_MINIMUM`); [minAge] só define a faixa que exige os responsáveis.
  Future<bool> submitProfileForm({
    required String name,
    required String gender,
    required DateTime birthDate,
    required num weight,
    required num height,
    required String email,
    required bool accepted,
    bool guardianAcknowledged = false,
    int minAge = defaultMinUserAge,
  }) async {
    final band = ageBandOf(ageOn(birthDate, _clock()), minAge: minAge);
    final errors = <String, String>{
      if (!accepted) 'accepted': 'disclaimerCheckbox',
      if (band == AgeBand.minor && !guardianAcknowledged)
        'guardian': 'onboardingGuardianConsentRequired',
    };
    if (errors.isNotEmpty) {
      state = state.copyWith(fieldErrors: errors);
      return false;
    }
    state = state.copyWith(
      name: name,
      gender: gender,
      birthDate: birthDate,
      weight: weight,
      height: height,
      email: email,
      disclaimerAccepted: accepted,
      // A tela só manda `true` com o checkbox visível (faixa local 16–17 ou pedido do
      // backend via GUARDIAN_ACK_REQUIRED, ex.: fuso no aniversário ou idade mínima
      // diferente entre Remote Config e backend): aqui o aceite não é descartado.
      guardianAcknowledged: guardianAcknowledged,
      fieldErrors: const {},
      error: null,
      step: OnboardingStep.profileConfirmation,
    );
    return submitProfile();
  }

  Future<bool> submitProfile() async {
    if (state.birthDate == null || state.gender == null) return false;
    state = state.copyWith(loading: true, error: null, fieldErrors: const {});
    try {
      await _api.updateProfile(
        name: state.name,
        gender: state.gender!,
        birthDate: _formatBrDate(state.birthDate!),
        weight: state.weight!,
        height: state.height!,
        email: state.email,
      );
    } on AgeBelowMinimumException {
      // Nada foi gravado no backend. Sem parâmetros no evento: nem idade nem data.
      final userId = await _userId();
      if (userId != null) await _ageBlockStore.markBlocked(userId);
      AppTelemetry.instance.event('onboarding_age_blocked');
      state = state.copyWith(loading: false, ageBlocked: true);
      return false;
    } on OnboardingValidationException catch (e) {
      state = state.copyWith(
        loading: false,
        fieldErrors: e.errors,
        step: OnboardingStep.name,
      );
      return false;
    } on OnboardingConflictException catch (e) {
      state = state.copyWith(
        loading: false,
        fieldErrors: {e.field: e.message},
        step: OnboardingStep.name,
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        loading: false,
        error: 'errOnboardingCannotSaveProfile',
      );
      return false;
    }

    try {
      await _api.acceptDisclaimer(
        accepted: state.disclaimerAccepted,
        // CPF opcional (contrato 1.1.0): vazio não vai na requisição.
        cpf: state.cpf.isEmpty ? null : state.cpf,
        guardianAcknowledged: state.guardianAcknowledged,
      );
    } on GuardianAckRequiredException {
      state = state.copyWith(
        loading: false,
        fieldErrors: const {'guardian': 'onboardingGuardianConsentRequired'},
        step: OnboardingStep.disclaimer,
      );
      return false;
    } on OnboardingValidationException catch (e) {
      state = state.copyWith(
        loading: false,
        fieldErrors: e.errors,
        step: OnboardingStep.disclaimer,
      );
      return false;
    } on OnboardingConflictException catch (e) {
      state = state.copyWith(
        loading: false,
        fieldErrors: {e.field: e.message},
        step: OnboardingStep.disclaimer,
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        loading: false,
        error: 'errOnboardingCannotSaveTerms',
      );
      return false;
    }

    // Menores: sem sinais de personalização de anúncios (LGPD Art. 14 / GDPR-K).
    if (state.isMinorAt(_clock())) {
      AppTelemetry.instance.setAdPersonalizationAllowed(false);
    }
    state = state.copyWith(loading: false, step: OnboardingStep.mainGoal);
    return true;
  }

  /// Apaga a marca local do bloqueio por idade (depois de "Sair").
  Future<void> clearAgeBlock() => _ageBlockStore.clear();

  // --- Anamnese ---

  void setMainGoal(String value) => state = state.copyWith(
    mainGoal: value,
    step: OnboardingStep.healthConditions,
  );

  // --- Doenças + limitações físicas (uma tela só, com campo de texto condicional) ---

  void setHasDiseases(bool value) => state = state.copyWith(
    hasDiseases: value,
    diseases: value ? state.diseases : '',
    fieldErrors: const {},
  );

  void setDiseases(String value) => state = state.copyWith(diseases: value);

  void setHasLimitations(bool value) => state = state.copyWith(
    hasPhysicalLimitations: value,
    physicalLimitations: value ? state.physicalLimitations : '',
    fieldErrors: const {},
  );

  void setLimitations(String value) =>
      state = state.copyWith(physicalLimitations: value);

  /// Valida as duas perguntas juntas antes de avançar: cada uma respondida, e com texto
  /// preenchido quando a resposta for "Sim" (mesma regra do backend, InputValidatorService).
  void confirmHealthConditions() {
    final errors = <String, String>{};
    if (state.hasDiseases == null) {
      errors['hasDiseases'] = 'errOnboardingAnswerDisease';
    } else if (state.hasDiseases == true && state.diseases.trim().length < 2) {
      errors['diseases'] = 'errOnboardingDescribeDisease';
    }
    if (state.hasPhysicalLimitations == null) {
      errors['hasLimitations'] = 'errOnboardingAnswerLimitation';
    } else if (state.hasPhysicalLimitations == true &&
        state.physicalLimitations.trim().length < 2) {
      errors['limitations'] = 'errOnboardingDescribeLimitation';
    }
    if (errors.isNotEmpty) {
      state = state.copyWith(fieldErrors: errors);
      return;
    }
    state = state.copyWith(
      fieldErrors: const {},
      step: OnboardingStep.activityLevel,
    );
  }

  void setActivityLevel(String value) => state = state.copyWith(
    physicalActivityLevel: value,
    step: OnboardingStep.anamnesisConfirmation,
  );

  Future<bool> submitAnamnesis() async {
    state = state.copyWith(loading: true, error: null, fieldErrors: const {});
    try {
      await _api.saveAnamnesis(
        mainGoal: state.mainGoal!,
        hasDiseases: state.hasDiseases ?? false,
        diseases: state.diseases,
        hasPhysicalLimitations: state.hasPhysicalLimitations ?? false,
        physicalLimitations: state.physicalLimitations,
        physicalActivityLevel: state.physicalActivityLevel!,
      );
      state = state.copyWith(
        loading: false,
        step: OnboardingStep.trainingDuration,
      );
      return true;
    } on OnboardingValidationException catch (e) {
      state = state.copyWith(
        loading: false,
        fieldErrors: e.errors,
        step: _anamnesisOrder.first,
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        loading: false,
        error: 'errOnboardingCannotSaveAnamnesis',
      );
      return false;
    }
  }

  // --- Preferências de treino ---

  /// Duração mín./máx. ficam na mesma tela (dois spinners) — ajusta o máximo pra cima
  /// automaticamente se o usuário sobe o mínimo além dele, e vice-versa.
  void setMinDurationDraft(int value) {
    final currentMax = state.maxTrainingDuration ?? 60;
    state = state.copyWith(
      minTrainingDuration: value,
      maxTrainingDuration: currentMax < value ? value : currentMax,
    );
  }

  void setMaxDurationDraft(int value) {
    final currentMin = state.minTrainingDuration ?? 45;
    state = state.copyWith(
      maxTrainingDuration: value,
      minTrainingDuration: currentMin > value ? value : currentMin,
    );
  }

  void confirmDurationRange() => state = state.copyWith(
    minTrainingDuration: state.minTrainingDuration ?? 45,
    maxTrainingDuration: state.maxTrainingDuration ?? 60,
    step: OnboardingStep.trainingDays,
  );

  void setTrainingDaysDraft(int value) =>
      state = state.copyWith(trainingDaysPerWeek: value);

  void confirmTrainingDays() => state = state.copyWith(
    trainingDaysPerWeek: state.trainingDaysPerWeek ?? 3,
    step: OnboardingStep.gymTime,
  );

  /// Só guarda o horário digitado — o avanço de passo acontece em [confirmGymTime] ou
  /// [skipGymTime] (o campo sozinho não deve pular de tela).
  void pickGymTime(String value) =>
      state = state.copyWith(preferredGymTime: value);

  void confirmGymTime() => state = state.copyWith(step: OnboardingStep.cardio);

  void skipGymTime() => state = state.copyWith(
    clearPreferredGymTime: true,
    step: OnboardingStep.cardio,
  );

  void setWantsCardio(bool value) => state = state.copyWith(
    wantsCardio: value,
    step: OnboardingStep.trainingFocus,
  );

  void setTrainingFocus(String value) =>
      state = state.copyWith(trainingFocus: value);

  Future<bool> submitTrainingPreferences() async {
    state = state.copyWith(loading: true, error: null, fieldErrors: const {});
    try {
      await _api.saveTrainingPreferences(
        minTrainingDuration: state.minTrainingDuration!,
        maxTrainingDuration: state.maxTrainingDuration!,
        trainingDaysPerWeek: state.trainingDaysPerWeek!,
        wantsCardio: state.wantsCardio ?? false,
        trainingFocus: state.trainingFocus!,
        preferredGymTime: state.preferredGymTime,
      );
      AppTelemetry.instance.event('onboarding_completed', {
        'training_focus': state.trainingFocus,
        'days_per_week': state.trainingDaysPerWeek,
        'is_minor': state.isMinorAt(_clock()),
      });
      await _routeAfterPreferences();
      return true;
    } on OnboardingValidationException catch (e) {
      state = state.copyWith(
        loading: false,
        fieldErrors: e.errors,
        step: OnboardingStep.trainingDuration,
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        loading: false,
        error: 'errOnboardingCannotSavePrefs',
      );
      return false;
    }
  }

  /// Assinante ou conta isenta pula o paywall e gera direto; os demais veem o paywall.
  /// Falha ao checar = mostra o paywall (ele mesmo trata "já assinante").
  Future<void> _routeAfterPreferences() async {
    var hasAccess = false;
    try {
      hasAccess = await _hasPaidAccess(state.email);
    } catch (_) {}
    if (!mounted) return;
    if (hasAccess) {
      state = state.copyWith(loading: false);
      proceedToGenerate();
      return;
    }
    state = state.copyWith(
      loading: false,
      step: OnboardingStep.paywall,
      paywallSource: paywallSourceOnboarding,
    );
  }

  // --- Paywall ---

  /// "Agora não" (ou voltar): nenhum treino é gerado; a Home mostra o "Ver planos".
  void skipPaywall() => state = state.copyWith(step: OnboardingStep.done);

  /// Compra aguardando aprovação (Ask to Buy): vai para a Home sem gerar o treino.
  void purchasePending() => state = state.copyWith(step: OnboardingStep.done);

  // --- Geração automática do treino ---

  /// Depois da compra verificada (ou de pular o paywall por já ter acesso).
  void proceedToGenerate() => unawaited(_startGenerating());

  Future<void> _startGenerating() async {
    state = state.copyWith(
      step: OnboardingStep.generating,
      loading: true,
      generationTimedOut: false,
    );
    try {
      final start = await _appApi.generateWorkout();
      if (!mounted) return;
      if (start == GenerationStart.subscriptionRequired) {
        // Sem acesso (ex.: compra ainda não refletida no backend): volta ao paywall.
        state = state.copyWith(
          step: OnboardingStep.paywall,
          paywallSource: paywallSourceSubscriptionRequired,
          loading: false,
        );
        return;
      }
      if (start != GenerationStart.started) {
        // Plano bloqueado: nada vai ser gerado — vai pra Home, que mostra o card do plano.
        state = state.copyWith(step: OnboardingStep.done, loading: false);
        return;
      }
    } catch (_) {
      // Fire-and-forget, igual o botão "Gerar meu treino" da Home — segue pro polling mesmo assim.
    }

    const maxAttempts = 40; // ~2min a 3s de intervalo
    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      await Future.delayed(const Duration(seconds: 3));
      try {
        final workout = await _appApi.getCurrentWorkout();
        if (workout != null) {
          state = state.copyWith(step: OnboardingStep.done, loading: false);
          return;
        }
      } catch (_) {
        // Mantém tentando — erro transitório de rede não deve interromper o polling.
      }
    }
    state = state.copyWith(loading: false, generationTimedOut: true);
  }
}

final onboardingControllerProvider =
    StateNotifierProvider<OnboardingController, OnboardingState>((ref) {
      final appApi = ref.watch(appApiProvider);
      return OnboardingController(
        ref.watch(onboardingApiProvider),
        appApi,
        readUserId: () async {
          final token = await ref.read(tokenStorageProvider).read();
          return token == null ? null : jwtSubject(token);
        },
        hasPaidAccess: (email) async {
          if ((await appApi.getSubscription()).isValid) return true;
          if (email.trim().isEmpty) return false;
          final hashes = await ref.read(unlimitedAccessHashesProvider.future);
          return hashes.contains(hashEmail(email));
        },
      );
    });

/// Idade mínima do Remote Config (`min_user_age`); padrão 16 sem rede. Só antecipa a
/// interface (faixa do checkbox dos responsáveis e a edição de perfil): o backend decide.
final minUserAgeProvider = Provider<int>(
  (ref) => ref
      .watch(remoteConfigProvider)
      .maybeWhen(
        data: (config) =>
            parseMinUserAge(config.getString(RemoteConfigKeys.minUserAge)),
        orElse: () => defaultMinUserAge,
      ),
);
