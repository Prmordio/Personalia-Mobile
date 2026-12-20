// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'PersonalIA';

  @override
  String get continuar => 'Continuar';

  @override
  String get confirmar => 'Confirmar';

  @override
  String get pular => 'Pular';

  @override
  String get cancelar => 'Cancelar';

  @override
  String get salvar => 'Salvar';

  @override
  String get sim => 'Sim';

  @override
  String get nao => 'Não';

  @override
  String get entrar => 'Entrar';

  @override
  String get ativar => 'Ativar';

  @override
  String get agoraNao => 'Agora não';

  @override
  String get voltar => 'Voltar';

  @override
  String get genericError => 'Não foi possível concluir. Tente novamente.';

  @override
  String get welcomeBiometricButton => 'Entrar com biometria';

  @override
  String get welcomeEmailButton => 'Entrar com email e senha';

  @override
  String get welcomeWhatsAppButton => 'Já uso o PersonalIA no WhatsApp';

  @override
  String get welcomeNewUserButton =>
      'Ainda não uso o PersonalIA — criar perfil';

  @override
  String get errAuthBiometricExpired =>
      'Sua biometria expirou ou foi desativada. Entre com email e senha.';

  @override
  String get errAuthBiometricFailed =>
      'Não foi possível entrar agora. Tente novamente.';

  @override
  String get loginCreateProfileTitle => 'Criar perfil';

  @override
  String get loginSyncTitle => 'Sincronizar conta';

  @override
  String get loginCreateProfileDesc =>
      'Digite seu telefone com DDI e DDD pra criar seu perfil e receber um código de acesso.';

  @override
  String get signupTitle => 'Criar conta';

  @override
  String get signupEmailDesc =>
      'Informe seu email. Vamos enviar um código de 6 dígitos para confirmar que ele é seu.';

  @override
  String get signupPasswordDesc =>
      'Email confirmado ✅ Agora crie sua senha — você vai entrar no app com email e senha.';

  @override
  String get signupPhoneOptionalHint => 'Telefone com DDD (opcional)';

  @override
  String get signupPhoneOptionalHelp =>
      'Opcional. Vamos confirmar por SMS — usamos só para contato, não para entrar no app.';

  @override
  String get signupCreateAccount => 'Criar conta';

  @override
  String get signupGoToLogin => 'Já tenho conta — entrar';

  @override
  String get signupPhoneCodeDesc =>
      'Digite o código que enviamos por SMS para confirmar seu telefone.';

  @override
  String signupPhoneCodeSentTo(String phone) {
    return 'Enviamos um código por SMS para $phone. Digite-o para confirmar seu telefone.';
  }

  @override
  String get signupPhoneSkip => 'Pular por agora';

  @override
  String get errSignupPhoneInvalid =>
      'Telefone inválido. Informe DDD + número.';

  @override
  String get signupLinkAccountDesc =>
      'Email confirmado ✅ Encontramos sua conta do WhatsApp com este email. Crie sua senha e confirme o telefone do WhatsApp para trazer seu histórico de treinos.';

  @override
  String get signupLinkPhoneHint => 'Telefone do seu WhatsApp, com DDD';

  @override
  String get signupLinkPhoneHelp =>
      'Vamos confirmar por SMS que o número é seu.';

  @override
  String get errSignupPhoneRequired =>
      'Informe o telefone do seu WhatsApp para continuar.';

  @override
  String get errSignupPhoneUnavailable =>
      'Vincular sua conta do WhatsApp precisa de código por SMS, que está indisponível agora. Tente novamente mais tarde.';

  @override
  String get loginSyncDesc =>
      'Digite o telefone da sua conta PersonalIA no WhatsApp pra receber um código de acesso.';

  @override
  String get loginHowToReceive => 'Como você quer receber o código?';

  @override
  String loginReceiveVia(String channel) {
    return 'Receber por $channel';
  }

  @override
  String get loginEnterCode => 'Digite o código';

  @override
  String loginCodeSentVia(String channel) {
    return 'Enviamos um código de 6 dígitos por $channel.';
  }

  @override
  String get loginResendCode => 'Reenviar código';

  @override
  String get loginUseOtherPhone => 'Usar outro número';

  @override
  String get errAuthCannotVerifyPhone =>
      'Não foi possível verificar esse número.';

  @override
  String get errAuthCannotSendCode =>
      'Não foi possível enviar o código. Tente novamente.';

  @override
  String get infoAuthCodeResent => 'Código reenviado.';

  @override
  String get errAuthCannotResendCode =>
      'Não foi possível reenviar o código. Tente novamente.';

  @override
  String get errAuthInvalidCode => 'Código inválido ou expirado.';

  @override
  String get errAuthLoginFailed => 'Não foi possível entrar. Tente novamente.';

  @override
  String get passwordLoginTitle => 'Entrar com email';

  @override
  String get passwordHint => 'Senha';

  @override
  String get forgotPasswordLink => 'Esqueci minha senha';

  @override
  String get forgotPasswordTitle => 'Redefinir senha';

  @override
  String get forgotPasswordEnterCodeDesc =>
      'Digite o código que chegou no seu email e escolha uma nova senha.';

  @override
  String get forgotPasswordEnterEmailDesc =>
      'Informe o email da sua conta. Vamos enviar um código para você criar uma nova senha.';

  @override
  String get forgotPasswordCodeHint => 'Código de 6 dígitos';

  @override
  String get forgotPasswordNewPasswordHint =>
      'Nova senha (mínimo 8 caracteres)';

  @override
  String get forgotPasswordSendCode => 'Enviar código';

  @override
  String get forgotPasswordSavePassword => 'Salvar nova senha';

  @override
  String get forgotPasswordNoCode => 'Não recebi o código / trocar email';

  @override
  String forgotPasswordCodeSentFor(String email) {
    return 'Se houver uma conta com $email, enviamos um código de 6 dígitos. Confira também o spam.';
  }

  @override
  String get appAccessTitle => 'Acessar o app';

  @override
  String get appAccessEmailCodeTitle => 'Código do email';

  @override
  String get appAccessPhoneCodeTitle => 'Código do WhatsApp';

  @override
  String get appAccessConfirmEmailTitle => 'Confirme seu email';

  @override
  String get appAccessPasswordTitle => 'Crie sua senha';

  @override
  String get appAccessSendCodeAction => 'Enviar código';

  @override
  String get appAccessSavePassword => 'Salvar senha e entrar';

  @override
  String get appAccessConfirmCode => 'Confirmar código';

  @override
  String get appAccessStartDesc =>
      'Informe o telefone que você usa no WhatsApp com o PersonalIA e o seu email.';

  @override
  String get appAccessPhoneHint => 'Telefone com DDD';

  @override
  String get appAccessPhoneCodeDesc =>
      'Se você falou com o PersonalIA no WhatsApp nas últimas 24h, o código já deve ter chegado lá. Se não chegou, toque em \"Abrir WhatsApp\" e envie a mensagem pronta — respondemos com o código.';

  @override
  String get appAccessOpenWhatsApp => 'Abrir WhatsApp';

  @override
  String get appAccessConfirmEmailDesc =>
      'Número confirmado ✅ Confira seu email (corrija se precisar) — vamos enviar um código para ele.';

  @override
  String get appAccessPasswordDesc =>
      'Tudo confirmado ✅ Agora é só criar a senha para entrar com email e senha.';

  @override
  String get appAccessRepeatPasswordHint => 'Repita a senha';

  @override
  String get appAccessCodeHint => 'Código de 6 dígitos';

  @override
  String get appAccessFixEmail => 'Email errado? Corrigir';

  @override
  String get appAccessNoEmail => 'Não recebi o email / email errado';

  @override
  String get appAccessRestart => 'Recomeçar';

  @override
  String get appAccessInfoCodeRequested =>
      'Se houver cadastro com esses dados, enviamos um código para o email e/ou WhatsApp cadastrados.';

  @override
  String get appAccessInfoEmailConfirmed =>
      'Email confirmado ✅ Agora confirme seu número pelo WhatsApp.';

  @override
  String appAccessInfoPhoneConfirmed(String email) {
    return 'Número confirmado ✅ Digite o código que enviamos para $email.';
  }

  @override
  String appAccessInfoCodeSentTo(String email) {
    return 'Enviamos um código para $email.';
  }

  @override
  String get errAppAccessPhone => 'Informe o telefone com DDD.';

  @override
  String get errAppAccessEmail => 'Informe um email válido.';

  @override
  String get errAuthCodeLength => 'O código tem 6 dígitos.';

  @override
  String get errAuthPasswordTooShort =>
      'A senha deve ter pelo menos 8 caracteres.';

  @override
  String get errAuthPasswordMismatch => 'As senhas não conferem.';

  @override
  String get errPasswordMismatch => 'As senhas não coincidem.';

  @override
  String get biometricOfferTitle => 'Entrar com biometria?';

  @override
  String get biometricOfferDesc =>
      'Da próxima vez, entre com sua digital ou rosto, sem digitar a senha.';

  @override
  String get biometricEnabled => 'Biometria ativada ✅';

  @override
  String get errBiometricActivateFailed =>
      'Não foi possível ativar a biometria. Tente de novo pelo Menu.';

  @override
  String get biometricToggleTitle => 'Entrar com biometria';

  @override
  String get biometricToggleSubtitle => 'Digital ou rosto em vez da senha';

  @override
  String get errBiometricToggleFailed =>
      'Não foi possível ativar a biometria. Tente novamente.';

  @override
  String get biometricConfirmPrompt =>
      'Confirme para ativar o login por biometria';

  @override
  String get biometricLoginPrompt => 'Entre no PersonalIA';

  @override
  String get menuTitle => 'Menu';

  @override
  String get menuCurrentWorkout => 'Meu plano';

  @override
  String get menuHistory => 'Histórico';

  @override
  String get menuSearchMachine => 'Pesquisar máquina';

  @override
  String get menuUpdateProfile => 'Meu perfil';

  @override
  String get menuTrainingPreferences => 'Preferências de treino';

  @override
  String get menuAppearance => 'Aparência';

  @override
  String get menuLanguage => 'Idioma';

  @override
  String get menuLogout => 'Sair';

  @override
  String get menuDeleteAccount => 'Excluir conta';

  @override
  String get deleteAccountTitle => 'Excluir sua conta?';

  @override
  String get deleteAccountMessage =>
      'Tem certeza? Essa ação é permanente e não pode ser desfeita.\n\nSua conta e seus dados — perfil, anamnese, treinos, histórico e conversas — serão excluídos, e você será desconectado.\n\nSe você assina pela App Store ou Google Play, cancele a assinatura na loja: excluir a conta não interrompe a cobrança.';

  @override
  String get deleteAccountCancel => 'Cancelar';

  @override
  String get deleteAccountConfirm => 'Excluir conta';

  @override
  String get deleteAccountDone => 'Sua conta foi excluída.';

  @override
  String get errDeleteAccount =>
      'Não foi possível excluir sua conta. Tente novamente.';

  @override
  String get appearanceSystem => 'Sistema';

  @override
  String get appearanceLight => 'Claro';

  @override
  String get appearanceDark => 'Escuro';

  @override
  String get errAppearanceSave =>
      'Não foi possível salvar a aparência. Tente novamente.';

  @override
  String get langSystem => 'Sistema';

  @override
  String get langPortuguese => 'Português';

  @override
  String get langEnglish => 'English';

  @override
  String get langSpanish => 'Español';

  @override
  String get errLanguageSave =>
      'Não foi possível salvar o idioma. Tente novamente.';

  @override
  String get onboardingNameTitle => 'Qual é o seu nome completo?';

  @override
  String get onboardingNameHint => 'Nome e sobrenome';

  @override
  String get onboardingGenderTitle => 'Qual o seu gênero?';

  @override
  String get genderMale => 'Masculino';

  @override
  String get genderFemale => 'Feminino';

  @override
  String get onboardingBirthDateTitle => 'Qual a sua data de nascimento?';

  @override
  String get onboardingPickDate => 'Selecionar data';

  @override
  String get onboardingWeightTitle => 'Qual o seu peso? (kg)';

  @override
  String get onboardingWeightHint => 'Ex: 70.5';

  @override
  String get onboardingHeightTitle => 'Qual a sua altura? (cm)';

  @override
  String get onboardingHeightHint => 'Ex: 175';

  @override
  String get onboardingEmailTitle => 'Qual o seu email?';

  @override
  String get onboardingEmailHint => 'seuemail@exemplo.com';

  @override
  String get onboardingConfirmDataTitle => 'Confira seus dados';

  @override
  String get summaryName => 'Nome';

  @override
  String get summaryCpf => 'CPF';

  @override
  String get summaryTerms => 'Termos de uso';

  @override
  String get summaryGender => 'Gênero';

  @override
  String get summaryBirthDate => 'Data de nascimento';

  @override
  String get summaryWeight => 'Peso';

  @override
  String get summaryHeight => 'Altura';

  @override
  String get summaryEmail => 'Email';

  @override
  String get summaryAccepted => 'Aceito';

  @override
  String get summaryNotAccepted => 'Não aceito';

  @override
  String unitKg(String weight) {
    return '$weight kg';
  }

  @override
  String unitCm(String height) {
    return '$height cm';
  }

  @override
  String get disclaimerTitle => 'Antes de continuar';

  @override
  String get disclaimerSubtitle =>
      'Você declara estar apto fisicamente para treinar e aceita nossos termos de uso?';

  @override
  String get disclaimerCheckbox =>
      'Declaro estar apto fisicamente para treinar e aceito os termos de uso.';

  @override
  String get disclaimerReadTerms => 'Ler os termos de uso completos';

  @override
  String get onboardingCreatePasswordTitle => 'Crie uma senha';

  @override
  String get onboardingCreatePasswordSubtitle =>
      'Assim você também pode entrar com email e senha, sem precisar de um novo código toda vez.';

  @override
  String get onboardingPasswordHint => 'Senha (mínimo 8 caracteres)';

  @override
  String get onboardingConfirmPasswordHint => 'Confirmar senha';

  @override
  String get onboardingMainGoalTitle => 'Qual é o seu objetivo principal?';

  @override
  String get goalMassGain => 'Ganho de massa';

  @override
  String get goalWeightLoss => 'Perda de peso';

  @override
  String get goalStrength => 'Força';

  @override
  String get goalConditioning => 'Condicionamento';

  @override
  String get onboardingHealthTitle => 'Saúde e limitações';

  @override
  String get onboardingHasDiseases =>
      'Você possui alguma doença ou condição médica?';

  @override
  String get onboardingDiseasesHint => 'Ex: Hipertensão controlada';

  @override
  String get onboardingHasLimitations => 'Você possui alguma limitação física?';

  @override
  String get onboardingLimitationsHint => 'Ex: Lesão no ombro direito';

  @override
  String get onboardingActivityLevelTitle =>
      'Qual o seu nível de atividade física atual?';

  @override
  String get activitySedentary => 'Sedentário';

  @override
  String get activityLight => 'Leve (1-3 dias/semana)';

  @override
  String get activityModerate => 'Moderado (3-5 dias/semana)';

  @override
  String get activityIntense => 'Intenso (6-7 dias/semana)';

  @override
  String get activityAthlete => 'Atleta ou trabalho físico pesado';

  @override
  String get onboardingConfirmAnamnesisTitle => 'Confira sua anamnese';

  @override
  String get summaryGoal => 'Objetivo';

  @override
  String get summaryDiseases => 'Doenças';

  @override
  String get summaryPhysicalLimitations => 'Limitações físicas';

  @override
  String get summaryActivityLevel => 'Nível de atividade';

  @override
  String get onboardingDurationTitle => 'Duração do treino';

  @override
  String get onboardingDurationSubtitle => 'Entre 30 e 180 minutos.';

  @override
  String get onboardingDurationMin => 'Duração mínima (minutos)';

  @override
  String get onboardingDurationMax => 'Duração máxima (minutos)';

  @override
  String get onboardingTrainingDaysTitle =>
      'Quantos dias por semana você quer treinar?';

  @override
  String get onboardingTrainingDaysSubtitle => 'Entre 1 e 7 dias.';

  @override
  String suffixDays(int count) {
    return '$count dias';
  }

  @override
  String get onboardingGymTimeTitle =>
      'Qual o seu horário preferido de treino?';

  @override
  String get onboardingGymTimeSubtitle =>
      'Opcional — você pode pular esta etapa.';

  @override
  String get onboardingCardioTitle => 'Você quer incluir cardio no seu treino?';

  @override
  String get onboardingCardioInclude => 'Incluir cardio no fim do treino';

  @override
  String get onboardingTrainingFocusTitle => 'Qual o foco do seu treino?';

  @override
  String get focusUpper => 'Membros superiores';

  @override
  String get focusLower => 'Membros inferiores';

  @override
  String get focusFullBody => 'Corpo todo';

  @override
  String get generateWorkoutButton => 'Gerar meu treino';

  @override
  String get generatingWorkoutWait => 'Isso pode levar alguns minutos.';

  @override
  String get generatingWorkoutTimeout =>
      'Isso está demorando mais que o normal.';

  @override
  String get generatingWorkoutTimeoutDesc =>
      'Você pode continuar pelo início — seu treino aparece por lá assim que ficar pronto.';

  @override
  String get generatingWorkoutGoHome => 'Ir para o início';

  @override
  String get thinkingStep0 => 'Analisando seu perfil...';

  @override
  String get thinkingStep1 => 'Pensando no melhor plano...';

  @override
  String get thinkingStep2 => 'Calculando séries e cargas...';

  @override
  String get thinkingStep3 => 'Escolhendo os exercícios certos...';

  @override
  String get thinkingStep4 => 'Ajustando o volume de treino...';

  @override
  String get thinkingStep5 => 'Alinhando com o seu objetivo...';

  @override
  String get thinkingStep6 => 'Finalizando os detalhes...';

  @override
  String get errOnboardingCannotSaveProfile =>
      'Não foi possível salvar seu perfil. Tente novamente.';

  @override
  String get errOnboardingCannotSaveTerms =>
      'Não foi possível aceitar os termos. Tente novamente.';

  @override
  String get errOnboardingCannotSavePassword =>
      'Não foi possível salvar sua senha. Tente novamente.';

  @override
  String get errOnboardingCannotSaveAnamnesis =>
      'Não foi possível salvar sua anamnese. Tente novamente.';

  @override
  String get errOnboardingCannotSavePrefs =>
      'Não foi possível salvar suas preferências. Tente novamente.';

  @override
  String get errOnboardingAnswerDisease =>
      'Responda se você possui alguma doença ou condição médica.';

  @override
  String get errOnboardingDescribeDisease =>
      'Descreva suas doenças ou condições (ou volte e responda Não).';

  @override
  String get errOnboardingAnswerLimitation =>
      'Responda se você possui alguma limitação física.';

  @override
  String get errOnboardingDescribeLimitation =>
      'Descreva suas limitações físicas (ou volte e responda Não).';

  @override
  String get homeAppBarTitle => 'PersonalIA';

  @override
  String get subscriptionFreeTrial => 'Período grátis ativo';

  @override
  String get subscriptionActive => 'Assinatura ativa';

  @override
  String get subscriptionInactive => 'Sem assinatura ativa';

  @override
  String subscriptionValidUntil(String date) {
    return 'Válido até $date';
  }

  @override
  String subscriptionNextCharge(String date) {
    return 'Próxima cobrança em $date';
  }

  @override
  String get subscriptionPaymentPending => 'Pagamento pendente';

  @override
  String subscriptionGraceUntil(String store, String date) {
    return 'A cobrança não foi aprovada. Atualize a forma de pagamento na $store até $date para não perder o acesso.';
  }

  @override
  String get subscriptionRenewalCanceled => 'Renovação cancelada';

  @override
  String subscriptionAccessUntil(String date) {
    return 'Seu acesso continua até $date.';
  }

  @override
  String get subscriptionSignupPrompt =>
      'Escolha seu plano na loja do aparelho.';

  @override
  String get subscriptionButton => 'Assinar';

  @override
  String get dailyTipTitle => 'Dica do dia';

  @override
  String get errLoadWorkout => 'Não foi possível carregar seu treino.';

  @override
  String get noWorkoutIdleTitle => 'Você ainda não tem um treino ativo.';

  @override
  String get noWorkoutGeneratingTitle => 'Gerando seu treino...';

  @override
  String get noWorkoutGeneratingSubtitle =>
      'Isso pode levar alguns minutos. Ele aparece aqui assim que ficar pronto.';

  @override
  String get noWorkoutFailedTitle => 'Não conseguimos gerar seu treino agora.';

  @override
  String get noWorkoutFailedSubtitle =>
      'Nossa IA teve um problema ao montar o plano. Tente de novo em instantes.';

  @override
  String get noWorkoutTimedOutTitle =>
      'Seu treino está demorando mais que o normal.';

  @override
  String get noWorkoutTimedOutSubtitle =>
      'Ele aparece aqui assim que ficar pronto.';

  @override
  String get btnSendingRequest => 'Enviando pedido...';

  @override
  String get btnGenerating => 'Gerando...';

  @override
  String get btnRetry => 'Tentar novamente';

  @override
  String get btnCheckAgain => 'Verificar novamente';

  @override
  String get errCannotStartGeneration =>
      'Não foi possível iniciar a geração. Tente novamente.';

  @override
  String get workoutDoneToday => 'Treino concluído hoje! ✅';

  @override
  String get workoutInProgress => 'Treino em andamento';

  @override
  String get workoutStart => 'Começar treino';

  @override
  String get workoutStatusInProgress => '● Em andamento';

  @override
  String workoutExerciseCount(int count, int total) {
    return '$count/$total exercícios';
  }

  @override
  String get workoutRestDay => 'Hoje é dia de descanso. 😴';

  @override
  String get btnTrainAgain => 'Treinar novamente';

  @override
  String get btnContinueWorkout => 'Continuar treino';

  @override
  String get btnSwitchWorkout => 'Trocar treino';

  @override
  String get chooseWorkoutDayTitle => 'Qual treino você quer fazer hoje?';

  @override
  String exercisesCount(int n) {
    return '$n exercícios';
  }

  @override
  String get errLoadTodayWorkout =>
      'Não foi possível carregar o treino de hoje.';

  @override
  String get progressWeight => 'Peso';

  @override
  String get progressHeight => 'Altura';

  @override
  String get updateMeasuresTitle => 'Atualizar medidas';

  @override
  String get weightLabel => 'Peso (kg)';

  @override
  String get heightLabel => 'Altura (cm)';

  @override
  String get weightHint => 'ex: 85.5';

  @override
  String get heightHint => 'ex: 175';

  @override
  String get errSaveMeasures =>
      'Não foi possível salvar as medidas. Tente novamente.';

  @override
  String get errLoadProgress => 'Não foi possível carregar sua evolução.';

  @override
  String get subscriptionAlreadyActive => 'Sua assinatura já está ativa ✅';

  @override
  String get errOpenPaymentPage =>
      'Não foi possível abrir a página de pagamento.';

  @override
  String get errGeneratePayment =>
      'Não foi possível gerar o pagamento. Tente novamente.';

  @override
  String get subscriptionRequiredTitle => 'Assinatura necessária';

  @override
  String get subscriptionRequiredDesc =>
      'Para gerar seu treino, você precisa de uma assinatura ativa.';

  @override
  String get btnNotNow => 'Agora não';

  @override
  String get todayWorkoutTitle => 'Treino de Hoje';

  @override
  String get todayNoExercises => 'Nenhum exercício encontrado para hoje.';

  @override
  String showCompleted(int n) {
    return 'Mostrar concluídos ($n)';
  }

  @override
  String hideCompleted(int n) {
    return 'Ocultar concluídos ($n)';
  }

  @override
  String exerciseSwapped(String name) {
    return 'Trocado: $name';
  }

  @override
  String get exerciseCompleted => 'Concluído';

  @override
  String get exerciseRunning => 'Em execução';

  @override
  String exerciseSetsProgress(int done, int total) {
    return '$done/$total séries';
  }

  @override
  String get statGoal => 'Meta';

  @override
  String get statTime => 'Tempo';

  @override
  String get statLastTime => 'Último tempo';

  @override
  String get statSets => 'Séries';

  @override
  String get statReps => 'Repetições';

  @override
  String get statRest => 'Descanso';

  @override
  String get statLastWeight => 'Último peso';

  @override
  String get statLastObs => 'Última obs.';

  @override
  String get btnVideos => 'Vídeos';

  @override
  String get btnSwap => 'Trocar';

  @override
  String get btnFinishWorkout => 'Finalizar treino';

  @override
  String get finishWorkoutTitle => 'Finalizar treino?';

  @override
  String get finishWorkoutConfirmMsg =>
      'Ainda há exercícios não concluídos. Deseja finalizar assim mesmo?';

  @override
  String get btnYesFinish => 'Sim, finalizar';

  @override
  String get exerciseInProgressTitle => 'Exercício em andamento';

  @override
  String exerciseInProgressMsg(String current, String next) {
    return '\"$current\" ainda está em andamento.\n\nDeseja abandoná-lo e iniciar \"$next\"?';
  }

  @override
  String get btnYesSwap => 'Sim, trocar';

  @override
  String get makePermanentTitle => 'Tornar troca permanente?';

  @override
  String makePermanentMsg(String original, String replacement) {
    return 'Deseja substituir \"$original\" por \"$replacement\" no seu plano de treino?';
  }

  @override
  String get btnThisTimeOnly => 'Só desta vez';

  @override
  String get btnYesChangePlan => 'Sim, alterar plano';

  @override
  String get errChangePlan =>
      'Não foi possível alterar o plano. Tente novamente.';

  @override
  String get workoutFinishedTitle => 'Treino finalizado! 🎉';

  @override
  String workoutSummaryLabel(String dayName) {
    return '📊 Resumo — $dayName';
  }

  @override
  String get statDuration => '⏱️ Duração';

  @override
  String get statExercisesCompleted => '🏆 Exercícios';

  @override
  String get statVolume => '⚖️ Volume';

  @override
  String get moodQuestion => 'Como você se sentiu?';

  @override
  String get moodExhausted => 'Exausto';

  @override
  String get moodOk => 'Mais ou menos';

  @override
  String get moodGood => 'Bom / Rendimento ok';

  @override
  String get moodExcellent => 'Excelente / Superei limites!';

  @override
  String get moodCustomLabel => 'Outro emoji ou sentimento';

  @override
  String get moodCustomHelper => 'Ex: 🥵 Destruído!';

  @override
  String get btnGenerateCard => 'Gerar card do treino';

  @override
  String get btnFinishWithoutCard => 'Finalizar sem card';

  @override
  String get currentWorkoutTitle => 'Meu plano';

  @override
  String get currentWorkoutNoWorkout => 'Nenhum treino ativo.';

  @override
  String get currentWorkoutPlanLabel => 'Seu plano';

  @override
  String currentWorkoutDaysExercises(int days, int exercises) {
    return '$days dias de treino · $exercises exercícios';
  }

  @override
  String get errLoadCurrentWorkout => 'Não foi possível carregar seu treino.';

  @override
  String get dayRecovery => 'Dia de recuperação';

  @override
  String exercisesCountLabel(int n) {
    return '$n exercícios';
  }

  @override
  String exercisesCountWithCardio(int n) {
    return '$n exercícios · com cardio';
  }

  @override
  String get swapExerciseTitle => 'Trocar Exercício';

  @override
  String swapExerciseSearching(String name) {
    return 'Buscando alternativas para\n$name...';
  }

  @override
  String get swapExerciseError =>
      'Não foi possível buscar alternativas.\nTente novamente mais tarde.';

  @override
  String get swapExerciseRetry => 'Tentar novamente';

  @override
  String get swapNoAlternatives =>
      'Nenhuma alternativa encontrada para este exercício.';

  @override
  String swapAltSeries(String n) {
    return '$n séries';
  }

  @override
  String get lastWorkoutTitle => 'Histórico';

  @override
  String get reportsTitle => 'Relatórios';

  @override
  String get reportsYourReports => 'Seus relatórios';

  @override
  String get reportLoadEvolution => 'Evolução de cargas';

  @override
  String get reportLoadEvolutionDesc =>
      'Quanto suas cargas subiram em cada exercício';

  @override
  String get reportBody => 'Medidas corporais';

  @override
  String get reportBodyDesc => 'Peso, IMC e histórico de pesagens';

  @override
  String get reportVolume => 'Volume de treino';

  @override
  String get reportVolumeDesc => 'Volume estimado de cada treino';

  @override
  String get reportFrequency => 'Frequência';

  @override
  String get reportFrequencyDesc => 'Calendário do mês e treinos por semana';

  @override
  String get reportPlanPdf => 'Plano de treino (PDF)';

  @override
  String get reportPlanPdfDesc => 'Todos os dias e exercícios do seu plano';

  @override
  String get errLoadWeeklySummary =>
      'Não foi possível carregar o resumo da semana.';

  @override
  String get weeklySummaryTitle => 'Resumo da semana';

  @override
  String get statWorkouts => 'Treinos';

  @override
  String get statTonnage => 'Tonelagem';

  @override
  String tonnageEvolutionUp(String pct) {
    return '+$pct% de tonelagem vs. semana passada';
  }

  @override
  String tonnageEvolutionDown(String pct) {
    return '$pct% de tonelagem vs. semana passada';
  }

  @override
  String get assistantCameraError =>
      'Não foi possível acessar a câmera/galeria. Verifique as permissões.';

  @override
  String get assistantTakePhoto => 'Tirar foto do aparelho';

  @override
  String get assistantChooseGallery => 'Escolher da galeria';

  @override
  String get assistantTitle => 'Tire suas dúvidas';

  @override
  String get assistantSearchMachine => 'Pesquisar máquina';

  @override
  String get assistantPhotoTooltip => 'Enviar foto de aparelho';

  @override
  String get assistantSendTooltip => 'Enviar';

  @override
  String get assistantInputHint => 'Escreva sua dúvida...';

  @override
  String get assistantVideoBtn => 'Ver vídeos de execução';

  @override
  String get assistantWelcome =>
      'Oi! 👋 Sou o assistente do PersonalIA. Pergunte sobre treino, exercícios, alimentação ou recuperação — ou mande a foto de um aparelho da academia que eu te digo qual exercício fazer nele. 📸';

  @override
  String get editProfileTitle => 'Atualizar meu perfil';

  @override
  String get editTrainingPrefsTitle => 'Preferências de Treino';

  @override
  String get errLoadProfile => 'Não foi possível carregar seu perfil.';

  @override
  String get errLoadPrefs => 'Não foi possível carregar suas preferências.';

  @override
  String get profileFieldName => 'Nome';

  @override
  String get profileFieldGender => 'Gênero';

  @override
  String get profileFieldBirthDate => 'Data de nascimento';

  @override
  String get profileFieldWeight => 'Peso (kg)';

  @override
  String get profileFieldHeight => 'Altura (cm)';

  @override
  String get profileFieldCpf => 'CPF (opcional)';

  @override
  String get profileFieldPhone => 'Telefone';

  @override
  String get profileFieldEmail => 'Email';

  @override
  String get profileGenderMale => 'Masculino';

  @override
  String get profileGenderFemale => 'Feminino';

  @override
  String get profileSelectDate => 'Selecionar data';

  @override
  String get profilePhoneHelper =>
      'É o seu número do WhatsApp — identifica sua conta.';

  @override
  String get profileEmailHelper =>
      'O email é o seu login e não pode ser alterado aqui.';

  @override
  String get profileSaved => 'Perfil atualizado ✅';

  @override
  String get errSaveProfile => 'Não foi possível salvar. Tente novamente.';

  @override
  String get errProfileName => 'Informe seu nome.';

  @override
  String get errProfileGender => 'Selecione o gênero.';

  @override
  String get errProfileBirthDate => 'Informe sua data de nascimento.';

  @override
  String get errProfileWeight => 'Informe seu peso em kg.';

  @override
  String get errProfileHeight => 'Informe sua altura em cm.';

  @override
  String get errProfileCpf => 'O CPF tem 11 dígitos.';

  @override
  String get errProfileCpfInvalid =>
      'CPF inválido. Confira os números digitados.';

  @override
  String get prefsFieldMinDuration => 'Duração mínima';

  @override
  String get prefsFieldMaxDuration => 'Duração máxima';

  @override
  String get prefsFieldDaysPerWeek => 'Dias por semana';

  @override
  String get prefsFieldFocus => 'Foco do treino';

  @override
  String get prefsFieldCardio => 'Cardio';

  @override
  String get prefsFieldGymTime => 'Horário preferido';

  @override
  String get prefsSaved => 'Preferências salvas ✅';

  @override
  String get errSavePrefs =>
      'Não foi possível salvar as preferências. Tente novamente.';

  @override
  String get errOnboardingDurationRange =>
      'A duração máxima deve ser maior ou igual à mínima.';

  @override
  String get errOnboardingChooseFocus => 'Escolha o foco do treino.';

  @override
  String get errOnboardingGymTime =>
      'Horário inválido. Use HH:MM (ex.: 18:30).';

  @override
  String get restStatSeries => 'Séries';

  @override
  String get restStatReps => 'Repetições';

  @override
  String get restStatRest => 'Descanso';

  @override
  String get restStatLastWeight => 'Último peso';

  @override
  String get restStatLastObs => 'Última obs.';

  @override
  String get restBtnVideos => 'Vídeos';

  @override
  String get restBtnSwap => 'Trocar';

  @override
  String get restFinishedTitle => 'Descanso finalizado!';

  @override
  String get restInterExerciseMsg =>
      'Ótimo trabalho! Pronto para o próximo exercício.';

  @override
  String get restBtnNextExercise => 'Próximo exercício';

  @override
  String get restSetFinishedMsg => 'Hora da próxima série!';

  @override
  String get restBtnLetsGo => 'Vamos lá!';

  @override
  String get restTimerDone => 'Pronto!';

  @override
  String get restBtnReset => 'Reiniciar';

  @override
  String get restBtnStartInterExercise => 'Iniciar descanso entre exercícios';

  @override
  String get restBtnConfirmLastSet => 'Confirmar última série';

  @override
  String get restBtnStartRest => 'Iniciar descanso';

  @override
  String get restExerciseDone => 'Exercício concluído!';

  @override
  String get restWeightLabel => 'Peso utilizado (kg)';

  @override
  String get restObservationLabel => 'Observação (opcional)';

  @override
  String get restWeightHint => 'Digite o peso para finalizar';

  @override
  String get restBtnFinishExercise => 'Finalizar exercício';

  @override
  String restLoadSuggestion(String weight) {
    return '🎯 Meta de hoje: $weight kg';
  }

  @override
  String get restLoadSuggestionUse => 'Usar este peso';

  @override
  String restLoadSuggestionSemantics(String weight) {
    return 'Usar peso sugerido, $weight quilos';
  }

  @override
  String get prCelebrationTitle => '🏆 Novo recorde!';

  @override
  String prCelebrationBody(String exercise, String weight, String delta) {
    return '$exercise · $weight kg (+$delta)';
  }

  @override
  String prCelebrationSemantics(String exercise, String weight, String delta) {
    return 'Novo recorde em $exercise: $weight quilos, $delta quilos acima do anterior';
  }

  @override
  String get prCelebrationDismiss => 'Fechar aviso de recorde';

  @override
  String prSummaryTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '🏆 $count recordes neste treino',
      one: '🏆 1 recorde neste treino',
    );
    return '$_temp0';
  }

  @override
  String prSummaryItem(String exercise, String weight, String delta) {
    return '$exercise · $weight kg (+$delta)';
  }

  @override
  String get restCardioLastTime => 'Último tempo';

  @override
  String get restCardioRunning => 'Em execução';

  @override
  String get restCardioTapToStart => 'Toque para iniciar';

  @override
  String get restCardioPaused => 'Pausado';

  @override
  String get restCardioDone => 'Concluído! ✅';

  @override
  String get restCardioGoalReached => 'Meta atingida! 🎉';

  @override
  String get restBtnFinishCardio => 'Finalizar cardio';

  @override
  String get restBtnCardioDone => 'Cardio concluído!';

  @override
  String get historyEmpty => 'Você ainda não finalizou nenhum treino.';

  @override
  String get errLoadHistory => 'Não foi possível carregar o histórico.';

  @override
  String get historyToday => 'Hoje';

  @override
  String get daySummaryExercises => 'exercícios';

  @override
  String get daySummarySeries => 'séries';

  @override
  String get daySummaryCardio => 'cardio';

  @override
  String get dayHintTapForVideos =>
      'Toque em um exercício para ver vídeos de execução.';

  @override
  String get dayRecoveryMsg => 'Dia de recuperação — sem exercícios.';

  @override
  String get cardTitle => 'Card do treino';

  @override
  String get cardBtnRemovePhoto => 'Remover foto';

  @override
  String get cardBtnAddPhoto => 'Adicionar foto';

  @override
  String get cardBtnChangePhoto => 'Trocar foto';

  @override
  String get cardBtnGenerating => 'Gerando...';

  @override
  String get cardBtnShare => 'Compartilhar';

  @override
  String cardShareText(String dayName) {
    return 'Treino $dayName concluído! 💪 #PersonaliA';
  }

  @override
  String get cardStatExercises => 'Exercícios';

  @override
  String get navHome => 'Início';

  @override
  String get navReports => 'Relatórios';

  @override
  String get navReferral => 'Indicar';

  @override
  String get navMenu => 'Menu';

  @override
  String get navAssistantTooltip => 'Tirar dúvidas';

  @override
  String get referralTitle => 'Indicar Amigo';

  @override
  String get referralNotEligible =>
      'Você precisa de uma assinatura ativa pra indicar amigos.';

  @override
  String get referralYourCoupon => 'Seu cupom';

  @override
  String get referralShareLink => 'Compartilhar link';

  @override
  String get errLoadReferral => 'Não foi possível carregar.';

  @override
  String get storeUnavailable =>
      'A loja não está disponível. Tente novamente mais tarde.';

  @override
  String get storeVerificationFailed =>
      'Não foi possível confirmar a compra. Tente restaurar com a conta que fez a assinatura.';

  @override
  String get storeAlreadyActive =>
      'Você já tem uma assinatura ativa. Aguarde seu término para mudar de canal.';

  @override
  String get storePurchaseConfirmed =>
      'Assinatura confirmada! Seu acesso foi atualizado.';

  @override
  String get storeRestore => 'Restaurar compras';

  @override
  String get storeManage => 'Gerenciar assinatura na loja';

  @override
  String storePricePerMonth(String price) {
    return '$price/mês';
  }

  @override
  String storePricePerYear(String price) {
    return '$price/ano';
  }

  @override
  String get storeTerms => 'Termos de uso';

  @override
  String get storePrivacy => 'Política de privacidade';

  @override
  String get restStatusRest => 'Descanso';

  @override
  String get restStatusPaused => 'Descanso pausado';

  @override
  String get restNextSet => 'Próxima série';

  @override
  String get restBetweenSets => 'Descanso entre séries';

  @override
  String get restEndRest => 'Encerrar descanso';

  @override
  String restNextNamed(String name) {
    return 'Próximo: $name';
  }

  @override
  String restActiveRecord(String name) {
    return 'Em andamento: $name. O registro deste exercício continua abaixo.';
  }

  @override
  String get restPause => 'Pausar';

  @override
  String get restResume => 'Continuar';

  @override
  String get workoutSavedLocally =>
      'Treino salvo no aparelho. O envio será tentado novamente quando houver conexão.';

  @override
  String get cancelWorkoutLabel => 'Cancelar treino';

  @override
  String get cancelWorkoutMessage =>
      'Cancelar este treino? Todo o progresso desta sessão será removido, inclusive os registros já enviados.';

  @override
  String get cancelCompletedExerciseLabel => 'Cancelar exercício';

  @override
  String get cancelCompletedExerciseMessage =>
      'Remover o registro deste exercício concluído? Você poderá executá-lo novamente.';

  @override
  String get editExerciseLabel => 'Editar';

  @override
  String get workoutFeedbackLabel => 'Comentário sobre o treino (opcional)';

  @override
  String get onboardingProfileFormTitle => 'Complete seu cadastro';

  @override
  String get onboardingProfileFormSubtitle =>
      'Estes dados são necessários para finalizar seu cadastro e gerar seu treino.';

  @override
  String get onboardingProfileFormError =>
      'Confira os campos destacados para continuar.';

  @override
  String get loginCreateAccount => 'Criar conta';

  @override
  String get onboardingBackToLogin => 'Voltar para o login';

  @override
  String get onboardingBodyFormTitle => 'Dados para seu treino';

  @override
  String onboardingProfileProgress(int step) {
    return 'Etapa $step de 2';
  }

  @override
  String get execBtnAnalyze => 'Analisar';

  @override
  String get execTitle => 'Análise de execução';

  @override
  String get execConsentTitle => 'Antes de gravar';

  @override
  String get execConsentBody =>
      'O vídeo da sua série fica só no seu celular e é apagado em 7 dias. Para gerar o comentário, enviamos apenas o resultado medido e alguns quadros da gravação para análise por IA — eles não ficam guardados.';

  @override
  String get execConsentAccept => 'Entendi, continuar';

  @override
  String get execFramingHint =>
      'Apoie o celular de lado para você, a uns 2–3 m, com o corpo inteiro aparecendo.';

  @override
  String get execFramingOk => 'Enquadramento ok! Pode gravar.';

  @override
  String get execFramingBad => 'Ainda não vejo seu corpo inteiro de lado.';

  @override
  String get execFramingHintFront =>
      'Apoie o celular de frente para você, a uns 2–3 m, com o corpo inteiro aparecendo.';

  @override
  String get execFramingBadFront =>
      'Ainda não vejo seu corpo inteiro de frente.';

  @override
  String get execStart => 'Gravar série';

  @override
  String get execStop => 'Parar';

  @override
  String execCountdown(int seconds) {
    return 'Começando em $seconds…';
  }

  @override
  String get execRecording => 'Gravando — faça sua série';

  @override
  String execLiveReps(int count) {
    return '$count reps';
  }

  @override
  String get execAnalyzing => 'Analisando sua execução…';

  @override
  String get execNoRepsTitle => 'Não consegui contar repetições';

  @override
  String get execNoRepsBody =>
      'Grave na posição indicada, com o corpo inteiro no quadro, fazendo o movimento completo.';

  @override
  String get execTryAgain => 'Gravar de novo';

  @override
  String execScore(int score) {
    return 'Nota $score';
  }

  @override
  String execRepsCount(int count) {
    return '$count repetições';
  }

  @override
  String get execAiLoading => 'Seu personal virtual está revendo os quadros…';

  @override
  String get execAiUnavailable =>
      'Não consegui o comentário da IA agora — veja abaixo os pontos medidos.';

  @override
  String get execIssuesTitle => 'Pontos a corrigir';

  @override
  String get execNoIssues => 'Nenhum problema medido. Mandou bem! 💪';

  @override
  String get execSee => 'Ver';

  @override
  String execRepsList(String reps) {
    return 'Reps $reps';
  }

  @override
  String execMeasured(String measured, String target) {
    return 'Medido: $measured · alvo $target';
  }

  @override
  String execUnclear(String reps) {
    return 'Não consegui ver bem as reps $reps. Filme com o corpo todo no quadro, na posição indicada.';
  }

  @override
  String execFatigue(int pct, int rep) {
    return 'A amplitude caiu $pct% a partir da rep $rep — sinal de cansaço.';
  }

  @override
  String get execIssueDepth => 'Profundidade';

  @override
  String get execIssueTrunkLean => 'Tronco inclinado';

  @override
  String get execIssueHeelLift => 'Calcanhar saindo do chão';

  @override
  String get execIssueTempo => 'Descida rápida';

  @override
  String get execExtraIssue => 'Observado pela IA';

  @override
  String get execCameraError =>
      'Não foi possível abrir a câmera. Verifique a permissão de câmera do app.';

  @override
  String get execSwitchCamera => 'Trocar câmera';

  @override
  String get commonLoading => 'Carregando';

  @override
  String get reportPdfGenerating => 'Gerando PDF...';

  @override
  String get reportPdfError => 'Não foi possível gerar o PDF. Tente novamente.';

  @override
  String get reportPdfDownload => 'Baixar PDF';

  @override
  String get reportLoadError =>
      'Não foi possível carregar o relatório. Puxe para tentar de novo.';

  @override
  String get reportEmptyDefault => 'Ainda não há dados para este relatório.';

  @override
  String get reportSummary => 'Resumo';

  @override
  String get reportLoadEmpty =>
      'Registre a carga dos exercícios durante os treinos para acompanhar sua evolução aqui.';

  @override
  String get reportStatExercises => 'Exercícios';

  @override
  String get reportStatImproved => 'Com evolução';

  @override
  String get reportStatEntries => 'Registros';

  @override
  String reportLoadExerciseDetail(
    String first,
    String last,
    String best,
    int count,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registros',
      one: '1 registro',
    );
    return '$first → $last · melhor $best · $_temp0';
  }

  @override
  String get reportBodyToday => 'Hoje';

  @override
  String get reportBodyWeight => 'Peso';

  @override
  String get reportBodyHeight => 'Altura';

  @override
  String get reportBodyBmi => 'IMC';

  @override
  String reportBodyBmiCategory(String category) {
    return 'IMC: $category';
  }

  @override
  String get reportBodyWeightEvolution => 'Evolução do peso';

  @override
  String reportBodyWeightLost(String amount) {
    return '📉 $amount kg a menos desde a primeira pesagem';
  }

  @override
  String reportBodyWeightGained(String amount) {
    return '📈 $amount kg a mais desde a primeira pesagem';
  }

  @override
  String get reportBodyWeightStable => 'Peso estável desde a primeira pesagem';

  @override
  String get reportBodyChartHint =>
      'Com duas pesagens ou mais, o gráfico da sua evolução aparece aqui.';

  @override
  String get reportBodyHistory => 'Histórico de pesagens';

  @override
  String get reportVolumeEmpty =>
      'Registre as cargas durante os treinos para ver a tonelagem levantada em cada sessão.';

  @override
  String get reportVolumeTonnage => 'Tonelagem';

  @override
  String get reportVolumeTonnageDesc =>
      'Carga × séries × repetições de cada treino';

  @override
  String get reportVolumeTotal => 'Total';

  @override
  String get reportVolumeAverage => 'Média/treino';

  @override
  String get reportVolumeBest => 'Melhor treino';

  @override
  String get reportVolumePerWorkout => 'Por treino';

  @override
  String reportVolumeLastN(int count) {
    return 'Últimos $count treinos';
  }

  @override
  String get reportVolumeWorkouts => 'Treinos';

  @override
  String get reportVolumeWorkoutFallback => 'Treino';

  @override
  String reportVolumeSessionDetail(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercícios',
      one: '1 exercício',
    );
    return '$date · $_temp0';
  }

  @override
  String get reportFreqDaysTrained => 'Dias treinados';

  @override
  String get reportFreqLastMonth => 'Mês passado';

  @override
  String get reportFreqAvgWeek => 'Média/semana';

  @override
  String get reportFreqSamePace => '💪 Mesmo ritmo que no mês passado';

  @override
  String reportFreqMoreDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias a mais',
      one: '1 dia a mais',
    );
    return '💪 $_temp0 que no mês passado';
  }

  @override
  String reportFreqFewerDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias a menos',
      one: '1 dia a menos',
    );
    return '$_temp0 que no mês passado — bora recuperar!';
  }

  @override
  String get reportFreqPerWeek => 'Treinos por semana';

  @override
  String get reportFreqLast8Weeks => 'Últimas 8 semanas';

  @override
  String reportCalendarDayTrained(int day) {
    return 'Dia $day, treinou';
  }

  @override
  String reportCalendarDayRest(int day) {
    return 'Dia $day';
  }

  @override
  String videoSheetTitle(String exercise) {
    return 'Vídeos — $exercise';
  }

  @override
  String get videoSheetEmpty => 'Nenhum vídeo encontrado.';

  @override
  String get videoSheetError => 'Não foi possível buscar vídeos.';

  @override
  String get videoSheetFallbackTitle => 'Vídeo';

  @override
  String get restAlarmTitle => '⏱️ Descanso encerrado!';

  @override
  String restAlarmBody(String exercise) {
    return 'Hora da próxima série de $exercise 💪';
  }

  @override
  String get restAlarmChannelName => 'Fim do descanso';

  @override
  String get restAlarmChannelDesc =>
      'Avisa quando o descanso entre as séries termina';

  @override
  String get passwordShow => 'Mostrar senha';

  @override
  String get passwordHide => 'Ocultar senha';

  @override
  String get commonIncrease => 'Aumentar';

  @override
  String get commonDecrease => 'Diminuir';

  @override
  String get commonPlay => 'Reproduzir';

  @override
  String get commonPause => 'Pausar';

  @override
  String get execVideoTimeline =>
      'Linha do tempo do vídeo. Toque para pular para um momento.';

  @override
  String get updateRequiredTitle => 'Atualize o PersonaliA';

  @override
  String get updateRequiredBody =>
      'Esta versão não é mais suportada. Atualize na loja para continuar treinando — seus dados estão salvos.';

  @override
  String get updateRecommendedTitle => 'Nova versão disponível';

  @override
  String get updateRecommendedBody =>
      'Atualize para ter as últimas melhorias e correções.';

  @override
  String get updateNow => 'Atualizar';

  @override
  String get updateLater => 'Agora não';

  @override
  String get offlineBanner =>
      'Você está offline. O treino continua e sincroniza quando a conexão voltar.';

  @override
  String get liveActivityHintMessage =>
      'Ative as Atividades ao Vivo para ver o cronômetro na tela de bloqueio e na Dynamic Island.';

  @override
  String get liveActivityHintDismiss => 'Não mostrar de novo';

  @override
  String planProgressCompletion(int percent) {
    return '$percent% do plano concluído';
  }

  @override
  String get planProgressAdherence => 'Assiduidade';

  @override
  String planProgressExpected(int expected) {
    String _temp0 = intl.Intl.pluralLogic(
      expected,
      locale: localeName,
      other: '$expected treinos esperados até hoje',
      one: '1 treino esperado até hoje',
    );
    return '$_temp0';
  }

  @override
  String get planProgressNotStarted =>
      'O ciclo começa no seu primeiro treino concluído.';

  @override
  String planProgressDaysRemaining(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Faltam $days dias para concluir o ciclo',
      one: 'Falta 1 dia para concluir o ciclo',
    );
    return '$_temp0';
  }

  @override
  String get planProgressRenewed =>
      'Assinatura renovada: você já pode gerar um novo plano.';

  @override
  String planProgressGenerationsLeft(int remaining, int limit) {
    return '$remaining de $limit gerações disponíveis este mês';
  }

  @override
  String get newPlanButton => 'Gerar novo plano';

  @override
  String get newPlanGenerating => 'Gerando seu novo plano…';

  @override
  String get newPlanFailed =>
      'Não foi possível gerar o novo plano. Seu plano atual foi mantido.';

  @override
  String get newPlanConfirmTitle => 'Gerar novo plano?';

  @override
  String get newPlanConfirmBody =>
      'Seu plano atual será substituído e a contagem de treinos do ciclo recomeça do zero.';

  @override
  String get newPlanConfirmAction => 'Gerar';

  @override
  String get newPlanLimitReached =>
      'Você atingiu o limite de 3 planos gerados este mês.';

  @override
  String get newPlanLocked =>
      'Seu plano está em andamento. Um novo plano é liberado ao concluir o ciclo de 3 meses ou ao renovar a assinatura.';

  @override
  String get errLoadPlanProgress =>
      'Não foi possível carregar o progresso do plano.';

  @override
  String tonnageEvolutionSamePeriodUp(String pct) {
    return '+$pct% de tonelagem vs. o mesmo período da semana passada';
  }

  @override
  String tonnageEvolutionSamePeriodDown(String pct) {
    return '$pct% de tonelagem vs. o mesmo período da semana passada';
  }

  @override
  String homeGreeting(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'morning': 'Bom dia',
      'afternoon': 'Boa tarde',
      'other': 'Boa noite',
    });
    return '$_temp0';
  }

  @override
  String homeGreetingWithName(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get homeTodayOverline => 'Treino de hoje';

  @override
  String get homeViewPlan => 'Ver plano';

  @override
  String homeExercisesDone(int done, int total) {
    return '$done de $total exercícios feitos';
  }

  @override
  String get homeDoneChip => 'Treino feito';

  @override
  String get homeDoneMessage => 'Bom trabalho. Agora é hora de recuperar.';

  @override
  String get homeRestOverline => 'Hoje é descanso';

  @override
  String get homeRestTitle => 'Dia de descanso';

  @override
  String homeRestMessage(String next) {
    return 'Descansar também faz parte do treino. Amanhã: $next.';
  }

  @override
  String get homeRestMessageNoNext => 'Descansar também faz parte do treino.';

  @override
  String get homeRestTrainAnyway => 'Treinar mesmo assim';

  @override
  String get homeWeekTitle => 'Sua semana';

  @override
  String homeWeekCount(int done, int goal) {
    return '$done de $goal treinos';
  }

  @override
  String homeWeekPlanWeek(int week, int total) {
    return 'Semana $week de $total do seu plano';
  }

  @override
  String get homeWeekPlanNotStarted => 'Seu plano começa no primeiro treino';

  @override
  String get homeWeekPlanDone => 'Plano concluído';

  @override
  String homeWeekSemantics(int done, int goal) {
    return 'Sua semana: $done de $goal treinos. Toque para ver a frequência.';
  }

  @override
  String homeWeekDayDone(String weekday) {
    return '$weekday: treino feito';
  }

  @override
  String homeWeekDayPending(String weekday) {
    return '$weekday: sem treino';
  }

  @override
  String homeWeekDayMissed(String weekday) {
    return '$weekday: faltou ao treino';
  }

  @override
  String homeWeekDayRest(String weekday) {
    return '$weekday: dia de descanso';
  }

  @override
  String homeWeekDayToday(String day) {
    return '$day, hoje';
  }

  @override
  String get homeTipReadMore => 'Ler mais';

  @override
  String get homeTipReadLess => 'Ler menos';

  @override
  String get homeCycleDoneOverline => 'Ciclo concluído';

  @override
  String homeCycleDoneTitle(int weeks) {
    return 'Você completou as $weeks semanas!';
  }

  @override
  String get homeCycleDoneBody =>
      'Gere um plano novo para continuar evoluindo.';

  @override
  String get homeLockedTitle => 'Assine para liberar seus treinos';

  @override
  String get homeLockedBody =>
      'Seu plano continua salvo. Assine e volte a treinar com ele.';

  @override
  String get homeLockedOverline => 'Assinatura';

  @override
  String get homeErrorHint => 'Confira sua conexão e tente de novo.';

  @override
  String get homeLoadingSemantics => 'Carregando seu treino';

  @override
  String subscriptionTrialEndsSoon(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Seu período grátis termina em $days dias',
      one: 'Seu período grátis termina amanhã',
    );
    return '$_temp0';
  }

  @override
  String get subscriptionTrialEndsToday => 'Seu período grátis termina hoje';

  @override
  String get subscriptionTrialEndsSoonBody =>
      'Assine para não perder seu plano.';

  @override
  String get planMenuTooltip => 'Mais opções do plano';

  @override
  String get planMenuRegenerate => 'Gerar outro plano';

  @override
  String get planMenuDownloadPdf => 'Baixar plano em PDF';

  @override
  String get newPlanLockedShort =>
      'Liberado ao concluir o ciclo ou renovar a assinatura';

  @override
  String planProgressWeek(int week, int total) {
    return 'Semana $week de $total';
  }

  @override
  String planProgressCount(int done, int total) {
    return '$done de $total treinos';
  }

  @override
  String planAdherenceLevel(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'good': 'Ótima',
      'ok': 'Regular',
      'other': 'Baixa',
    });
    return '$_temp0';
  }

  @override
  String planAdherenceSummary(String label, int pct, String level) {
    return '$label: $pct% · $level';
  }

  @override
  String get newPlanGeneratingHint =>
      'Pode levar alguns minutos. Avisamos quando ficar pronto.';

  @override
  String get weeklyCompareNotYet =>
      'A comparação com a semana passada aparece a partir do 2º treino.';

  @override
  String weeklyWorkoutsValue(int done, int total) {
    return '$done de $total';
  }

  @override
  String reportBodyUpdatedAt(String date) {
    return 'Atualizado em $date';
  }

  @override
  String get reportBodyEmptyHint =>
      'Adicione seu peso e altura para acompanhar sua evolução.';

  @override
  String get measuresPurposeNote =>
      'Usamos suas medidas só para ajustar seu treino e seus relatórios.';

  @override
  String get measuresUpdateButton => 'Atualizar medidas';

  @override
  String get menuSectionTraining => 'Treino';

  @override
  String get menuSectionAccount => 'Conta';

  @override
  String get menuReplayTour => 'Ver tutorial de novo';

  @override
  String get tourNextButton => 'Próximo';

  @override
  String get tourDoneButton => 'Concluir';

  @override
  String get tourSkipButton => 'Pular';

  @override
  String tourStepCounter(int current, int total) {
    return '$current de $total';
  }

  @override
  String get tourHomeTitle => 'Início';

  @override
  String get tourHomeBody =>
      'Seu treino do dia e o progresso da semana ficam aqui.';

  @override
  String get tourReportsTitle => 'Relatórios';

  @override
  String get tourReportsBody =>
      'Acompanhe sua evolução: frequência, cargas, volume e medidas do corpo.';

  @override
  String get tourMenuTitle => 'Menu';

  @override
  String get tourMenuBody =>
      'Histórico, preferências, perfil, assinatura, aparência e idioma ficam aqui.';

  @override
  String get tourAssistantTitle => 'Assistente';

  @override
  String get tourAssistantBody =>
      'Tire dúvidas sobre exercícios e aparelhos quando quiser. Também dá para enviar a foto de uma máquina.';

  @override
  String get menuReplayWorkoutTour => 'Tutorial do treino';

  @override
  String get tourHelpTooltip => 'Ver tutorial';

  @override
  String get workoutTourExecuteTitle => 'Executar o exercício';

  @override
  String get workoutTourExecuteBody =>
      'Toque no exercício para abrir a execução: séries, timer e peso.';

  @override
  String get workoutTourSwapTitle => 'Trocar o exercício';

  @override
  String get workoutTourSwapBody =>
      'Sem o aparelho ou prefere outro? Troque por uma alternativa.';

  @override
  String get executionTourSetsTitle => 'Séries';

  @override
  String get executionTourSetsBody =>
      'Cada série aparece aqui. Marque cada uma quando terminar.';

  @override
  String get executionTourTimerTitle => 'Timer de descanso';

  @override
  String get executionTourTimerBody =>
      'Toque para iniciar ou pausar o descanso entre as séries.';

  @override
  String get executionTourWeightTitle => 'Peso usado';

  @override
  String get executionTourWeightBody =>
      'Digite a carga desta série. Ela aparece como referência no próximo treino.';

  @override
  String get menuReplayExecutionTour => 'Tutorial da execução';

  @override
  String get tutorialExecutionTitle => 'Tutorial da execução';

  @override
  String get tutorialExecutionNotice =>
      'Este é um exemplo para aprender a usar a tela. Nada é salvo.';

  @override
  String get tutorialSampleExercise => 'Supino reto (exemplo)';

  @override
  String get menuSectionApp => 'Aplicativo';

  @override
  String get menuSubscription => 'Assinatura';

  @override
  String menuSubscriptionActive(String date) {
    return 'Ativa · renova em $date';
  }

  @override
  String get menuSubscriptionActiveNoDate => 'Ativa';

  @override
  String menuSubscriptionTrial(String date) {
    return 'Período grátis · até $date';
  }

  @override
  String menuSubscriptionPending(String date) {
    return 'Pagamento pendente · atualize até $date';
  }

  @override
  String menuSubscriptionCanceled(String date) {
    return 'Renovação cancelada · acesso até $date';
  }

  @override
  String get menuSubscriptionInactive => 'Sem assinatura ativa';

  @override
  String get onboardingAgeBlockedTitle =>
      'O PersonaliA não está disponível para a sua idade';

  @override
  String get onboardingAgeBlockedBody =>
      'Por isso, não podemos continuar seu cadastro. Ao sair, apagamos a conta que você acabou de criar e os dados que você informou.';

  @override
  String get onboardingAgeBlockedExit => 'Sair';

  @override
  String get onboardingAgeBlockedExiting => 'Saindo…';

  @override
  String get onboardingAgeBlockedDone => 'Sua conta foi apagada.';

  @override
  String get onboardingGuardianConsent =>
      'Sou menor de 18 anos e meus pais ou responsáveis sabem que uso o PersonaliA. Vou treinar com acompanhamento de um profissional na academia.';

  @override
  String get onboardingGuardianConsentAnnounce =>
      'Nova confirmação necessária para menores de 18 anos.';

  @override
  String get onboardingGuardianConsentRequired =>
      'Marque a confirmação dos seus responsáveis para continuar.';

  @override
  String get healthRedFlagNotice =>
      'O PersonaliA não substitui avaliação médica. Se você está grávida, tem problema no coração, fez cirurgia recente ou sente dor forte, fale com um profissional de saúde antes de treinar.';

  @override
  String get editProfileBirthDateInvalid =>
      'Essa data de nascimento não pode ser usada. Confira e tente de novo.';

  @override
  String get paywallTitle => 'Seu personal com IA, todo dia na academia';

  @override
  String paywallPlanSummary(String days, String focus, String minutes) {
    return 'Tudo pronto para montar seu plano: ${days}x/semana · $focus · $minutes min';
  }

  @override
  String get paywallBenefitPlan => 'Plano de 12 semanas feito para você';

  @override
  String get paywallBenefitCamera => 'Análise da sua execução pela câmera';

  @override
  String get paywallBenefitAssistant => 'Assistente e leitor de aparelhos';

  @override
  String get paywallBenefitReports => 'Relatórios da sua evolução';

  @override
  String get paywallPlanMonthly => 'Mensal';

  @override
  String get paywallPlanYearly => 'Anual';

  @override
  String paywallPriceMonthly(String price) {
    return '$price/mês';
  }

  @override
  String paywallPriceYearly(String price) {
    return '$price/ano';
  }

  @override
  String paywallYearlyPerMonth(String price) {
    return '≈ $price/mês';
  }

  @override
  String paywallYearlySave(String percent) {
    return 'Economize $percent%';
  }

  @override
  String paywallPlanSemantics(
    String plan,
    String price,
    String perMonth,
    String save,
  ) {
    return '$plan, $price$perMonth$save';
  }

  @override
  String get paywallCtaTrial => 'Começar 7 dias grátis';

  @override
  String paywallCtaMonthly(String price) {
    return 'Assinar por $price/mês';
  }

  @override
  String paywallCtaYearly(String price) {
    return 'Assinar por $price/ano';
  }

  @override
  String paywallTrialToday(String zero) {
    return 'Hoje: $zero';
  }

  @override
  String paywallTrialThenMonthly(String date, String price) {
    return 'A partir de $date: $price/mês';
  }

  @override
  String paywallTrialThenYearly(String date, String price) {
    return 'A partir de $date: $price/ano';
  }

  @override
  String paywallTrialCompactMonthly(String zero, String price) {
    return 'Hoje: $zero · depois $price/mês';
  }

  @override
  String paywallTrialCompactYearly(String zero, String price) {
    return 'Hoje: $zero · depois $price/ano';
  }

  @override
  String get paywallRenewalNoticeIos =>
      'Renova automaticamente. Cancele até 24 horas antes do fim do período em Ajustes > Assinaturas.';

  @override
  String get paywallRenewalNoticeAndroid =>
      'Renova automaticamente. Cancele quando quiser no Google Play > Assinaturas.';

  @override
  String get paywallLoading => 'Carregando planos';

  @override
  String get paywallLoadError => 'Não conseguimos carregar os planos agora.';

  @override
  String get paywallOffline =>
      'Você está sem internet. Conecte-se para ver os planos.';

  @override
  String get paywallVerifying => 'Confirmando sua assinatura…';

  @override
  String get paywallVerifyDelayedTitle => 'Ainda não conseguimos confirmar.';

  @override
  String get paywallVerifyDelayedBody =>
      'Sua compra está registrada na loja. Tente de novo em instantes.';

  @override
  String get paywallVerifyRetry => 'Tentar de novo';

  @override
  String get paywallPendingTitle => 'Aguardando aprovação';

  @override
  String get paywallPendingBody =>
      'Assim que a compra for aprovada, liberamos seu treino. Você não precisa comprar de novo.';

  @override
  String get paywallPendingOk => 'Entendi';

  @override
  String get paywallRestoreNone =>
      'Nenhuma assinatura encontrada nesta conta da loja.';

  @override
  String get paywallClose => 'Fechar planos';

  @override
  String get homeNeverSubscribedTitle =>
      'Seu treino personalizado está a um passo';

  @override
  String get homeNeverSubscribedBody =>
      'Escolha um plano e montamos seu treino na hora.';

  @override
  String get homeNeverSubscribedCta => 'Ver planos';

  @override
  String get homePendingTitle => 'Aguardando aprovação da compra';

  @override
  String get homePendingBody => 'Assim que for aprovada, liberamos seu treino.';

  @override
  String get homePendingCheck => 'Verificar agora';

  @override
  String get homePendingStill => 'A compra ainda está aguardando aprovação.';

  @override
  String subscriptionTrialRenewsOn(String date) {
    return 'Sua assinatura começa em $date';
  }

  @override
  String subscriptionTrialRenewsBody(String store) {
    return 'Você pode cancelar quando quiser na $store.';
  }

  @override
  String menuSubscriptionStoreTrial(String date) {
    return 'Período grátis · cobrança a partir de $date';
  }

  @override
  String get menuSubscriptionPurchasePending => 'Aguardando aprovação';
}
