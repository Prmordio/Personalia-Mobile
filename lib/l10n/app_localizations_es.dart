// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'PersonalIA';

  @override
  String get continuar => 'Continuar';

  @override
  String get confirmar => 'Confirmar';

  @override
  String get pular => 'Omitir';

  @override
  String get cancelar => 'Cancelar';

  @override
  String get salvar => 'Guardar';

  @override
  String get sim => 'Sí';

  @override
  String get nao => 'No';

  @override
  String get entrar => 'Iniciar sesión';

  @override
  String get ativar => 'Activar';

  @override
  String get agoraNao => 'Ahora no';

  @override
  String get voltar => 'Volver';

  @override
  String get genericError => 'No se pudo completar. Inténtalo de nuevo.';

  @override
  String get welcomeBiometricButton => 'Iniciar sesión con biometría';

  @override
  String get welcomeEmailButton => 'Iniciar sesión con email y contraseña';

  @override
  String get welcomeWhatsAppButton => 'Ya uso PersonalIA en WhatsApp';

  @override
  String get welcomeNewUserButton => 'Aún no uso PersonalIA — crear perfil';

  @override
  String get errAuthBiometricExpired =>
      'Tu biometría venció o fue desactivada. Ingresa con email y contraseña.';

  @override
  String get errAuthBiometricFailed =>
      'No se pudo iniciar sesión ahora. Inténtalo de nuevo.';

  @override
  String get loginCreateProfileTitle => 'Crear perfil';

  @override
  String get loginSyncTitle => 'Sincronizar cuenta';

  @override
  String get loginCreateProfileDesc =>
      'Ingresa tu teléfono con código de país y área para crear tu perfil y recibir un código de acceso.';

  @override
  String get signupTitle => 'Crear cuenta';

  @override
  String get signupEmailDesc =>
      'Ingresa tu email. Te enviaremos un código de 6 dígitos para confirmar que es tuyo.';

  @override
  String get signupPasswordDesc =>
      'Email confirmado ✅ Ahora crea tu contraseña — entrarás a la app con email y contraseña.';

  @override
  String get signupPhoneOptionalHint =>
      'Teléfono con código de área (opcional)';

  @override
  String get signupPhoneOptionalHelp =>
      'Opcional. Lo confirmaremos por SMS — solo para contactarte, no para entrar a la app.';

  @override
  String get signupCreateAccount => 'Crear cuenta';

  @override
  String get signupGoToLogin => 'Ya tengo cuenta — entrar';

  @override
  String get signupPhoneCodeDesc =>
      'Ingresa el código que enviamos por SMS para confirmar tu teléfono.';

  @override
  String signupPhoneCodeSentTo(String phone) {
    return 'Enviamos un código por SMS a $phone. Ingrésalo para confirmar tu teléfono.';
  }

  @override
  String get signupPhoneSkip => 'Omitir por ahora';

  @override
  String get errSignupPhoneInvalid =>
      'Teléfono inválido. Ingresa código de área + número.';

  @override
  String get signupLinkAccountDesc =>
      'Email confirmado ✅ Encontramos tu cuenta de WhatsApp con este email. Crea tu contraseña y confirma tu teléfono de WhatsApp para traer tu historial de entrenamientos.';

  @override
  String get signupLinkPhoneHint =>
      'Teléfono de tu WhatsApp, con código de área';

  @override
  String get signupLinkPhoneHelp =>
      'Confirmaremos por SMS que el número es tuyo.';

  @override
  String get errSignupPhoneRequired =>
      'Ingresa el teléfono de tu WhatsApp para continuar.';

  @override
  String get errSignupPhoneUnavailable =>
      'Vincular tu cuenta de WhatsApp necesita un código por SMS, que no está disponible ahora. Inténtalo más tarde.';

  @override
  String get loginSyncDesc =>
      'Ingresa el teléfono de tu cuenta PersonalIA en WhatsApp para recibir un código de acceso.';

  @override
  String get loginHowToReceive => '¿Cómo quieres recibir el código?';

  @override
  String loginReceiveVia(String channel) {
    return 'Recibir por $channel';
  }

  @override
  String get loginEnterCode => 'Ingresa el código';

  @override
  String loginCodeSentVia(String channel) {
    return 'Enviamos un código de 6 dígitos por $channel.';
  }

  @override
  String get loginResendCode => 'Reenviar código';

  @override
  String get loginUseOtherPhone => 'Usar otro número';

  @override
  String get errAuthCannotVerifyPhone => 'No se pudo verificar este número.';

  @override
  String get errAuthCannotSendCode =>
      'No se pudo enviar el código. Inténtalo de nuevo.';

  @override
  String get infoAuthCodeResent => 'Código reenviado.';

  @override
  String get errAuthCannotResendCode =>
      'No se pudo reenviar el código. Inténtalo de nuevo.';

  @override
  String get errAuthInvalidCode => 'Código inválido o expirado.';

  @override
  String get errAuthLoginFailed =>
      'No se pudo iniciar sesión. Inténtalo de nuevo.';

  @override
  String get passwordLoginTitle => 'Iniciar sesión con email';

  @override
  String get passwordHint => 'Contraseña';

  @override
  String get forgotPasswordLink => 'Olvidé mi contraseña';

  @override
  String get forgotPasswordTitle => 'Restablecer contraseña';

  @override
  String get forgotPasswordEnterCodeDesc =>
      'Ingresa el código que llegó a tu email y elige una nueva contraseña.';

  @override
  String get forgotPasswordEnterEmailDesc =>
      'Ingresa el email de tu cuenta. Te enviaremos un código para crear una nueva contraseña.';

  @override
  String get forgotPasswordCodeHint => 'Código de 6 dígitos';

  @override
  String get forgotPasswordNewPasswordHint =>
      'Nueva contraseña (mínimo 8 caracteres)';

  @override
  String get forgotPasswordSendCode => 'Enviar código';

  @override
  String get forgotPasswordSavePassword => 'Guardar nueva contraseña';

  @override
  String get forgotPasswordNoCode => 'No recibí el código / cambiar email';

  @override
  String forgotPasswordCodeSentFor(String email) {
    return 'Si existe una cuenta con $email, enviamos un código de 6 dígitos. Revisa también el spam.';
  }

  @override
  String get appAccessTitle => 'Acceder a la app';

  @override
  String get appAccessEmailCodeTitle => 'Código del email';

  @override
  String get appAccessPhoneCodeTitle => 'Código de WhatsApp';

  @override
  String get appAccessConfirmEmailTitle => 'Confirma tu email';

  @override
  String get appAccessPasswordTitle => 'Crea tu contraseña';

  @override
  String get appAccessSendCodeAction => 'Enviar código';

  @override
  String get appAccessSavePassword => 'Guardar contraseña e iniciar sesión';

  @override
  String get appAccessConfirmCode => 'Confirmar código';

  @override
  String get appAccessStartDesc =>
      'Ingresa el teléfono que usas en WhatsApp con PersonalIA y tu email.';

  @override
  String get appAccessPhoneHint => 'Teléfono con código de área';

  @override
  String get appAccessPhoneCodeDesc =>
      'Si hablaste con PersonalIA en WhatsApp en las últimas 24h, el código ya debería estar ahí. Si no llegó, toca \"Abrir WhatsApp\" y envía el mensaje listo — respondemos con el código.';

  @override
  String get appAccessOpenWhatsApp => 'Abrir WhatsApp';

  @override
  String get appAccessConfirmEmailDesc =>
      'Número confirmado ✅ Revisa tu email (corrígelo si es necesario) — te enviaremos un código.';

  @override
  String get appAccessPasswordDesc =>
      'Todo confirmado ✅ Ahora solo crea la contraseña para iniciar sesión con email y contraseña.';

  @override
  String get appAccessRepeatPasswordHint => 'Repetir contraseña';

  @override
  String get appAccessCodeHint => 'Código de 6 dígitos';

  @override
  String get appAccessFixEmail => '¿Email incorrecto? Corregir';

  @override
  String get appAccessNoEmail => 'No recibí el email / email incorrecto';

  @override
  String get appAccessRestart => 'Volver a empezar';

  @override
  String get appAccessInfoCodeRequested =>
      'Si existe una cuenta con estos datos, enviamos un código al email y/o WhatsApp registrados.';

  @override
  String get appAccessInfoEmailConfirmed =>
      'Email confirmado ✅ Ahora confirma tu número por WhatsApp.';

  @override
  String appAccessInfoPhoneConfirmed(String email) {
    return 'Número confirmado ✅ Ingresa el código que enviamos a $email.';
  }

  @override
  String appAccessInfoCodeSentTo(String email) {
    return 'Enviamos un código a $email.';
  }

  @override
  String get errAppAccessPhone => 'Ingresa tu teléfono con código de área.';

  @override
  String get errAppAccessEmail => 'Ingresa un email válido.';

  @override
  String get errAuthCodeLength => 'El código tiene 6 dígitos.';

  @override
  String get errAuthPasswordTooShort =>
      'La contraseña debe tener al menos 8 caracteres.';

  @override
  String get errAuthPasswordMismatch => 'Las contraseñas no coinciden.';

  @override
  String get errPasswordMismatch => 'Las contraseñas no coinciden.';

  @override
  String get biometricOfferTitle => '¿Iniciar sesión con biometría?';

  @override
  String get biometricOfferDesc =>
      'La próxima vez, ingresa con tu huella o rostro, sin escribir la contraseña.';

  @override
  String get biometricEnabled => 'Biometría activada ✅';

  @override
  String get errBiometricActivateFailed =>
      'No se pudo activar la biometría. Inténtalo de nuevo desde el Menú.';

  @override
  String get biometricToggleTitle => 'Iniciar sesión con biometría';

  @override
  String get biometricToggleSubtitle => 'Huella o rostro en vez de contraseña';

  @override
  String get errBiometricToggleFailed =>
      'No se pudo activar la biometría. Inténtalo de nuevo.';

  @override
  String get biometricConfirmPrompt =>
      'Confirma para activar el inicio de sesión biométrico';

  @override
  String get biometricLoginPrompt => 'Ingresa a PersonalIA';

  @override
  String get menuTitle => 'Menú';

  @override
  String get menuCurrentWorkout => 'Mi plan';

  @override
  String get menuHistory => 'Historial';

  @override
  String get menuSearchMachine => 'Buscar máquina';

  @override
  String get menuUpdateProfile => 'Mi perfil';

  @override
  String get menuTrainingPreferences => 'Preferencias de entrenamiento';

  @override
  String get menuAppearance => 'Apariencia';

  @override
  String get menuLanguage => 'Idioma';

  @override
  String get menuLogout => 'Cerrar sesión';

  @override
  String get menuDeleteAccount => 'Eliminar cuenta';

  @override
  String get deleteAccountTitle => '¿Eliminar tu cuenta?';

  @override
  String get deleteAccountMessage =>
      '¿Estás seguro? Esta acción es permanente y no se puede deshacer.\n\nTu cuenta y tus datos — perfil, anamnesis, entrenamientos, historial y conversaciones — serán eliminados y se cerrará tu sesión.\n\nSi te suscribes a través de la App Store o Google Play, cancela la suscripción en la tienda: eliminar la cuenta no detiene el cobro.';

  @override
  String get deleteAccountCancel => 'Cancelar';

  @override
  String get deleteAccountConfirm => 'Eliminar cuenta';

  @override
  String get deleteAccountDone => 'Tu cuenta fue eliminada.';

  @override
  String get errDeleteAccount =>
      'No pudimos eliminar tu cuenta. Inténtalo de nuevo.';

  @override
  String get appearanceSystem => 'Sistema';

  @override
  String get appearanceLight => 'Claro';

  @override
  String get appearanceDark => 'Oscuro';

  @override
  String get errAppearanceSave =>
      'No se pudo guardar la apariencia. Inténtalo de nuevo.';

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
      'No se pudo guardar el idioma. Inténtalo de nuevo.';

  @override
  String get onboardingNameTitle => '¿Cuál es tu nombre completo?';

  @override
  String get onboardingNameHint => 'Nombre y apellido';

  @override
  String get onboardingGenderTitle => '¿Cuál es tu género?';

  @override
  String get genderMale => 'Masculino';

  @override
  String get genderFemale => 'Femenino';

  @override
  String get onboardingBirthDateTitle => '¿Cuál es tu fecha de nacimiento?';

  @override
  String get onboardingPickDate => 'Seleccionar fecha';

  @override
  String get onboardingWeightTitle => '¿Cuál es tu peso? (kg)';

  @override
  String get onboardingWeightHint => 'Ej.: 70.5';

  @override
  String get onboardingHeightTitle => '¿Cuál es tu altura? (cm)';

  @override
  String get onboardingHeightHint => 'Ej.: 175';

  @override
  String get onboardingEmailTitle => '¿Cuál es tu email?';

  @override
  String get onboardingEmailHint => 'tuemail@ejemplo.com';

  @override
  String get onboardingConfirmDataTitle => 'Revisa tus datos';

  @override
  String get summaryName => 'Nombre';

  @override
  String get summaryCpf => 'CPF';

  @override
  String get summaryTerms => 'Términos de uso';

  @override
  String get summaryGender => 'Género';

  @override
  String get summaryBirthDate => 'Fecha de nacimiento';

  @override
  String get summaryWeight => 'Peso';

  @override
  String get summaryHeight => 'Altura';

  @override
  String get summaryEmail => 'Email';

  @override
  String get summaryAccepted => 'Aceptado';

  @override
  String get summaryNotAccepted => 'No aceptado';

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
      '¿Declaras estar físicamente apto para entrenar y aceptas nuestros términos de uso?';

  @override
  String get disclaimerCheckbox =>
      'Declaro estar físicamente apto para entrenar y acepto los términos de uso.';

  @override
  String get disclaimerReadTerms => 'Leer los términos de uso completos';

  @override
  String get onboardingCreatePasswordTitle => 'Crea una contraseña';

  @override
  String get onboardingCreatePasswordSubtitle =>
      'Así también puedes iniciar sesión con email y contraseña, sin necesitar un nuevo código cada vez.';

  @override
  String get onboardingPasswordHint => 'Contraseña (mínimo 8 caracteres)';

  @override
  String get onboardingConfirmPasswordHint => 'Confirmar contraseña';

  @override
  String get onboardingMainGoalTitle => '¿Cuál es tu objetivo principal?';

  @override
  String get goalMassGain => 'Ganancia muscular';

  @override
  String get goalWeightLoss => 'Pérdida de peso';

  @override
  String get goalStrength => 'Fuerza';

  @override
  String get goalConditioning => 'Acondicionamiento';

  @override
  String get onboardingHealthTitle => 'Salud y limitaciones';

  @override
  String get onboardingHasDiseases =>
      '¿Tienes alguna enfermedad o condición médica?';

  @override
  String get onboardingDiseasesHint => 'Ej.: Hipertensión controlada';

  @override
  String get onboardingHasLimitations => '¿Tienes alguna limitación física?';

  @override
  String get onboardingLimitationsHint => 'Ej.: Lesión en el hombro derecho';

  @override
  String get onboardingActivityLevelTitle =>
      '¿Cuál es tu nivel actual de actividad física?';

  @override
  String get activitySedentary => 'Sedentario';

  @override
  String get activityLight => 'Leve (1-3 días/semana)';

  @override
  String get activityModerate => 'Moderado (3-5 días/semana)';

  @override
  String get activityIntense => 'Intenso (6-7 días/semana)';

  @override
  String get activityAthlete => 'Atleta o trabajo físico pesado';

  @override
  String get onboardingConfirmAnamnesisTitle => 'Revisa tu anamnesis';

  @override
  String get summaryGoal => 'Objetivo';

  @override
  String get summaryDiseases => 'Enfermedades';

  @override
  String get summaryPhysicalLimitations => 'Limitaciones físicas';

  @override
  String get summaryActivityLevel => 'Nivel de actividad';

  @override
  String get onboardingDurationTitle => 'Duración del entrenamiento';

  @override
  String get onboardingDurationSubtitle => 'Entre 30 y 180 minutos.';

  @override
  String get onboardingDurationMin => 'Duración mínima (minutos)';

  @override
  String get onboardingDurationMax => 'Duración máxima (minutos)';

  @override
  String get onboardingTrainingDaysTitle =>
      '¿Cuántos días a la semana quieres entrenar?';

  @override
  String get onboardingTrainingDaysSubtitle => 'Entre 1 y 7 días.';

  @override
  String suffixDays(int count) {
    return '$count días';
  }

  @override
  String get onboardingGymTimeTitle =>
      '¿Cuál es tu horario preferido de entrenamiento?';

  @override
  String get onboardingGymTimeSubtitle => 'Opcional — puedes omitir este paso.';

  @override
  String get onboardingCardioTitle =>
      '¿Quieres incluir cardio en tu entrenamiento?';

  @override
  String get onboardingCardioInclude =>
      'Incluir cardio al final del entrenamiento';

  @override
  String get onboardingTrainingFocusTitle =>
      '¿Cuál es el enfoque de tu entrenamiento?';

  @override
  String get focusUpper => 'Tren superior';

  @override
  String get focusLower => 'Tren inferior';

  @override
  String get focusFullBody => 'Cuerpo completo';

  @override
  String get generateWorkoutButton => 'Generar mi entrenamiento';

  @override
  String get generatingWorkoutWait => 'Esto puede tardar unos minutos.';

  @override
  String get generatingWorkoutTimeout => 'Esto está tardando más de lo normal.';

  @override
  String get generatingWorkoutTimeoutDesc =>
      'Puedes ir al inicio — tu entrenamiento aparecerá allí cuando esté listo.';

  @override
  String get generatingWorkoutGoHome => 'Ir al inicio';

  @override
  String get thinkingStep0 => 'Analizando tu perfil...';

  @override
  String get thinkingStep1 => 'Pensando en el mejor plan...';

  @override
  String get thinkingStep2 => 'Calculando series y cargas...';

  @override
  String get thinkingStep3 => 'Eligiendo los ejercicios correctos...';

  @override
  String get thinkingStep4 => 'Ajustando el volumen de entrenamiento...';

  @override
  String get thinkingStep5 => 'Alineando con tu objetivo...';

  @override
  String get thinkingStep6 => 'Finalizando los detalles...';

  @override
  String get errOnboardingCannotSaveProfile =>
      'No se pudo guardar tu perfil. Inténtalo de nuevo.';

  @override
  String get errOnboardingCannotSaveTerms =>
      'No se pudieron aceptar los términos. Inténtalo de nuevo.';

  @override
  String get errOnboardingCannotSavePassword =>
      'No se pudo guardar tu contraseña. Inténtalo de nuevo.';

  @override
  String get errOnboardingCannotSaveAnamnesis =>
      'No se pudo guardar tu anamnesis. Inténtalo de nuevo.';

  @override
  String get errOnboardingCannotSavePrefs =>
      'No se pudieron guardar tus preferencias. Inténtalo de nuevo.';

  @override
  String get errOnboardingAnswerDisease =>
      'Responde si tienes alguna enfermedad o condición médica.';

  @override
  String get errOnboardingDescribeDisease =>
      'Describe tus enfermedades o condiciones (o vuelve y responde No).';

  @override
  String get errOnboardingAnswerLimitation =>
      'Responde si tienes alguna limitación física.';

  @override
  String get errOnboardingDescribeLimitation =>
      'Describe tus limitaciones físicas (o vuelve y responde No).';

  @override
  String get homeAppBarTitle => 'PersonalIA';

  @override
  String get subscriptionFreeTrial => 'Período de prueba activo';

  @override
  String get subscriptionActive => 'Suscripción activa';

  @override
  String get subscriptionInactive => 'Sin suscripción activa';

  @override
  String subscriptionValidUntil(String date) {
    return 'Válido hasta $date';
  }

  @override
  String subscriptionNextCharge(String date) {
    return 'Próximo cobro el $date';
  }

  @override
  String get subscriptionPaymentPending => 'Pago pendiente';

  @override
  String subscriptionGraceUntil(String store, String date) {
    return 'El cobro no fue aprobado. Actualiza tu método de pago en $store antes del $date para no perder el acceso.';
  }

  @override
  String get subscriptionRenewalCanceled => 'Renovación cancelada';

  @override
  String subscriptionAccessUntil(String date) {
    return 'Tu acceso sigue hasta el $date.';
  }

  @override
  String get subscriptionSignupPrompt =>
      'Elige tu plan en la tienda de tu dispositivo.';

  @override
  String get subscriptionButton => 'Suscribirse';

  @override
  String get dailyTipTitle => 'Consejo del día';

  @override
  String get errLoadWorkout => 'No se pudo cargar tu entrenamiento.';

  @override
  String get noWorkoutIdleTitle => 'Aún no tienes un entrenamiento activo.';

  @override
  String get noWorkoutGeneratingTitle => 'Generando tu entrenamiento...';

  @override
  String get noWorkoutGeneratingSubtitle =>
      'Esto puede tardar unos minutos. Aparecerá aquí cuando esté listo.';

  @override
  String get noWorkoutFailedTitle =>
      'No pudimos generar tu entrenamiento ahora.';

  @override
  String get noWorkoutFailedSubtitle =>
      'Nuestra IA tuvo un problema al armar el plan. Inténtalo de nuevo en unos instantes.';

  @override
  String get noWorkoutTimedOutTitle =>
      'Tu entrenamiento está tardando más de lo normal.';

  @override
  String get noWorkoutTimedOutSubtitle => 'Aparecerá aquí cuando esté listo.';

  @override
  String get btnSendingRequest => 'Enviando solicitud...';

  @override
  String get btnGenerating => 'Generando...';

  @override
  String get btnRetry => 'Intentar de nuevo';

  @override
  String get btnCheckAgain => 'Verificar de nuevo';

  @override
  String get errCannotStartGeneration =>
      'No se pudo iniciar la generación. Inténtalo de nuevo.';

  @override
  String get workoutDoneToday => '¡Entrenamiento completado hoy! ✅';

  @override
  String get workoutInProgress => 'Entrenamiento en curso';

  @override
  String get workoutStart => 'Empezar entrenamiento';

  @override
  String get workoutStatusInProgress => '● En curso';

  @override
  String workoutExerciseCount(int count, int total) {
    return '$count/$total ejercicios';
  }

  @override
  String get workoutRestDay => 'Hoy es día de descanso. 😴';

  @override
  String get btnTrainAgain => 'Entrenar de nuevo';

  @override
  String get btnContinueWorkout => 'Continuar entrenamiento';

  @override
  String get btnSwitchWorkout => 'Cambiar entrenamiento';

  @override
  String get chooseWorkoutDayTitle => '¿Qué entrenamiento quieres hacer hoy?';

  @override
  String exercisesCount(int n) {
    return '$n ejercicios';
  }

  @override
  String get errLoadTodayWorkout =>
      'No se pudo cargar el entrenamiento de hoy.';

  @override
  String get progressWeight => 'Peso';

  @override
  String get progressHeight => 'Altura';

  @override
  String get updateMeasuresTitle => 'Actualizar medidas';

  @override
  String get weightLabel => 'Peso (kg)';

  @override
  String get heightLabel => 'Altura (cm)';

  @override
  String get weightHint => 'ej.: 85.5';

  @override
  String get heightHint => 'ej.: 175';

  @override
  String get errSaveMeasures =>
      'No se pudieron guardar las medidas. Inténtalo de nuevo.';

  @override
  String get errLoadProgress => 'No se pudo cargar tu evolución.';

  @override
  String get subscriptionAlreadyActive => 'Tu suscripción ya está activa ✅';

  @override
  String get errOpenPaymentPage => 'No se pudo abrir la página de pago.';

  @override
  String get errGeneratePayment =>
      'No se pudo generar el pago. Inténtalo de nuevo.';

  @override
  String get subscriptionRequiredTitle => 'Suscripción requerida';

  @override
  String get subscriptionRequiredDesc =>
      'Necesitas una suscripción activa para generar tu entrenamiento.';

  @override
  String get btnNotNow => 'Ahora no';

  @override
  String get todayWorkoutTitle => 'Entrenamiento de Hoy';

  @override
  String get todayNoExercises => 'No se encontraron ejercicios para hoy.';

  @override
  String showCompleted(int n) {
    return 'Mostrar completados ($n)';
  }

  @override
  String hideCompleted(int n) {
    return 'Ocultar completados ($n)';
  }

  @override
  String exerciseSwapped(String name) {
    return 'Cambiado: $name';
  }

  @override
  String get exerciseCompleted => 'Completado';

  @override
  String get exerciseRunning => 'En ejecución';

  @override
  String exerciseSetsProgress(int done, int total) {
    return '$done/$total series';
  }

  @override
  String get statGoal => 'Meta';

  @override
  String get statTime => 'Tiempo';

  @override
  String get statLastTime => 'Último tiempo';

  @override
  String get statSets => 'Series';

  @override
  String get statReps => 'Repeticiones';

  @override
  String get statRest => 'Descanso';

  @override
  String get statLastWeight => 'Último peso';

  @override
  String get statLastObs => 'Última obs.';

  @override
  String get btnVideos => 'Videos';

  @override
  String get btnSwap => 'Cambiar';

  @override
  String get btnFinishWorkout => 'Finalizar entrenamiento';

  @override
  String get finishWorkoutTitle => '¿Finalizar entrenamiento?';

  @override
  String get finishWorkoutConfirmMsg =>
      'Todavía hay ejercicios sin completar. ¿Deseas finalizar de todas formas?';

  @override
  String get btnYesFinish => 'Sí, finalizar';

  @override
  String get exerciseInProgressTitle => 'Ejercicio en curso';

  @override
  String exerciseInProgressMsg(String current, String next) {
    return '\"$current\" todavía está en curso.\n\n¿Deseas abandonarlo e iniciar \"$next\"?';
  }

  @override
  String get btnYesSwap => 'Sí, cambiar';

  @override
  String get makePermanentTitle => '¿Hacer el cambio permanente?';

  @override
  String makePermanentMsg(String original, String replacement) {
    return '¿Deseas reemplazar \"$original\" por \"$replacement\" en tu plan de entrenamiento?';
  }

  @override
  String get btnThisTimeOnly => 'Solo esta vez';

  @override
  String get btnYesChangePlan => 'Sí, cambiar plan';

  @override
  String get errChangePlan => 'No se pudo cambiar el plan. Inténtalo de nuevo.';

  @override
  String get workoutFinishedTitle => '¡Entrenamiento finalizado! 🎉';

  @override
  String workoutSummaryLabel(String dayName) {
    return '📊 Resumen — $dayName';
  }

  @override
  String get statDuration => '⏱️ Duración';

  @override
  String get statExercisesCompleted => '🏆 Ejercicios';

  @override
  String get statVolume => '⚖️ Volumen';

  @override
  String get moodQuestion => '¿Cómo te sentiste?';

  @override
  String get moodExhausted => 'Agotado';

  @override
  String get moodOk => 'Más o menos';

  @override
  String get moodGood => 'Bien / Rendimiento ok';

  @override
  String get moodExcellent => '¡Excelente / Superé mis límites!';

  @override
  String get moodCustomLabel => 'Otro emoji o sentimiento';

  @override
  String get moodCustomHelper => 'Ej.: 🥵 ¡Destruido!';

  @override
  String get btnGenerateCard => 'Generar tarjeta del entrenamiento';

  @override
  String get btnFinishWithoutCard => 'Finalizar sin tarjeta';

  @override
  String get currentWorkoutTitle => 'Mi plan';

  @override
  String get currentWorkoutNoWorkout => 'Ningún entrenamiento activo.';

  @override
  String get currentWorkoutPlanLabel => 'Tu plan';

  @override
  String currentWorkoutDaysExercises(int days, int exercises) {
    return '$days días de entrenamiento · $exercises ejercicios';
  }

  @override
  String get errLoadCurrentWorkout => 'No se pudo cargar tu entrenamiento.';

  @override
  String get dayRecovery => 'Día de recuperación';

  @override
  String exercisesCountLabel(int n) {
    return '$n ejercicios';
  }

  @override
  String exercisesCountWithCardio(int n) {
    return '$n ejercicios · con cardio';
  }

  @override
  String get swapExerciseTitle => 'Cambiar Ejercicio';

  @override
  String swapExerciseSearching(String name) {
    return 'Buscando alternativas para\n$name...';
  }

  @override
  String get swapExerciseError =>
      'No se pudieron buscar alternativas.\nInténtalo más tarde.';

  @override
  String get swapExerciseRetry => 'Intentar de nuevo';

  @override
  String get swapNoAlternatives =>
      'No se encontraron alternativas para este ejercicio.';

  @override
  String swapAltSeries(String n) {
    return '$n series';
  }

  @override
  String get lastWorkoutTitle => 'Historial';

  @override
  String get reportsTitle => 'Informes';

  @override
  String get reportsYourReports => 'Tus informes';

  @override
  String get reportLoadEvolution => 'Evolución de cargas';

  @override
  String get reportLoadEvolutionDesc =>
      'Cuánto aumentaron tus cargas en cada ejercicio';

  @override
  String get reportBody => 'Medidas corporales';

  @override
  String get reportBodyDesc => 'Peso, IMC e historial de pesajes';

  @override
  String get reportVolume => 'Volumen de entrenamiento';

  @override
  String get reportVolumeDesc => 'Volumen estimado de cada entrenamiento';

  @override
  String get reportFrequency => 'Frecuencia';

  @override
  String get reportFrequencyDesc =>
      'Calendario del mes y entrenamientos por semana';

  @override
  String get reportPlanPdf => 'Plan de entrenamiento (PDF)';

  @override
  String get reportPlanPdfDesc => 'Todos los días y ejercicios de tu plan';

  @override
  String get errLoadWeeklySummary =>
      'No se pudo cargar el resumen de la semana.';

  @override
  String get weeklySummaryTitle => 'Resumen de la semana';

  @override
  String get statWorkouts => 'Entrenamientos';

  @override
  String get statTonnage => 'Tonelaje';

  @override
  String tonnageEvolutionUp(String pct) {
    return '+$pct% de tonelaje vs. semana pasada';
  }

  @override
  String tonnageEvolutionDown(String pct) {
    return '$pct% de tonelaje vs. semana pasada';
  }

  @override
  String get assistantCameraError =>
      'No se pudo acceder a la cámara/galería. Verifica los permisos.';

  @override
  String get assistantTakePhoto => 'Tomar foto del aparato';

  @override
  String get assistantChooseGallery => 'Elegir de la galería';

  @override
  String get assistantTitle => 'Haz tus preguntas';

  @override
  String get assistantSearchMachine => 'Buscar máquina';

  @override
  String get assistantPhotoTooltip => 'Enviar foto del equipo';

  @override
  String get assistantSendTooltip => 'Enviar';

  @override
  String get assistantInputHint => 'Escribe tu pregunta...';

  @override
  String get assistantVideoBtn => 'Ver videos de ejecución';

  @override
  String get assistantWelcome =>
      '¡Hola! 👋 Soy el asistente de PersonalIA. Pregúntame sobre entrenamiento, ejercicios, nutrición o recuperación — o envía la foto de una máquina del gimnasio y te digo qué ejercicio hacer. 📸';

  @override
  String get editProfileTitle => 'Actualizar mi perfil';

  @override
  String get editTrainingPrefsTitle => 'Preferencias de Entrenamiento';

  @override
  String get errLoadProfile => 'No se pudo cargar tu perfil.';

  @override
  String get errLoadPrefs => 'No se pudieron cargar tus preferencias.';

  @override
  String get profileFieldName => 'Nombre';

  @override
  String get profileFieldGender => 'Género';

  @override
  String get profileFieldBirthDate => 'Fecha de nacimiento';

  @override
  String get profileFieldWeight => 'Peso (kg)';

  @override
  String get profileFieldHeight => 'Altura (cm)';

  @override
  String get profileFieldCpf => 'CPF (opcional)';

  @override
  String get profileFieldPhone => 'Teléfono';

  @override
  String get profileFieldEmail => 'Email';

  @override
  String get profileGenderMale => 'Masculino';

  @override
  String get profileGenderFemale => 'Femenino';

  @override
  String get profileSelectDate => 'Seleccionar fecha';

  @override
  String get profilePhoneHelper =>
      'Es tu número de WhatsApp — identifica tu cuenta.';

  @override
  String get profileEmailHelper =>
      'El email es tu login y no se puede cambiar aquí.';

  @override
  String get profileSaved => 'Perfil actualizado ✅';

  @override
  String get errSaveProfile => 'No se pudo guardar. Inténtalo de nuevo.';

  @override
  String get errProfileName => 'Ingresa tu nombre.';

  @override
  String get errProfileGender => 'Selecciona tu género.';

  @override
  String get errProfileBirthDate => 'Ingresa tu fecha de nacimiento.';

  @override
  String get errProfileWeight => 'Ingresa tu peso en kg.';

  @override
  String get errProfileHeight => 'Ingresa tu altura en cm.';

  @override
  String get errProfileCpf => 'El CPF tiene 11 dígitos.';

  @override
  String get errProfileCpfInvalid =>
      'CPF inválido. Revisa los números ingresados.';

  @override
  String get prefsFieldMinDuration => 'Duración mínima';

  @override
  String get prefsFieldMaxDuration => 'Duración máxima';

  @override
  String get prefsFieldDaysPerWeek => 'Días por semana';

  @override
  String get prefsFieldFocus => 'Foco del entrenamiento';

  @override
  String get prefsFieldCardio => 'Cardio';

  @override
  String get prefsFieldGymTime => 'Horario preferido';

  @override
  String get prefsSaved => 'Preferencias guardadas ✅';

  @override
  String get errSavePrefs =>
      'No se pudieron guardar las preferencias. Inténtalo de nuevo.';

  @override
  String get errOnboardingDurationRange =>
      'La duración máxima debe ser mayor o igual a la mínima.';

  @override
  String get errOnboardingChooseFocus => 'Elige el enfoque del entrenamiento.';

  @override
  String get errOnboardingGymTime => 'Hora inválida. Usa HH:MM (ej.: 18:30).';

  @override
  String get restStatSeries => 'Series';

  @override
  String get restStatReps => 'Repeticiones';

  @override
  String get restStatRest => 'Descanso';

  @override
  String get restStatLastWeight => 'Último peso';

  @override
  String get restStatLastObs => 'Última obs.';

  @override
  String get restBtnVideos => 'Videos';

  @override
  String get restBtnSwap => 'Cambiar';

  @override
  String get restFinishedTitle => '¡Descanso terminado!';

  @override
  String get restInterExerciseMsg =>
      '¡Excelente! Listo para el siguiente ejercicio.';

  @override
  String get restBtnNextExercise => 'Siguiente ejercicio';

  @override
  String get restSetFinishedMsg => '¡Hora de la siguiente serie!';

  @override
  String get restBtnLetsGo => '¡Vamos!';

  @override
  String get restTimerDone => '¡Listo!';

  @override
  String get restBtnReset => 'Reiniciar';

  @override
  String get restBtnStartInterExercise => 'Iniciar descanso entre ejercicios';

  @override
  String get restBtnConfirmLastSet => 'Confirmar última serie';

  @override
  String get restBtnStartRest => 'Iniciar descanso';

  @override
  String get restExerciseDone => '¡Ejercicio completado!';

  @override
  String get restWeightLabel => 'Peso utilizado (kg)';

  @override
  String get restObservationLabel => 'Observación (opcional)';

  @override
  String get restWeightHint => 'Ingresa el peso para finalizar';

  @override
  String get restBtnFinishExercise => 'Finalizar ejercicio';

  @override
  String restLoadSuggestion(String weight) {
    return '🎯 Meta de hoy: $weight kg';
  }

  @override
  String get restLoadSuggestionUse => 'Usar este peso';

  @override
  String restLoadSuggestionSemantics(String weight) {
    return 'Usar peso sugerido, $weight kilos';
  }

  @override
  String get prCelebrationTitle => '🏆 ¡Nuevo récord!';

  @override
  String prCelebrationBody(String exercise, String weight, String delta) {
    return '$exercise · $weight kg (+$delta)';
  }

  @override
  String prCelebrationSemantics(String exercise, String weight, String delta) {
    return 'Nuevo récord en $exercise: $weight kilos, $delta kilos por encima del anterior';
  }

  @override
  String get prCelebrationDismiss => 'Cerrar aviso de récord';

  @override
  String prSummaryTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '🏆 $count récords en este entrenamiento',
      one: '🏆 1 récord en este entrenamiento',
    );
    return '$_temp0';
  }

  @override
  String prSummaryItem(String exercise, String weight, String delta) {
    return '$exercise · $weight kg (+$delta)';
  }

  @override
  String get restCardioLastTime => 'Último tiempo';

  @override
  String get restCardioRunning => 'En ejecución';

  @override
  String get restCardioTapToStart => 'Toca para iniciar';

  @override
  String get restCardioPaused => 'Pausado';

  @override
  String get restCardioDone => '¡Completado! ✅';

  @override
  String get restCardioGoalReached => '¡Meta alcanzada! 🎉';

  @override
  String get restBtnFinishCardio => 'Finalizar cardio';

  @override
  String get restBtnCardioDone => '¡Cardio completado!';

  @override
  String get historyEmpty => 'Aún no has finalizado ningún entrenamiento.';

  @override
  String get errLoadHistory => 'No se pudo cargar el historial.';

  @override
  String get historyToday => 'Hoy';

  @override
  String get daySummaryExercises => 'ejercicios';

  @override
  String get daySummarySeries => 'series';

  @override
  String get daySummaryCardio => 'cardio';

  @override
  String get dayHintTapForVideos =>
      'Toca un ejercicio para ver videos de ejecución.';

  @override
  String get dayRecoveryMsg => 'Día de recuperación — sin ejercicios.';

  @override
  String get cardTitle => 'Tarjeta de entrenamiento';

  @override
  String get cardBtnRemovePhoto => 'Quitar foto';

  @override
  String get cardBtnAddPhoto => 'Agregar foto';

  @override
  String get cardBtnChangePhoto => 'Cambiar foto';

  @override
  String get cardBtnGenerating => 'Generando...';

  @override
  String get cardBtnShare => 'Compartir';

  @override
  String cardShareText(String dayName) {
    return '¡Entrenamiento $dayName completado! 💪 #PersonaliA';
  }

  @override
  String get cardStatExercises => 'Ejercicios';

  @override
  String get navHome => 'Inicio';

  @override
  String get navReports => 'Informes';

  @override
  String get navReferral => 'Referir';

  @override
  String get navMenu => 'Menú';

  @override
  String get navAssistantTooltip => 'Hacer preguntas';

  @override
  String get referralTitle => 'Referir un Amigo';

  @override
  String get referralNotEligible =>
      'Necesitas una suscripción activa para referir amigos.';

  @override
  String get referralYourCoupon => 'Tu cupón';

  @override
  String get referralShareLink => 'Compartir enlace';

  @override
  String get errLoadReferral => 'No se pudo cargar.';

  @override
  String get storeUnavailable =>
      'La tienda no está disponible. Inténtalo más tarde.';

  @override
  String get storeVerificationFailed =>
      'No se pudo verificar la compra. Restáurala con la cuenta que realizó la suscripción.';

  @override
  String get storeAlreadyActive =>
      'Ya tienes una suscripción activa. Espera a que finalice antes de cambiar de canal de pago.';

  @override
  String get storePurchaseConfirmed =>
      '¡Suscripción confirmada! Tu acceso se ha actualizado.';

  @override
  String get storeRestore => 'Restaurar compras';

  @override
  String get storeManage => 'Gestionar suscripción en la tienda';

  @override
  String storePricePerMonth(String price) {
    return '$price/mes';
  }

  @override
  String storePricePerYear(String price) {
    return '$price/año';
  }

  @override
  String get storeTerms => 'Términos de uso';

  @override
  String get storePrivacy => 'Política de privacidad';

  @override
  String get restStatusRest => 'Descanso';

  @override
  String get restStatusPaused => 'Descanso en pausa';

  @override
  String get restNextSet => 'Siguiente serie';

  @override
  String get restBetweenSets => 'Descanso entre series';

  @override
  String get restEndRest => 'Terminar descanso';

  @override
  String restNextNamed(String name) {
    return 'Siguiente: $name';
  }

  @override
  String restActiveRecord(String name) {
    return 'En curso: $name. Puedes seguir editando este ejercicio abajo.';
  }

  @override
  String get restPause => 'Pausar';

  @override
  String get restResume => 'Continuar';

  @override
  String get workoutSavedLocally =>
      'Entrenamiento guardado en el dispositivo. Se volverá a intentar el envío cuando haya conexión.';

  @override
  String get cancelWorkoutLabel => 'Cancelar entrenamiento';

  @override
  String get cancelWorkoutMessage =>
      '¿Cancelar este entrenamiento? Se eliminará todo el progreso de esta sesión, incluidos los registros sincronizados.';

  @override
  String get cancelCompletedExerciseLabel => 'Cancelar ejercicio';

  @override
  String get cancelCompletedExerciseMessage =>
      '¿Eliminar el registro de este ejercicio completado? Podrás realizarlo de nuevo.';

  @override
  String get editExerciseLabel => 'Editar';

  @override
  String get workoutFeedbackLabel =>
      'Comentario sobre el entrenamiento (opcional)';

  @override
  String get onboardingProfileFormTitle => 'Completa tu registro';

  @override
  String get onboardingProfileFormSubtitle =>
      'Estos datos son necesarios para finalizar tu registro y generar tu entrenamiento.';

  @override
  String get onboardingProfileFormError =>
      'Revisa los campos destacados para continuar.';

  @override
  String get loginCreateAccount => 'Crear cuenta';

  @override
  String get onboardingBackToLogin => 'Volver al inicio de sesión';

  @override
  String get onboardingBodyFormTitle => 'Datos para tu entrenamiento';

  @override
  String onboardingProfileProgress(int step) {
    return 'Paso $step de 2';
  }

  @override
  String get execBtnAnalyze => 'Analizar';

  @override
  String get execTitle => 'Análisis de ejecución';

  @override
  String get execConsentTitle => 'Antes de grabar';

  @override
  String get execConsentBody =>
      'El video de tu serie queda solo en tu celular y se borra en 7 días. Para generar el comentario enviamos solo el resultado medido y algunos cuadros de la grabación para análisis por IA — no se guardan.';

  @override
  String get execConsentAccept => 'Entendido, continuar';

  @override
  String get execFramingHint =>
      'Apoya el celular de lado, a unos 2–3 m, con todo el cuerpo en el cuadro.';

  @override
  String get execFramingOk => '¡Encuadre ok! Puedes grabar.';

  @override
  String get execFramingBad => 'Aún no veo todo tu cuerpo de lado.';

  @override
  String get execFramingHintFront =>
      'Apoya el celular de frente a ti, a unos 2–3 m, con todo el cuerpo en el cuadro.';

  @override
  String get execFramingBadFront => 'Aún no veo todo tu cuerpo de frente.';

  @override
  String get execStart => 'Grabar serie';

  @override
  String get execStop => 'Detener';

  @override
  String execCountdown(int seconds) {
    return 'Comenzando en $seconds…';
  }

  @override
  String get execRecording => 'Grabando — haz tu serie';

  @override
  String execLiveReps(int count) {
    return '$count reps';
  }

  @override
  String get execAnalyzing => 'Analizando tu ejecución…';

  @override
  String get execNoRepsTitle => 'No pude contar repeticiones';

  @override
  String get execNoRepsBody =>
      'Graba desde la posición indicada, con todo el cuerpo en el cuadro, haciendo el movimiento completo.';

  @override
  String get execTryAgain => 'Grabar de nuevo';

  @override
  String execScore(int score) {
    return 'Nota $score';
  }

  @override
  String execRepsCount(int count) {
    return '$count repeticiones';
  }

  @override
  String get execAiLoading =>
      'Tu entrenador virtual está revisando los cuadros…';

  @override
  String get execAiUnavailable =>
      'No pude obtener el comentario de la IA ahora — mira abajo los puntos medidos.';

  @override
  String get execIssuesTitle => 'Puntos a corregir';

  @override
  String get execNoIssues => 'Ningún problema medido. ¡Muy bien! 💪';

  @override
  String get execSee => 'Ver';

  @override
  String execRepsList(String reps) {
    return 'Reps $reps';
  }

  @override
  String execMeasured(String measured, String target) {
    return 'Medido: $measured · objetivo $target';
  }

  @override
  String execUnclear(String reps) {
    return 'No pude ver bien las reps $reps. Graba con todo el cuerpo en el cuadro, desde la posición indicada.';
  }

  @override
  String execFatigue(int pct, int rep) {
    return 'La amplitud cayó $pct% a partir de la rep $rep — señal de cansancio.';
  }

  @override
  String get execIssueDepth => 'Profundidad';

  @override
  String get execIssueTrunkLean => 'Tronco inclinado';

  @override
  String get execIssueHeelLift => 'Talón levantándose';

  @override
  String get execIssueTempo => 'Bajada rápida';

  @override
  String get execExtraIssue => 'Observado por la IA';

  @override
  String get execCameraError =>
      'No se pudo abrir la cámara. Verifica el permiso de cámara de la app.';

  @override
  String get execSwitchCamera => 'Cambiar cámara';

  @override
  String get commonLoading => 'Cargando';

  @override
  String get reportPdfGenerating => 'Generando PDF...';

  @override
  String get reportPdfError => 'No se pudo generar el PDF. Inténtalo de nuevo.';

  @override
  String get reportPdfDownload => 'Descargar PDF';

  @override
  String get reportLoadError =>
      'No se pudo cargar el informe. Desliza hacia abajo para intentarlo de nuevo.';

  @override
  String get reportEmptyDefault => 'Aún no hay datos para este informe.';

  @override
  String get reportSummary => 'Resumen';

  @override
  String get reportLoadEmpty =>
      'Registra la carga de los ejercicios durante los entrenamientos para seguir tu evolución aquí.';

  @override
  String get reportStatExercises => 'Ejercicios';

  @override
  String get reportStatImproved => 'Con evolución';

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
    return '$first → $last · mejor $best · $_temp0';
  }

  @override
  String get reportBodyToday => 'Hoy';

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
  String get reportBodyWeightEvolution => 'Evolución del peso';

  @override
  String reportBodyWeightLost(String amount) {
    return '📉 $amount kg menos desde el primer pesaje';
  }

  @override
  String reportBodyWeightGained(String amount) {
    return '📈 $amount kg más desde el primer pesaje';
  }

  @override
  String get reportBodyWeightStable => 'Peso estable desde el primer pesaje';

  @override
  String get reportBodyChartHint =>
      'Con dos o más pesajes, el gráfico de tu evolución aparece aquí.';

  @override
  String get reportBodyHistory => 'Historial de pesajes';

  @override
  String get reportVolumeEmpty =>
      'Registra las cargas durante los entrenamientos para ver el tonelaje levantado en cada sesión.';

  @override
  String get reportVolumeTonnage => 'Tonelaje';

  @override
  String get reportVolumeTonnageDesc =>
      'Carga × series × repeticiones de cada entrenamiento';

  @override
  String get reportVolumeTotal => 'Total';

  @override
  String get reportVolumeAverage => 'Media/entreno';

  @override
  String get reportVolumeBest => 'Mejor entreno';

  @override
  String get reportVolumePerWorkout => 'Por entreno';

  @override
  String reportVolumeLastN(int count) {
    return 'Últimos $count entrenamientos';
  }

  @override
  String get reportVolumeWorkouts => 'Entrenamientos';

  @override
  String get reportVolumeWorkoutFallback => 'Entrenamiento';

  @override
  String reportVolumeSessionDetail(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ejercicios',
      one: '1 ejercicio',
    );
    return '$date · $_temp0';
  }

  @override
  String get reportFreqDaysTrained => 'Días entrenados';

  @override
  String get reportFreqLastMonth => 'Mes pasado';

  @override
  String get reportFreqAvgWeek => 'Media/semana';

  @override
  String get reportFreqSamePace => '💪 Mismo ritmo que el mes pasado';

  @override
  String reportFreqMoreDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días más',
      one: '1 día más',
    );
    return '💪 $_temp0 que el mes pasado';
  }

  @override
  String reportFreqFewerDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días menos',
      one: '1 día menos',
    );
    return '$_temp0 que el mes pasado — ¡a recuperarlo!';
  }

  @override
  String get reportFreqPerWeek => 'Entrenamientos por semana';

  @override
  String get reportFreqLast8Weeks => 'Últimas 8 semanas';

  @override
  String reportCalendarDayTrained(int day) {
    return 'Día $day, entrenó';
  }

  @override
  String reportCalendarDayRest(int day) {
    return 'Día $day';
  }

  @override
  String videoSheetTitle(String exercise) {
    return 'Videos — $exercise';
  }

  @override
  String get videoSheetEmpty => 'No se encontraron videos.';

  @override
  String get videoSheetError => 'No se pudieron buscar videos.';

  @override
  String get videoSheetFallbackTitle => 'Video';

  @override
  String get restAlarmTitle => '⏱️ ¡Descanso terminado!';

  @override
  String restAlarmBody(String exercise) {
    return 'Hora de la siguiente serie de $exercise 💪';
  }

  @override
  String get restAlarmChannelName => 'Fin del descanso';

  @override
  String get restAlarmChannelDesc =>
      'Avisa cuando termina el descanso entre series';

  @override
  String get passwordShow => 'Mostrar contraseña';

  @override
  String get passwordHide => 'Ocultar contraseña';

  @override
  String get commonIncrease => 'Aumentar';

  @override
  String get commonDecrease => 'Disminuir';

  @override
  String get commonPlay => 'Reproducir';

  @override
  String get commonPause => 'Pausar';

  @override
  String get execVideoTimeline =>
      'Línea de tiempo del video. Toca para saltar a un momento.';

  @override
  String get updateRequiredTitle => 'Actualiza PersonaliA';

  @override
  String get updateRequiredBody =>
      'Esta versión ya no es compatible. Actualiza desde la tienda para seguir entrenando — tus datos están guardados.';

  @override
  String get updateRecommendedTitle => 'Nueva versión disponible';

  @override
  String get updateRecommendedBody =>
      'Actualiza para obtener las últimas mejoras y correcciones.';

  @override
  String get updateNow => 'Actualizar';

  @override
  String get updateLater => 'Ahora no';

  @override
  String get offlineBanner =>
      'Estás sin conexión. El entrenamiento sigue y se sincroniza cuando vuelva la conexión.';

  @override
  String get liveActivityHintMessage =>
      'Activa las Actividades en Vivo para ver el cronómetro en la pantalla bloqueada y en la Dynamic Island.';

  @override
  String get liveActivityHintDismiss => 'No mostrar de nuevo';

  @override
  String planProgressCompletion(int percent) {
    return '$percent% del plan completado';
  }

  @override
  String get planProgressAdherence => 'Asiduidad';

  @override
  String planProgressExpected(int expected) {
    String _temp0 = intl.Intl.pluralLogic(
      expected,
      locale: localeName,
      other: '$expected entrenamientos esperados hasta hoy',
      one: '1 entrenamiento esperado hasta hoy',
    );
    return '$_temp0';
  }

  @override
  String get planProgressNotStarted =>
      'El ciclo empieza con tu primer entrenamiento completado.';

  @override
  String planProgressDaysRemaining(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Faltan $days días para completar el ciclo',
      one: 'Falta 1 día para completar el ciclo',
    );
    return '$_temp0';
  }

  @override
  String get planProgressRenewed =>
      'Suscripción renovada: ya puedes generar un nuevo plan.';

  @override
  String planProgressGenerationsLeft(int remaining, int limit) {
    return '$remaining de $limit generaciones disponibles este mes';
  }

  @override
  String get newPlanButton => 'Generar nuevo plan';

  @override
  String get newPlanGenerating => 'Generando tu nuevo plan…';

  @override
  String get newPlanFailed =>
      'No fue posible generar el nuevo plan. Se mantuvo tu plan actual.';

  @override
  String get newPlanConfirmTitle => '¿Generar un nuevo plan?';

  @override
  String get newPlanConfirmBody =>
      'Tu plan actual será reemplazado y el conteo de entrenamientos del ciclo vuelve a cero.';

  @override
  String get newPlanConfirmAction => 'Generar';

  @override
  String get newPlanLimitReached =>
      'Alcanzaste el límite de 3 planes generados este mes.';

  @override
  String get newPlanLocked =>
      'Tu plan está en curso. Un nuevo plan se libera al completar el ciclo de 3 meses o al renovar la suscripción.';

  @override
  String get errLoadPlanProgress =>
      'No fue posible cargar el progreso del plan.';

  @override
  String tonnageEvolutionSamePeriodUp(String pct) {
    return '+$pct% de tonelaje vs. el mismo periodo de la semana pasada';
  }

  @override
  String tonnageEvolutionSamePeriodDown(String pct) {
    return '$pct% de tonelaje vs. el mismo periodo de la semana pasada';
  }

  @override
  String homeGreeting(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'morning': 'Buenos días',
      'afternoon': 'Buenas tardes',
      'other': 'Buenas noches',
    });
    return '$_temp0';
  }

  @override
  String homeGreetingWithName(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get homeTodayOverline => 'Entrenamiento de hoy';

  @override
  String get homeViewPlan => 'Ver plan';

  @override
  String homeExercisesDone(int done, int total) {
    return '$done de $total ejercicios hechos';
  }

  @override
  String get homeDoneChip => 'Entrenamiento hecho';

  @override
  String get homeDoneMessage => 'Buen trabajo. Ahora toca recuperarse.';

  @override
  String get homeRestOverline => 'Hoy es descanso';

  @override
  String get homeRestTitle => 'Día de descanso';

  @override
  String homeRestMessage(String next) {
    return 'Descansar también es parte del entrenamiento. Mañana: $next.';
  }

  @override
  String get homeRestMessageNoNext =>
      'Descansar también es parte del entrenamiento.';

  @override
  String get homeRestTrainAnyway => 'Entrenar igual';

  @override
  String get homeWeekTitle => 'Tu semana';

  @override
  String homeWeekCount(int done, int goal) {
    return '$done de $goal entrenamientos';
  }

  @override
  String homeWeekPlanWeek(int week, int total) {
    return 'Semana $week de $total de tu plan';
  }

  @override
  String get homeWeekPlanNotStarted =>
      'Tu plan empieza con tu primer entrenamiento';

  @override
  String get homeWeekPlanDone => 'Plan completado';

  @override
  String homeWeekSemantics(int done, int goal) {
    return 'Tu semana: $done de $goal entrenamientos. Toca para ver la frecuencia.';
  }

  @override
  String homeWeekDayDone(String weekday) {
    return '$weekday: entrenamiento hecho';
  }

  @override
  String homeWeekDayPending(String weekday) {
    return '$weekday: sin entrenamiento';
  }

  @override
  String homeWeekDayMissed(String weekday) {
    return '$weekday: entrenamiento perdido';
  }

  @override
  String homeWeekDayRest(String weekday) {
    return '$weekday: día de descanso';
  }

  @override
  String homeWeekDayToday(String day) {
    return '$day, hoy';
  }

  @override
  String get homeTipReadMore => 'Leer más';

  @override
  String get homeTipReadLess => 'Leer menos';

  @override
  String get homeCycleDoneOverline => 'Ciclo completado';

  @override
  String homeCycleDoneTitle(int weeks) {
    return '¡Completaste las $weeks semanas!';
  }

  @override
  String get homeCycleDoneBody =>
      'Genera un plan nuevo para seguir progresando.';

  @override
  String get homeLockedTitle =>
      'Suscríbete para desbloquear tus entrenamientos';

  @override
  String get homeLockedBody =>
      'Tu plan sigue guardado. Suscríbete y vuelve a entrenar con él.';

  @override
  String get homeLockedOverline => 'Suscripción';

  @override
  String get homeErrorHint => 'Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get homeLoadingSemantics => 'Cargando tu entrenamiento';

  @override
  String subscriptionTrialEndsSoon(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Tu prueba gratis termina en $days días',
      one: 'Tu prueba gratis termina mañana',
    );
    return '$_temp0';
  }

  @override
  String get subscriptionTrialEndsToday => 'Tu prueba gratis termina hoy';

  @override
  String get subscriptionTrialEndsSoonBody =>
      'Suscríbete para no perder tu plan.';

  @override
  String get planMenuTooltip => 'Más opciones del plan';

  @override
  String get planMenuRegenerate => 'Generar otro plan';

  @override
  String get planMenuDownloadPdf => 'Descargar plan en PDF';

  @override
  String get newPlanLockedShort =>
      'Se habilita al terminar el ciclo o renovar la suscripción';

  @override
  String planProgressWeek(int week, int total) {
    return 'Semana $week de $total';
  }

  @override
  String planProgressCount(int done, int total) {
    return '$done de $total entrenamientos';
  }

  @override
  String planAdherenceLevel(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'good': 'Excelente',
      'ok': 'Regular',
      'other': 'Baja',
    });
    return '$_temp0';
  }

  @override
  String planAdherenceSummary(String label, int pct, String level) {
    return '$label: $pct% · $level';
  }

  @override
  String get newPlanGeneratingHint =>
      'Puede tardar unos minutos. Te avisamos cuando esté listo.';

  @override
  String get weeklyCompareNotYet =>
      'La comparación con la semana pasada aparece a partir del 2.º entrenamiento.';

  @override
  String weeklyWorkoutsValue(int done, int total) {
    return '$done de $total';
  }

  @override
  String reportBodyUpdatedAt(String date) {
    return 'Actualizado el $date';
  }

  @override
  String get reportBodyEmptyHint =>
      'Agrega tu peso y altura para seguir tu evolución.';

  @override
  String get measuresPurposeNote =>
      'Solo usamos tus medidas para ajustar tu entrenamiento y tus informes.';

  @override
  String get measuresUpdateButton => 'Actualizar medidas';

  @override
  String get menuSectionTraining => 'Entrenamiento';

  @override
  String get menuSectionAccount => 'Cuenta';

  @override
  String get menuReplayTour => 'Ver tutorial de nuevo';

  @override
  String get tourNextButton => 'Siguiente';

  @override
  String get tourDoneButton => 'Listo';

  @override
  String get tourSkipButton => 'Omitir';

  @override
  String tourStepCounter(int current, int total) {
    return '$current de $total';
  }

  @override
  String get tourHomeTitle => 'Inicio';

  @override
  String get tourHomeBody =>
      'Aquí están tu entrenamiento del día y el progreso de la semana.';

  @override
  String get tourReportsTitle => 'Informes';

  @override
  String get tourReportsBody =>
      'Sigue tu evolución: frecuencia, cargas, volumen y medidas corporales.';

  @override
  String get tourMenuTitle => 'Menú';

  @override
  String get tourMenuBody =>
      'Historial, preferencias, perfil, suscripción, apariencia e idioma están aquí.';

  @override
  String get tourAssistantTitle => 'Asistente';

  @override
  String get tourAssistantBody =>
      'Pregunta sobre ejercicios y máquinas cuando quieras. También puedes enviar una foto de una máquina.';

  @override
  String get menuReplayWorkoutTour => 'Tutorial del entrenamiento';

  @override
  String get tourHelpTooltip => 'Ver tutorial';

  @override
  String get workoutTourExecuteTitle => 'Iniciar el ejercicio';

  @override
  String get workoutTourExecuteBody =>
      'Toca el ejercicio para abrir la ejecución: series, temporizador y peso.';

  @override
  String get workoutTourSwapTitle => 'Cambiar el ejercicio';

  @override
  String get workoutTourSwapBody =>
      '¿Sin la máquina o prefieres otro? Cámbialo por una alternativa.';

  @override
  String get executionTourSetsTitle => 'Series';

  @override
  String get executionTourSetsBody =>
      'Cada serie aparece aquí. Márcala cuando termines.';

  @override
  String get executionTourTimerTitle => 'Temporizador de descanso';

  @override
  String get executionTourTimerBody =>
      'Toca para iniciar o pausar el descanso entre series.';

  @override
  String get executionTourWeightTitle => 'Peso usado';

  @override
  String get executionTourWeightBody =>
      'Escribe la carga de esta serie. Aparece como referencia en tu próximo entrenamiento.';

  @override
  String get menuReplayExecutionTour => 'Tutorial de la ejecución';

  @override
  String get tutorialExecutionTitle => 'Tutorial de la ejecución';

  @override
  String get tutorialExecutionNotice =>
      'Este es un ejemplo para aprender a usar la pantalla. No se guarda nada.';

  @override
  String get tutorialSampleExercise => 'Press de banca (ejemplo)';

  @override
  String get menuSectionApp => 'Aplicación';

  @override
  String get menuSubscription => 'Suscripción';

  @override
  String menuSubscriptionActive(String date) {
    return 'Activa · se renueva el $date';
  }

  @override
  String get menuSubscriptionActiveNoDate => 'Activa';

  @override
  String menuSubscriptionTrial(String date) {
    return 'Prueba gratis · hasta el $date';
  }

  @override
  String menuSubscriptionPending(String date) {
    return 'Pago pendiente · actualiza antes del $date';
  }

  @override
  String menuSubscriptionCanceled(String date) {
    return 'Renovación cancelada · acceso hasta el $date';
  }

  @override
  String get menuSubscriptionInactive => 'Sin suscripción activa';

  @override
  String get onboardingAgeBlockedTitle =>
      'PersonaliA no está disponible para tu edad';

  @override
  String get onboardingAgeBlockedBody =>
      'Por eso, no podemos continuar tu registro. Al salir, eliminaremos la cuenta que acabas de crear y los datos que ingresaste.';

  @override
  String get onboardingAgeBlockedExit => 'Salir';

  @override
  String get onboardingAgeBlockedExiting => 'Saliendo…';

  @override
  String get onboardingAgeBlockedDone => 'Tu cuenta fue eliminada.';

  @override
  String get onboardingGuardianConsent =>
      'Soy menor de 18 años y mis padres o tutores saben que uso PersonaliA. Entrenaré con la guía de un profesional en el gimnasio.';

  @override
  String get onboardingGuardianConsentAnnounce =>
      'Nueva confirmación necesaria para menores de 18 años.';

  @override
  String get onboardingGuardianConsentRequired =>
      'Marca la confirmación de tus padres o tutores para continuar.';

  @override
  String get healthRedFlagNotice =>
      'PersonaliA no sustituye la evaluación médica. Si estás embarazada, tienes un problema cardíaco, tuviste una cirugía reciente o sientes dolor fuerte, consulta a un profesional de salud antes de entrenar.';

  @override
  String get editProfileBirthDateInvalid =>
      'Esta fecha de nacimiento no se puede usar. Revísala e inténtalo de nuevo.';

  @override
  String get paywallTitle =>
      'Tu entrenador personal con IA, cada día en el gimnasio';

  @override
  String paywallPlanSummary(String days, String focus, String minutes) {
    return 'Todo listo para armar tu plan: ${days}x/semana · $focus · $minutes min';
  }

  @override
  String get paywallBenefitPlan => 'Un plan de 12 semanas hecho para ti';

  @override
  String get paywallBenefitCamera => 'Análisis de tu técnica con la cámara';

  @override
  String get paywallBenefitAssistant => 'Asistente y lector de máquinas';

  @override
  String get paywallBenefitReports => 'Informes de tu evolución';

  @override
  String get paywallPlanMonthly => 'Mensual';

  @override
  String get paywallPlanYearly => 'Anual';

  @override
  String paywallPriceMonthly(String price) {
    return '$price/mes';
  }

  @override
  String paywallPriceYearly(String price) {
    return '$price/año';
  }

  @override
  String paywallYearlyPerMonth(String price) {
    return '≈ $price/mes';
  }

  @override
  String paywallYearlySave(String percent) {
    return 'Ahorra $percent%';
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
  String get paywallCtaTrial => 'Empezar 7 días gratis';

  @override
  String paywallCtaMonthly(String price) {
    return 'Suscribirse por $price/mes';
  }

  @override
  String paywallCtaYearly(String price) {
    return 'Suscribirse por $price/año';
  }

  @override
  String paywallTrialToday(String zero) {
    return 'Hoy: $zero';
  }

  @override
  String paywallTrialThenMonthly(String date, String price) {
    return 'Desde el $date: $price/mes';
  }

  @override
  String paywallTrialThenYearly(String date, String price) {
    return 'Desde el $date: $price/año';
  }

  @override
  String paywallTrialCompactMonthly(String zero, String price) {
    return 'Hoy: $zero · luego $price/mes';
  }

  @override
  String paywallTrialCompactYearly(String zero, String price) {
    return 'Hoy: $zero · luego $price/año';
  }

  @override
  String get paywallRenewalNoticeIos =>
      'Se renueva automáticamente. Cancela al menos 24 horas antes del fin del período en Ajustes > Suscripciones.';

  @override
  String get paywallRenewalNoticeAndroid =>
      'Se renueva automáticamente. Cancela cuando quieras en Google Play > Suscripciones.';

  @override
  String get paywallLoading => 'Cargando planes';

  @override
  String get paywallLoadError => 'No pudimos cargar los planes ahora.';

  @override
  String get paywallOffline =>
      'No tienes conexión. Conéctate para ver los planes.';

  @override
  String get paywallVerifying => 'Confirmando tu suscripción…';

  @override
  String get paywallVerifyDelayedTitle => 'Aún no pudimos confirmarla.';

  @override
  String get paywallVerifyDelayedBody =>
      'Tu compra está registrada en la tienda. Inténtalo de nuevo en unos instantes.';

  @override
  String get paywallVerifyRetry => 'Intentar de nuevo';

  @override
  String get paywallPendingTitle => 'Esperando aprobación';

  @override
  String get paywallPendingBody =>
      'En cuanto se apruebe la compra, desbloquearemos tu entrenamiento. No necesitas comprar de nuevo.';

  @override
  String get paywallPendingOk => 'Entendido';

  @override
  String get paywallRestoreNone =>
      'No se encontró ninguna suscripción en esta cuenta de la tienda.';

  @override
  String get paywallClose => 'Cerrar planes';

  @override
  String get homeNeverSubscribedTitle =>
      'Tu entrenamiento personalizado está a un paso';

  @override
  String get homeNeverSubscribedBody =>
      'Elige un plan y armamos tu entrenamiento al instante.';

  @override
  String get homeNeverSubscribedCta => 'Ver planes';

  @override
  String get homePendingTitle => 'Esperando la aprobación de la compra';

  @override
  String get homePendingBody =>
      'En cuanto se apruebe, desbloquearemos tu entrenamiento.';

  @override
  String get homePendingCheck => 'Verificar ahora';

  @override
  String get homePendingStill => 'La compra sigue esperando aprobación.';

  @override
  String subscriptionTrialRenewsOn(String date) {
    return 'Tu suscripción empieza el $date';
  }

  @override
  String subscriptionTrialRenewsBody(String store) {
    return 'Puedes cancelar cuando quieras en $store.';
  }

  @override
  String menuSubscriptionStoreTrial(String date) {
    return 'Prueba gratis · el cobro empieza el $date';
  }

  @override
  String get menuSubscriptionPurchasePending => 'Esperando aprobación';
}
