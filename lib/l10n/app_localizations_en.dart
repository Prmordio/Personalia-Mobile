// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'PersonalIA';

  @override
  String get continuar => 'Continue';

  @override
  String get confirmar => 'Confirm';

  @override
  String get pular => 'Skip';

  @override
  String get cancelar => 'Cancel';

  @override
  String get salvar => 'Save';

  @override
  String get sim => 'Yes';

  @override
  String get nao => 'No';

  @override
  String get entrar => 'Sign in';

  @override
  String get ativar => 'Activate';

  @override
  String get agoraNao => 'Not now';

  @override
  String get voltar => 'Back';

  @override
  String get genericError => 'Could not complete. Please try again.';

  @override
  String get welcomeBiometricButton => 'Sign in with biometrics';

  @override
  String get welcomeEmailButton => 'Sign in with email and password';

  @override
  String get welcomeWhatsAppButton => 'I already use PersonalIA on WhatsApp';

  @override
  String get welcomeNewUserButton =>
      'I don\'t use PersonalIA yet — create profile';

  @override
  String get errAuthBiometricExpired =>
      'Your biometrics expired or were disabled. Sign in with email and password.';

  @override
  String get errAuthBiometricFailed =>
      'Could not sign in right now. Please try again.';

  @override
  String get loginCreateProfileTitle => 'Create profile';

  @override
  String get loginSyncTitle => 'Sync account';

  @override
  String get loginCreateProfileDesc =>
      'Enter your phone number with country code and area code to create your profile and receive an access code.';

  @override
  String get signupTitle => 'Create account';

  @override
  String get signupEmailDesc =>
      'Enter your email. We\'ll send a 6-digit code to confirm it\'s yours.';

  @override
  String get signupPasswordDesc =>
      'Email confirmed ✅ Now create your password — you\'ll sign in to the app with email and password.';

  @override
  String get signupPhoneOptionalHint =>
      'Phone number with area code (optional)';

  @override
  String get signupPhoneOptionalHelp =>
      'Optional. We\'ll confirm it by SMS — used only to contact you, not to sign in.';

  @override
  String get signupCreateAccount => 'Create account';

  @override
  String get signupGoToLogin => 'I already have an account — sign in';

  @override
  String get signupPhoneCodeDesc =>
      'Enter the code we sent by SMS to confirm your phone number.';

  @override
  String signupPhoneCodeSentTo(String phone) {
    return 'We sent an SMS code to $phone. Enter it to confirm your phone number.';
  }

  @override
  String get signupPhoneSkip => 'Skip for now';

  @override
  String get errSignupPhoneInvalid =>
      'Invalid phone number. Enter area code + number.';

  @override
  String get signupLinkAccountDesc =>
      'Email confirmed ✅ We found your WhatsApp account with this email. Create your password and confirm your WhatsApp phone number to bring your workout history.';

  @override
  String get signupLinkPhoneHint =>
      'Your WhatsApp phone number, with area code';

  @override
  String get signupLinkPhoneHelp =>
      'We\'ll confirm by SMS that the number is yours.';

  @override
  String get errSignupPhoneRequired =>
      'Enter your WhatsApp phone number to continue.';

  @override
  String get errSignupPhoneUnavailable =>
      'Linking your WhatsApp account needs an SMS code, which is unavailable right now. Try again later.';

  @override
  String get loginSyncDesc =>
      'Enter the phone number of your PersonalIA WhatsApp account to receive an access code.';

  @override
  String get loginHowToReceive => 'How do you want to receive the code?';

  @override
  String loginReceiveVia(String channel) {
    return 'Receive via $channel';
  }

  @override
  String get loginEnterCode => 'Enter the code';

  @override
  String loginCodeSentVia(String channel) {
    return 'We sent a 6-digit code via $channel.';
  }

  @override
  String get loginResendCode => 'Resend code';

  @override
  String get loginUseOtherPhone => 'Use another number';

  @override
  String get errAuthCannotVerifyPhone => 'Could not verify this number.';

  @override
  String get errAuthCannotSendCode =>
      'Could not send the code. Please try again.';

  @override
  String get infoAuthCodeResent => 'Code resent.';

  @override
  String get errAuthCannotResendCode =>
      'Could not resend the code. Please try again.';

  @override
  String get errAuthInvalidCode => 'Invalid or expired code.';

  @override
  String get errAuthLoginFailed => 'Could not sign in. Please try again.';

  @override
  String get passwordLoginTitle => 'Sign in with email';

  @override
  String get passwordHint => 'Password';

  @override
  String get forgotPasswordLink => 'Forgot password';

  @override
  String get forgotPasswordTitle => 'Reset password';

  @override
  String get forgotPasswordEnterCodeDesc =>
      'Enter the code you received by email and choose a new password.';

  @override
  String get forgotPasswordEnterEmailDesc =>
      'Enter your account email. We\'ll send you a code to create a new password.';

  @override
  String get forgotPasswordCodeHint => '6-digit code';

  @override
  String get forgotPasswordNewPasswordHint =>
      'New password (at least 8 characters)';

  @override
  String get forgotPasswordSendCode => 'Send code';

  @override
  String get forgotPasswordSavePassword => 'Save new password';

  @override
  String get forgotPasswordNoCode => 'Didn\'t receive the code / change email';

  @override
  String forgotPasswordCodeSentFor(String email) {
    return 'If an account with $email exists, we sent a 6-digit code. Also check your spam folder.';
  }

  @override
  String get appAccessTitle => 'Access the app';

  @override
  String get appAccessEmailCodeTitle => 'Email code';

  @override
  String get appAccessPhoneCodeTitle => 'WhatsApp code';

  @override
  String get appAccessConfirmEmailTitle => 'Confirm your email';

  @override
  String get appAccessPasswordTitle => 'Create your password';

  @override
  String get appAccessSendCodeAction => 'Send code';

  @override
  String get appAccessSavePassword => 'Save password and sign in';

  @override
  String get appAccessConfirmCode => 'Confirm code';

  @override
  String get appAccessStartDesc =>
      'Enter the phone number you use on WhatsApp with PersonalIA and your email.';

  @override
  String get appAccessPhoneHint => 'Phone with area code';

  @override
  String get appAccessPhoneCodeDesc =>
      'If you talked to PersonalIA on WhatsApp in the last 24h, the code should already be there. If not, tap \"Open WhatsApp\" and send the ready message — we\'ll reply with the code.';

  @override
  String get appAccessOpenWhatsApp => 'Open WhatsApp';

  @override
  String get appAccessConfirmEmailDesc =>
      'Number confirmed ✅ Check your email (correct it if needed) — we\'ll send a code to it.';

  @override
  String get appAccessPasswordDesc =>
      'All confirmed ✅ Now just create a password to sign in with email and password.';

  @override
  String get appAccessRepeatPasswordHint => 'Repeat password';

  @override
  String get appAccessCodeHint => '6-digit code';

  @override
  String get appAccessFixEmail => 'Wrong email? Fix it';

  @override
  String get appAccessNoEmail => 'Didn\'t receive the email / wrong email';

  @override
  String get appAccessRestart => 'Start over';

  @override
  String get appAccessInfoCodeRequested =>
      'If an account with these details exists, we sent a code to the registered email and/or WhatsApp.';

  @override
  String get appAccessInfoEmailConfirmed =>
      'Email confirmed ✅ Now confirm your number via WhatsApp.';

  @override
  String appAccessInfoPhoneConfirmed(String email) {
    return 'Number confirmed ✅ Enter the code we sent to $email.';
  }

  @override
  String appAccessInfoCodeSentTo(String email) {
    return 'We sent a code to $email.';
  }

  @override
  String get errAppAccessPhone => 'Enter your phone number with area code.';

  @override
  String get errAppAccessEmail => 'Enter a valid email address.';

  @override
  String get errAuthCodeLength => 'The code is 6 digits.';

  @override
  String get errAuthPasswordTooShort =>
      'Password must be at least 8 characters.';

  @override
  String get errAuthPasswordMismatch => 'Passwords do not match.';

  @override
  String get errPasswordMismatch => 'Passwords do not match.';

  @override
  String get biometricOfferTitle => 'Sign in with biometrics?';

  @override
  String get biometricOfferDesc =>
      'Next time, sign in with your fingerprint or face, without typing your password.';

  @override
  String get biometricEnabled => 'Biometrics enabled ✅';

  @override
  String get errBiometricActivateFailed =>
      'Could not activate biometrics. Try again from the Menu.';

  @override
  String get biometricToggleTitle => 'Sign in with biometrics';

  @override
  String get biometricToggleSubtitle =>
      'Fingerprint or face instead of password';

  @override
  String get errBiometricToggleFailed =>
      'Could not activate biometrics. Please try again.';

  @override
  String get biometricConfirmPrompt => 'Confirm to activate biometric login';

  @override
  String get biometricLoginPrompt => 'Sign in to PersonalIA';

  @override
  String get menuTitle => 'Menu';

  @override
  String get menuCurrentWorkout => 'My plan';

  @override
  String get menuHistory => 'History';

  @override
  String get menuSearchMachine => 'Search machine';

  @override
  String get menuUpdateProfile => 'My profile';

  @override
  String get menuTrainingPreferences => 'Training preferences';

  @override
  String get menuAppearance => 'Appearance';

  @override
  String get menuLanguage => 'Language';

  @override
  String get menuLogout => 'Sign out';

  @override
  String get menuDeleteAccount => 'Delete account';

  @override
  String get deleteAccountTitle => 'Delete your account?';

  @override
  String get deleteAccountMessage =>
      'Are you sure? This action is permanent and cannot be undone.\n\nYour account and your data — profile, health questionnaire, workouts, history and conversations — will be deleted, and you will be signed out.\n\nIf you subscribe through the App Store or Google Play, cancel the subscription in the store: deleting your account does not stop billing.';

  @override
  String get deleteAccountCancel => 'Cancel';

  @override
  String get deleteAccountConfirm => 'Delete account';

  @override
  String get deleteAccountDone => 'Your account has been deleted.';

  @override
  String get errDeleteAccount =>
      'We couldn\'t delete your account. Please try again.';

  @override
  String get appearanceSystem => 'System';

  @override
  String get appearanceLight => 'Light';

  @override
  String get appearanceDark => 'Dark';

  @override
  String get errAppearanceSave =>
      'Could not save appearance. Please try again.';

  @override
  String get langSystem => 'System';

  @override
  String get langPortuguese => 'Português';

  @override
  String get langEnglish => 'English';

  @override
  String get langSpanish => 'Español';

  @override
  String get errLanguageSave => 'Could not save language. Please try again.';

  @override
  String get onboardingNameTitle => 'What is your full name?';

  @override
  String get onboardingNameHint => 'First and last name';

  @override
  String get onboardingGenderTitle => 'What is your gender?';

  @override
  String get genderMale => 'Male';

  @override
  String get genderFemale => 'Female';

  @override
  String get onboardingBirthDateTitle => 'What is your date of birth?';

  @override
  String get onboardingPickDate => 'Select date';

  @override
  String get onboardingWeightTitle => 'What is your weight? (kg)';

  @override
  String get onboardingWeightHint => 'E.g.: 70.5';

  @override
  String get onboardingHeightTitle => 'What is your height? (cm)';

  @override
  String get onboardingHeightHint => 'E.g.: 175';

  @override
  String get onboardingEmailTitle => 'What is your email?';

  @override
  String get onboardingEmailHint => 'youremail@example.com';

  @override
  String get onboardingConfirmDataTitle => 'Review your details';

  @override
  String get summaryName => 'Name';

  @override
  String get summaryCpf => 'CPF';

  @override
  String get summaryTerms => 'Terms of use';

  @override
  String get summaryGender => 'Gender';

  @override
  String get summaryBirthDate => 'Date of birth';

  @override
  String get summaryWeight => 'Weight';

  @override
  String get summaryHeight => 'Height';

  @override
  String get summaryEmail => 'Email';

  @override
  String get summaryAccepted => 'Accepted';

  @override
  String get summaryNotAccepted => 'Not accepted';

  @override
  String unitKg(String weight) {
    return '$weight kg';
  }

  @override
  String unitCm(String height) {
    return '$height cm';
  }

  @override
  String get disclaimerTitle => 'Before you continue';

  @override
  String get disclaimerSubtitle =>
      'Do you declare you are physically fit to train and accept our terms of use?';

  @override
  String get disclaimerCheckbox =>
      'I declare I am physically fit to train and accept the terms of use.';

  @override
  String get disclaimerReadTerms => 'Read the full terms of use';

  @override
  String get onboardingCreatePasswordTitle => 'Create a password';

  @override
  String get onboardingCreatePasswordSubtitle =>
      'This way you can also sign in with email and password, without needing a new code every time.';

  @override
  String get onboardingPasswordHint => 'Password (at least 8 characters)';

  @override
  String get onboardingConfirmPasswordHint => 'Confirm password';

  @override
  String get onboardingMainGoalTitle => 'What is your main goal?';

  @override
  String get goalMassGain => 'Muscle gain';

  @override
  String get goalWeightLoss => 'Weight loss';

  @override
  String get goalStrength => 'Strength';

  @override
  String get goalConditioning => 'Conditioning';

  @override
  String get onboardingHealthTitle => 'Health & limitations';

  @override
  String get onboardingHasDiseases =>
      'Do you have any medical condition or disease?';

  @override
  String get onboardingDiseasesHint => 'E.g.: Controlled hypertension';

  @override
  String get onboardingHasLimitations =>
      'Do you have any physical limitations?';

  @override
  String get onboardingLimitationsHint => 'E.g.: Right shoulder injury';

  @override
  String get onboardingActivityLevelTitle =>
      'What is your current physical activity level?';

  @override
  String get activitySedentary => 'Sedentary';

  @override
  String get activityLight => 'Light (1-3 days/week)';

  @override
  String get activityModerate => 'Moderate (3-5 days/week)';

  @override
  String get activityIntense => 'Intense (6-7 days/week)';

  @override
  String get activityAthlete => 'Athlete or heavy physical work';

  @override
  String get onboardingConfirmAnamnesisTitle => 'Review your anamnesis';

  @override
  String get summaryGoal => 'Goal';

  @override
  String get summaryDiseases => 'Conditions';

  @override
  String get summaryPhysicalLimitations => 'Physical limitations';

  @override
  String get summaryActivityLevel => 'Activity level';

  @override
  String get onboardingDurationTitle => 'Workout duration';

  @override
  String get onboardingDurationSubtitle => 'Between 30 and 180 minutes.';

  @override
  String get onboardingDurationMin => 'Minimum duration (minutes)';

  @override
  String get onboardingDurationMax => 'Maximum duration (minutes)';

  @override
  String get onboardingTrainingDaysTitle =>
      'How many days a week do you want to train?';

  @override
  String get onboardingTrainingDaysSubtitle => 'Between 1 and 7 days.';

  @override
  String suffixDays(int count) {
    return '$count days';
  }

  @override
  String get onboardingGymTimeTitle => 'What is your preferred workout time?';

  @override
  String get onboardingGymTimeSubtitle => 'Optional — you can skip this step.';

  @override
  String get onboardingCardioTitle =>
      'Do you want to include cardio in your workout?';

  @override
  String get onboardingCardioInclude =>
      'Include cardio at the end of the workout';

  @override
  String get onboardingTrainingFocusTitle => 'What is your training focus?';

  @override
  String get focusUpper => 'Upper body';

  @override
  String get focusLower => 'Lower body';

  @override
  String get focusFullBody => 'Full body';

  @override
  String get generateWorkoutButton => 'Generate my workout';

  @override
  String get generatingWorkoutWait => 'This may take a few minutes.';

  @override
  String get generatingWorkoutTimeout => 'This is taking longer than usual.';

  @override
  String get generatingWorkoutTimeoutDesc =>
      'You can go to the home screen — your workout will appear there as soon as it\'s ready.';

  @override
  String get generatingWorkoutGoHome => 'Go to home';

  @override
  String get thinkingStep0 => 'Analyzing your profile...';

  @override
  String get thinkingStep1 => 'Thinking about the best plan...';

  @override
  String get thinkingStep2 => 'Calculating sets and loads...';

  @override
  String get thinkingStep3 => 'Choosing the right exercises...';

  @override
  String get thinkingStep4 => 'Adjusting training volume...';

  @override
  String get thinkingStep5 => 'Aligning with your goal...';

  @override
  String get thinkingStep6 => 'Finalizing the details...';

  @override
  String get errOnboardingCannotSaveProfile =>
      'Could not save your profile. Please try again.';

  @override
  String get errOnboardingCannotSaveTerms =>
      'Could not accept the terms. Please try again.';

  @override
  String get errOnboardingCannotSavePassword =>
      'Could not save your password. Please try again.';

  @override
  String get errOnboardingCannotSaveAnamnesis =>
      'Could not save your anamnesis. Please try again.';

  @override
  String get errOnboardingCannotSavePrefs =>
      'Could not save your preferences. Please try again.';

  @override
  String get errOnboardingAnswerDisease =>
      'Answer whether you have any medical condition or disease.';

  @override
  String get errOnboardingDescribeDisease =>
      'Describe your conditions (or go back and answer No).';

  @override
  String get errOnboardingAnswerLimitation =>
      'Answer whether you have any physical limitations.';

  @override
  String get errOnboardingDescribeLimitation =>
      'Describe your physical limitations (or go back and answer No).';

  @override
  String get homeAppBarTitle => 'PersonalIA';

  @override
  String get subscriptionFreeTrial => 'Free trial active';

  @override
  String get subscriptionActive => 'Subscription active';

  @override
  String get subscriptionInactive => 'No active subscription';

  @override
  String subscriptionValidUntil(String date) {
    return 'Valid until $date';
  }

  @override
  String subscriptionNextCharge(String date) {
    return 'Next charge on $date';
  }

  @override
  String get subscriptionPaymentPending => 'Payment pending';

  @override
  String subscriptionGraceUntil(String store, String date) {
    return 'The charge was declined. Update your payment method on $store by $date to keep your access.';
  }

  @override
  String get subscriptionRenewalCanceled => 'Renewal canceled';

  @override
  String subscriptionAccessUntil(String date) {
    return 'Your access continues until $date.';
  }

  @override
  String get subscriptionSignupPrompt =>
      'Choose your plan in your device store.';

  @override
  String get subscriptionButton => 'Subscribe';

  @override
  String get dailyTipTitle => 'Tip of the day';

  @override
  String get errLoadWorkout => 'Could not load your workout.';

  @override
  String get noWorkoutIdleTitle => 'You don\'t have an active workout yet.';

  @override
  String get noWorkoutGeneratingTitle => 'Generating your workout...';

  @override
  String get noWorkoutGeneratingSubtitle =>
      'This may take a few minutes. It will appear here as soon as it\'s ready.';

  @override
  String get noWorkoutFailedTitle =>
      'We couldn\'t generate your workout right now.';

  @override
  String get noWorkoutFailedSubtitle =>
      'Our AI had a problem building the plan. Try again in a moment.';

  @override
  String get noWorkoutTimedOutTitle =>
      'Your workout is taking longer than usual.';

  @override
  String get noWorkoutTimedOutSubtitle =>
      'It will appear here as soon as it\'s ready.';

  @override
  String get btnSendingRequest => 'Sending request...';

  @override
  String get btnGenerating => 'Generating...';

  @override
  String get btnRetry => 'Try again';

  @override
  String get btnCheckAgain => 'Check again';

  @override
  String get errCannotStartGeneration =>
      'Could not start generation. Please try again.';

  @override
  String get workoutDoneToday => 'Workout completed today! ✅';

  @override
  String get workoutInProgress => 'Workout in progress';

  @override
  String get workoutStart => 'Start workout';

  @override
  String get workoutStatusInProgress => '● In progress';

  @override
  String workoutExerciseCount(int count, int total) {
    return '$count/$total exercises';
  }

  @override
  String get workoutRestDay => 'Today is a rest day. 😴';

  @override
  String get btnTrainAgain => 'Train again';

  @override
  String get btnContinueWorkout => 'Continue workout';

  @override
  String get btnSwitchWorkout => 'Switch workout';

  @override
  String get chooseWorkoutDayTitle => 'Which workout do you want to do today?';

  @override
  String exercisesCount(int n) {
    return '$n exercises';
  }

  @override
  String get errLoadTodayWorkout => 'Could not load today\'s workout.';

  @override
  String get progressWeight => 'Weight';

  @override
  String get progressHeight => 'Height';

  @override
  String get updateMeasuresTitle => 'Update measurements';

  @override
  String get weightLabel => 'Weight (kg)';

  @override
  String get heightLabel => 'Height (cm)';

  @override
  String get weightHint => 'e.g.: 85.5';

  @override
  String get heightHint => 'e.g.: 175';

  @override
  String get errSaveMeasures =>
      'Could not save measurements. Please try again.';

  @override
  String get errLoadProgress => 'Could not load your progress.';

  @override
  String get subscriptionAlreadyActive =>
      'Your subscription is already active ✅';

  @override
  String get errOpenPaymentPage => 'Could not open payment page.';

  @override
  String get errGeneratePayment =>
      'Could not generate payment. Please try again.';

  @override
  String get subscriptionRequiredTitle => 'Subscription required';

  @override
  String get subscriptionRequiredDesc =>
      'You need an active subscription to generate your workout.';

  @override
  String get btnNotNow => 'Not now';

  @override
  String get todayWorkoutTitle => 'Today\'s Workout';

  @override
  String get todayNoExercises => 'No exercises found for today.';

  @override
  String showCompleted(int n) {
    return 'Show completed ($n)';
  }

  @override
  String hideCompleted(int n) {
    return 'Hide completed ($n)';
  }

  @override
  String exerciseSwapped(String name) {
    return 'Swapped: $name';
  }

  @override
  String get exerciseCompleted => 'Completed';

  @override
  String get exerciseRunning => 'In progress';

  @override
  String exerciseSetsProgress(int done, int total) {
    return '$done/$total sets';
  }

  @override
  String get statGoal => 'Goal';

  @override
  String get statTime => 'Time';

  @override
  String get statLastTime => 'Last time';

  @override
  String get statSets => 'Sets';

  @override
  String get statReps => 'Reps';

  @override
  String get statRest => 'Rest';

  @override
  String get statLastWeight => 'Last weight';

  @override
  String get statLastObs => 'Last note';

  @override
  String get btnVideos => 'Videos';

  @override
  String get btnSwap => 'Swap';

  @override
  String get btnFinishWorkout => 'Finish workout';

  @override
  String get finishWorkoutTitle => 'Finish workout?';

  @override
  String get finishWorkoutConfirmMsg =>
      'There are still incomplete exercises. Do you want to finish anyway?';

  @override
  String get btnYesFinish => 'Yes, finish';

  @override
  String get exerciseInProgressTitle => 'Exercise in progress';

  @override
  String exerciseInProgressMsg(String current, String next) {
    return '\"$current\" is still in progress.\n\nDo you want to abandon it and start \"$next\"?';
  }

  @override
  String get btnYesSwap => 'Yes, swap';

  @override
  String get makePermanentTitle => 'Make swap permanent?';

  @override
  String makePermanentMsg(String original, String replacement) {
    return 'Do you want to replace \"$original\" with \"$replacement\" in your workout plan?';
  }

  @override
  String get btnThisTimeOnly => 'This time only';

  @override
  String get btnYesChangePlan => 'Yes, change plan';

  @override
  String get errChangePlan => 'Could not change the plan. Please try again.';

  @override
  String get workoutFinishedTitle => 'Workout finished! 🎉';

  @override
  String workoutSummaryLabel(String dayName) {
    return '📊 Summary — $dayName';
  }

  @override
  String get statDuration => '⏱️ Duration';

  @override
  String get statExercisesCompleted => '🏆 Exercises';

  @override
  String get statVolume => '⚖️ Volume';

  @override
  String get moodQuestion => 'How did you feel?';

  @override
  String get moodExhausted => 'Exhausted';

  @override
  String get moodOk => 'So-so';

  @override
  String get moodGood => 'Good / Performance ok';

  @override
  String get moodExcellent => 'Excellent / Surpassed my limits!';

  @override
  String get moodCustomLabel => 'Other emoji or feeling';

  @override
  String get moodCustomHelper => 'E.g.: 🥵 Destroyed!';

  @override
  String get btnGenerateCard => 'Generate workout card';

  @override
  String get btnFinishWithoutCard => 'Finish without card';

  @override
  String get currentWorkoutTitle => 'My plan';

  @override
  String get currentWorkoutNoWorkout => 'No active workout.';

  @override
  String get currentWorkoutPlanLabel => 'Your plan';

  @override
  String currentWorkoutDaysExercises(int days, int exercises) {
    return '$days training days · $exercises exercises';
  }

  @override
  String get errLoadCurrentWorkout => 'Could not load your workout.';

  @override
  String get dayRecovery => 'Recovery day';

  @override
  String exercisesCountLabel(int n) {
    return '$n exercises';
  }

  @override
  String exercisesCountWithCardio(int n) {
    return '$n exercises · with cardio';
  }

  @override
  String get swapExerciseTitle => 'Swap Exercise';

  @override
  String swapExerciseSearching(String name) {
    return 'Looking for alternatives for\n$name...';
  }

  @override
  String get swapExerciseError =>
      'Could not find alternatives.\nPlease try again later.';

  @override
  String get swapExerciseRetry => 'Try again';

  @override
  String get swapNoAlternatives => 'No alternatives found for this exercise.';

  @override
  String swapAltSeries(String n) {
    return '$n sets';
  }

  @override
  String get lastWorkoutTitle => 'History';

  @override
  String get reportsTitle => 'Reports';

  @override
  String get reportsYourReports => 'Your reports';

  @override
  String get reportLoadEvolution => 'Load progression';

  @override
  String get reportLoadEvolutionDesc =>
      'How much your loads increased per exercise';

  @override
  String get reportBody => 'Body measurements';

  @override
  String get reportBodyDesc => 'Weight, BMI and weigh-in history';

  @override
  String get reportVolume => 'Training volume';

  @override
  String get reportVolumeDesc => 'Estimated volume of each workout';

  @override
  String get reportFrequency => 'Frequency';

  @override
  String get reportFrequencyDesc => 'Monthly calendar and workouts per week';

  @override
  String get reportPlanPdf => 'Workout plan (PDF)';

  @override
  String get reportPlanPdfDesc => 'All days and exercises in your plan';

  @override
  String get errLoadWeeklySummary => 'Could not load the weekly summary.';

  @override
  String get weeklySummaryTitle => 'Weekly Summary';

  @override
  String get statWorkouts => 'Workouts';

  @override
  String get statTonnage => 'Tonnage';

  @override
  String tonnageEvolutionUp(String pct) {
    return '+$pct% tonnage vs. last week';
  }

  @override
  String tonnageEvolutionDown(String pct) {
    return '$pct% tonnage vs. last week';
  }

  @override
  String get assistantCameraError =>
      'Could not access camera/gallery. Check permissions.';

  @override
  String get assistantTakePhoto => 'Take a photo of the equipment';

  @override
  String get assistantChooseGallery => 'Choose from gallery';

  @override
  String get assistantTitle => 'Ask your questions';

  @override
  String get assistantSearchMachine => 'Search machine';

  @override
  String get assistantPhotoTooltip => 'Send equipment photo';

  @override
  String get assistantSendTooltip => 'Send';

  @override
  String get assistantInputHint => 'Write your question...';

  @override
  String get assistantVideoBtn => 'See exercise videos';

  @override
  String get assistantWelcome =>
      'Hi! 👋 I\'m the PersonalIA assistant. Ask me about training, exercises, nutrition or recovery — or send a photo of a gym machine and I\'ll tell you what exercise to do on it. 📸';

  @override
  String get editProfileTitle => 'Update my profile';

  @override
  String get editTrainingPrefsTitle => 'Training Preferences';

  @override
  String get errLoadProfile => 'Could not load your profile.';

  @override
  String get errLoadPrefs => 'Could not load your preferences.';

  @override
  String get profileFieldName => 'Name';

  @override
  String get profileFieldGender => 'Gender';

  @override
  String get profileFieldBirthDate => 'Date of birth';

  @override
  String get profileFieldWeight => 'Weight (kg)';

  @override
  String get profileFieldHeight => 'Height (cm)';

  @override
  String get profileFieldCpf => 'CPF (optional)';

  @override
  String get profileFieldPhone => 'Phone';

  @override
  String get profileFieldEmail => 'Email';

  @override
  String get profileGenderMale => 'Male';

  @override
  String get profileGenderFemale => 'Female';

  @override
  String get profileSelectDate => 'Select date';

  @override
  String get profilePhoneHelper =>
      'This is your WhatsApp number — it identifies your account.';

  @override
  String get profileEmailHelper =>
      'Email is your login and cannot be changed here.';

  @override
  String get profileSaved => 'Profile updated ✅';

  @override
  String get errSaveProfile => 'Could not save. Please try again.';

  @override
  String get errProfileName => 'Enter your name.';

  @override
  String get errProfileGender => 'Select your gender.';

  @override
  String get errProfileBirthDate => 'Enter your date of birth.';

  @override
  String get errProfileWeight => 'Enter your weight in kg.';

  @override
  String get errProfileHeight => 'Enter your height in cm.';

  @override
  String get errProfileCpf => 'CPF has 11 digits.';

  @override
  String get errProfileCpfInvalid =>
      'Invalid CPF. Please check the numbers you entered.';

  @override
  String get prefsFieldMinDuration => 'Minimum duration';

  @override
  String get prefsFieldMaxDuration => 'Maximum duration';

  @override
  String get prefsFieldDaysPerWeek => 'Days per week';

  @override
  String get prefsFieldFocus => 'Training focus';

  @override
  String get prefsFieldCardio => 'Cardio';

  @override
  String get prefsFieldGymTime => 'Preferred time';

  @override
  String get prefsSaved => 'Preferences saved ✅';

  @override
  String get errSavePrefs => 'Could not save preferences. Please try again.';

  @override
  String get errOnboardingDurationRange =>
      'Maximum duration must be greater than or equal to minimum.';

  @override
  String get errOnboardingChooseFocus => 'Choose your training focus.';

  @override
  String get errOnboardingGymTime => 'Invalid time. Use HH:MM (e.g.: 18:30).';

  @override
  String get restStatSeries => 'Sets';

  @override
  String get restStatReps => 'Reps';

  @override
  String get restStatRest => 'Rest';

  @override
  String get restStatLastWeight => 'Last weight';

  @override
  String get restStatLastObs => 'Last obs.';

  @override
  String get restBtnVideos => 'Videos';

  @override
  String get restBtnSwap => 'Swap';

  @override
  String get restFinishedTitle => 'Rest finished!';

  @override
  String get restInterExerciseMsg => 'Great work! Ready for the next exercise.';

  @override
  String get restBtnNextExercise => 'Next exercise';

  @override
  String get restSetFinishedMsg => 'Time for the next set!';

  @override
  String get restBtnLetsGo => 'Let\'s go!';

  @override
  String get restTimerDone => 'Done!';

  @override
  String get restBtnReset => 'Restart';

  @override
  String get restBtnStartInterExercise => 'Start inter-exercise rest';

  @override
  String get restBtnConfirmLastSet => 'Confirm last set';

  @override
  String get restBtnStartRest => 'Start rest';

  @override
  String get restExerciseDone => 'Exercise completed!';

  @override
  String get restWeightLabel => 'Weight used (kg)';

  @override
  String get restObservationLabel => 'Observation (optional)';

  @override
  String get restWeightHint => 'Enter weight to finish';

  @override
  String get restBtnFinishExercise => 'Finish exercise';

  @override
  String restLoadSuggestion(String weight) {
    return '🎯 Today\'s goal: $weight kg';
  }

  @override
  String get restLoadSuggestionUse => 'Use this weight';

  @override
  String restLoadSuggestionSemantics(String weight) {
    return 'Use suggested weight, $weight kilograms';
  }

  @override
  String get prCelebrationTitle => '🏆 New record!';

  @override
  String prCelebrationBody(String exercise, String weight, String delta) {
    return '$exercise · $weight kg (+$delta)';
  }

  @override
  String prCelebrationSemantics(String exercise, String weight, String delta) {
    return 'New record in $exercise: $weight kilograms, $delta kilograms above your previous best';
  }

  @override
  String get prCelebrationDismiss => 'Dismiss record notice';

  @override
  String prSummaryTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '🏆 $count records in this workout',
      one: '🏆 1 record in this workout',
    );
    return '$_temp0';
  }

  @override
  String prSummaryItem(String exercise, String weight, String delta) {
    return '$exercise · $weight kg (+$delta)';
  }

  @override
  String get restCardioLastTime => 'Last time';

  @override
  String get restCardioRunning => 'Running';

  @override
  String get restCardioTapToStart => 'Tap to start';

  @override
  String get restCardioPaused => 'Paused';

  @override
  String get restCardioDone => 'Done! ✅';

  @override
  String get restCardioGoalReached => 'Goal reached! 🎉';

  @override
  String get restBtnFinishCardio => 'Finish cardio';

  @override
  String get restBtnCardioDone => 'Cardio done!';

  @override
  String get historyEmpty => 'You haven\'t finished any workout yet.';

  @override
  String get errLoadHistory => 'Could not load history.';

  @override
  String get historyToday => 'Today';

  @override
  String get daySummaryExercises => 'exercises';

  @override
  String get daySummarySeries => 'sets';

  @override
  String get daySummaryCardio => 'cardio';

  @override
  String get dayHintTapForVideos => 'Tap an exercise to see execution videos.';

  @override
  String get dayRecoveryMsg => 'Recovery day — no exercises.';

  @override
  String get cardTitle => 'Workout Card';

  @override
  String get cardBtnRemovePhoto => 'Remove photo';

  @override
  String get cardBtnAddPhoto => 'Add photo';

  @override
  String get cardBtnChangePhoto => 'Change photo';

  @override
  String get cardBtnGenerating => 'Generating...';

  @override
  String get cardBtnShare => 'Share';

  @override
  String cardShareText(String dayName) {
    return 'Workout $dayName done! 💪 #PersonaliA';
  }

  @override
  String get cardStatExercises => 'Exercises';

  @override
  String get navHome => 'Home';

  @override
  String get navReports => 'Reports';

  @override
  String get navReferral => 'Refer';

  @override
  String get navMenu => 'Menu';

  @override
  String get navAssistantTooltip => 'Ask questions';

  @override
  String get referralTitle => 'Refer a Friend';

  @override
  String get referralNotEligible =>
      'You need an active subscription to refer friends.';

  @override
  String get referralYourCoupon => 'Your coupon';

  @override
  String get referralShareLink => 'Share link';

  @override
  String get errLoadReferral => 'Could not load.';

  @override
  String get storeUnavailable =>
      'The store is unavailable. Please try again later.';

  @override
  String get storeVerificationFailed =>
      'We could not verify the purchase. Restore it using the account that purchased the subscription.';

  @override
  String get storeAlreadyActive =>
      'You already have an active subscription. Wait until it expires before switching payment channels.';

  @override
  String get storePurchaseConfirmed =>
      'Subscription confirmed! Your access has been updated.';

  @override
  String get storeRestore => 'Restore purchases';

  @override
  String get storeManage => 'Manage store subscription';

  @override
  String storePricePerMonth(String price) {
    return '$price/month';
  }

  @override
  String storePricePerYear(String price) {
    return '$price/year';
  }

  @override
  String get storeTerms => 'Terms of use';

  @override
  String get storePrivacy => 'Privacy policy';

  @override
  String get restStatusRest => 'Rest';

  @override
  String get restStatusPaused => 'Rest paused';

  @override
  String get restNextSet => 'Next set';

  @override
  String get restBetweenSets => 'Rest between sets';

  @override
  String get restEndRest => 'End rest';

  @override
  String restNextNamed(String name) {
    return 'Next: $name';
  }

  @override
  String restActiveRecord(String name) {
    return 'In progress: $name. You can still edit this exercise below.';
  }

  @override
  String get restPause => 'Pause';

  @override
  String get restResume => 'Resume';

  @override
  String get workoutSavedLocally =>
      'Workout saved on this device. Upload will be retried when connected.';

  @override
  String get cancelWorkoutLabel => 'Cancel workout';

  @override
  String get cancelWorkoutMessage =>
      'Cancel this workout? All progress in this session will be removed, including records already synced.';

  @override
  String get cancelCompletedExerciseLabel => 'Cancel exercise';

  @override
  String get cancelCompletedExerciseMessage =>
      'Remove this completed exercise record? You can perform it again.';

  @override
  String get editExerciseLabel => 'Edit';

  @override
  String get workoutFeedbackLabel => 'Workout feedback (optional)';

  @override
  String get onboardingProfileFormTitle => 'Complete your profile';

  @override
  String get onboardingProfileFormSubtitle =>
      'These details are required to complete your registration and generate your workout.';

  @override
  String get onboardingProfileFormError =>
      'Check the highlighted fields to continue.';

  @override
  String get loginCreateAccount => 'Create account';

  @override
  String get onboardingBackToLogin => 'Back to login';

  @override
  String get onboardingBodyFormTitle => 'Your workout details';

  @override
  String onboardingProfileProgress(int step) {
    return 'Step $step of 2';
  }

  @override
  String get execBtnAnalyze => 'Analyze';

  @override
  String get execTitle => 'Form check';

  @override
  String get execConsentTitle => 'Before recording';

  @override
  String get execConsentBody =>
      'Your set video stays only on your phone and is deleted after 7 days. To generate the feedback we send only the measured result and a few frames of the recording for AI analysis — they are not stored.';

  @override
  String get execConsentAccept => 'Got it, continue';

  @override
  String get execFramingHint =>
      'Place your phone to your side, about 2–3 m away, with your whole body in frame.';

  @override
  String get execFramingOk => 'Framing ok! You can record.';

  @override
  String get execFramingBad =>
      'I can\'t see your whole body from the side yet.';

  @override
  String get execFramingHintFront =>
      'Place your phone facing you, about 2–3 m away, with your whole body in frame.';

  @override
  String get execFramingBadFront =>
      'I can\'t see your whole body from the front yet.';

  @override
  String get execStart => 'Record set';

  @override
  String get execStop => 'Stop';

  @override
  String execCountdown(int seconds) {
    return 'Starting in $seconds…';
  }

  @override
  String get execRecording => 'Recording — do your set';

  @override
  String execLiveReps(int count) {
    return '$count reps';
  }

  @override
  String get execAnalyzing => 'Analyzing your form…';

  @override
  String get execNoRepsTitle => 'I couldn\'t count any reps';

  @override
  String get execNoRepsBody =>
      'Record from the suggested position, with your whole body in frame, doing the full movement.';

  @override
  String get execTryAgain => 'Record again';

  @override
  String execScore(int score) {
    return 'Score $score';
  }

  @override
  String execRepsCount(int count) {
    return '$count reps';
  }

  @override
  String get execAiLoading => 'Your virtual coach is reviewing the frames…';

  @override
  String get execAiUnavailable =>
      'Couldn\'t get the AI comment right now — see the measured points below.';

  @override
  String get execIssuesTitle => 'Points to fix';

  @override
  String get execNoIssues => 'No issues measured. Great job! 💪';

  @override
  String get execSee => 'View';

  @override
  String execRepsList(String reps) {
    return 'Reps $reps';
  }

  @override
  String execMeasured(String measured, String target) {
    return 'Measured: $measured · target $target';
  }

  @override
  String execUnclear(String reps) {
    return 'I couldn\'t see reps $reps clearly. Film with your whole body in frame, from the suggested position.';
  }

  @override
  String execFatigue(int pct, int rep) {
    return 'Range of motion dropped $pct% from rep $rep — a sign of fatigue.';
  }

  @override
  String get execIssueDepth => 'Depth';

  @override
  String get execIssueTrunkLean => 'Torso leaning forward';

  @override
  String get execIssueHeelLift => 'Heels lifting';

  @override
  String get execIssueTempo => 'Fast descent';

  @override
  String get execExtraIssue => 'Spotted by AI';

  @override
  String get execCameraError =>
      'Couldn\'t open the camera. Check the app\'s camera permission.';

  @override
  String get execSwitchCamera => 'Switch camera';

  @override
  String get commonLoading => 'Loading';

  @override
  String get reportPdfGenerating => 'Generating PDF...';

  @override
  String get reportPdfError => 'Couldn\'t generate the PDF. Please try again.';

  @override
  String get reportPdfDownload => 'Download PDF';

  @override
  String get reportLoadError =>
      'Couldn\'t load the report. Pull down to try again.';

  @override
  String get reportEmptyDefault => 'There\'s no data for this report yet.';

  @override
  String get reportSummary => 'Summary';

  @override
  String get reportLoadEmpty =>
      'Log your exercise loads during workouts to track your progress here.';

  @override
  String get reportStatExercises => 'Exercises';

  @override
  String get reportStatImproved => 'Improved';

  @override
  String get reportStatEntries => 'Entries';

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
      other: '$count entries',
      one: '1 entry',
    );
    return '$first → $last · best $best · $_temp0';
  }

  @override
  String get reportBodyToday => 'Today';

  @override
  String get reportBodyWeight => 'Weight';

  @override
  String get reportBodyHeight => 'Height';

  @override
  String get reportBodyBmi => 'BMI';

  @override
  String reportBodyBmiCategory(String category) {
    return 'BMI: $category';
  }

  @override
  String get reportBodyWeightEvolution => 'Weight progress';

  @override
  String reportBodyWeightLost(String amount) {
    return '📉 $amount kg down since your first weigh-in';
  }

  @override
  String reportBodyWeightGained(String amount) {
    return '📈 $amount kg up since your first weigh-in';
  }

  @override
  String get reportBodyWeightStable =>
      'Weight stable since your first weigh-in';

  @override
  String get reportBodyChartHint =>
      'Once you have two or more weigh-ins, your progress chart shows up here.';

  @override
  String get reportBodyHistory => 'Weigh-in history';

  @override
  String get reportVolumeEmpty =>
      'Log your loads during workouts to see the tonnage lifted in each session.';

  @override
  String get reportVolumeTonnage => 'Tonnage';

  @override
  String get reportVolumeTonnageDesc => 'Load × sets × reps for each workout';

  @override
  String get reportVolumeTotal => 'Total';

  @override
  String get reportVolumeAverage => 'Avg/workout';

  @override
  String get reportVolumeBest => 'Best workout';

  @override
  String get reportVolumePerWorkout => 'Per workout';

  @override
  String reportVolumeLastN(int count) {
    return 'Last $count workouts';
  }

  @override
  String get reportVolumeWorkouts => 'Workouts';

  @override
  String get reportVolumeWorkoutFallback => 'Workout';

  @override
  String reportVolumeSessionDetail(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercises',
      one: '1 exercise',
    );
    return '$date · $_temp0';
  }

  @override
  String get reportFreqDaysTrained => 'Days trained';

  @override
  String get reportFreqLastMonth => 'Last month';

  @override
  String get reportFreqAvgWeek => 'Avg/week';

  @override
  String get reportFreqSamePace => '💪 Same pace as last month';

  @override
  String reportFreqMoreDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more days',
      one: '1 more day',
    );
    return '💪 $_temp0 than last month';
  }

  @override
  String reportFreqFewerDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fewer days',
      one: '1 fewer day',
    );
    return '$_temp0 than last month — let\'s get back on track!';
  }

  @override
  String get reportFreqPerWeek => 'Workouts per week';

  @override
  String get reportFreqLast8Weeks => 'Last 8 weeks';

  @override
  String reportCalendarDayTrained(int day) {
    return 'Day $day, trained';
  }

  @override
  String reportCalendarDayRest(int day) {
    return 'Day $day';
  }

  @override
  String videoSheetTitle(String exercise) {
    return 'Videos — $exercise';
  }

  @override
  String get videoSheetEmpty => 'No videos found.';

  @override
  String get videoSheetError => 'Couldn\'t load videos.';

  @override
  String get videoSheetFallbackTitle => 'Video';

  @override
  String get restAlarmTitle => '⏱️ Rest is over!';

  @override
  String restAlarmBody(String exercise) {
    return 'Time for your next set of $exercise 💪';
  }

  @override
  String get restAlarmChannelName => 'Rest finished';

  @override
  String get restAlarmChannelDesc =>
      'Alerts you when the rest between sets is over';

  @override
  String get passwordShow => 'Show password';

  @override
  String get passwordHide => 'Hide password';

  @override
  String get commonIncrease => 'Increase';

  @override
  String get commonDecrease => 'Decrease';

  @override
  String get commonPlay => 'Play';

  @override
  String get commonPause => 'Pause';

  @override
  String get execVideoTimeline => 'Video timeline. Tap to jump to a moment.';

  @override
  String get updateRequiredTitle => 'Update PersonaliA';

  @override
  String get updateRequiredBody =>
      'This version is no longer supported. Update from the store to keep training — your data is safe.';

  @override
  String get updateRecommendedTitle => 'New version available';

  @override
  String get updateRecommendedBody =>
      'Update to get the latest improvements and fixes.';

  @override
  String get updateNow => 'Update';

  @override
  String get updateLater => 'Not now';

  @override
  String get offlineBanner =>
      'You\'re offline. Your workout keeps going and syncs when you\'re back online.';

  @override
  String get liveActivityHintMessage =>
      'Turn on Live Activities to see the rest timer on your Lock Screen and Dynamic Island.';

  @override
  String get liveActivityHintDismiss => 'Don\'t show again';

  @override
  String planProgressCompletion(int percent) {
    return '$percent% of the plan done';
  }

  @override
  String get planProgressAdherence => 'Attendance';

  @override
  String planProgressExpected(int expected) {
    String _temp0 = intl.Intl.pluralLogic(
      expected,
      locale: localeName,
      other: '$expected workouts expected so far',
      one: '1 workout expected so far',
    );
    return '$_temp0';
  }

  @override
  String get planProgressNotStarted =>
      'The cycle starts with your first completed workout.';

  @override
  String planProgressDaysRemaining(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left in the cycle',
      one: '1 day left in the cycle',
    );
    return '$_temp0';
  }

  @override
  String get planProgressRenewed =>
      'Subscription renewed: you can generate a new plan.';

  @override
  String planProgressGenerationsLeft(int remaining, int limit) {
    return '$remaining of $limit generations left this month';
  }

  @override
  String get newPlanButton => 'Generate new plan';

  @override
  String get newPlanGenerating => 'Generating your new plan…';

  @override
  String get newPlanFailed =>
      'Couldn\'t generate the new plan. Your current plan was kept.';

  @override
  String get newPlanConfirmTitle => 'Generate a new plan?';

  @override
  String get newPlanConfirmBody =>
      'Your current plan will be replaced and the cycle workout count starts over.';

  @override
  String get newPlanConfirmAction => 'Generate';

  @override
  String get newPlanLimitReached =>
      'You\'ve reached the limit of 3 plans generated this month.';

  @override
  String get newPlanLocked =>
      'Your plan is in progress. A new plan unlocks when you finish the 3-month cycle or renew your subscription.';

  @override
  String get errLoadPlanProgress => 'Couldn\'t load your plan progress.';

  @override
  String tonnageEvolutionSamePeriodUp(String pct) {
    return '+$pct% tonnage vs. the same period last week';
  }

  @override
  String tonnageEvolutionSamePeriodDown(String pct) {
    return '$pct% tonnage vs. the same period last week';
  }

  @override
  String homeGreeting(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'morning': 'Good morning',
      'afternoon': 'Good afternoon',
      'other': 'Good evening',
    });
    return '$_temp0';
  }

  @override
  String homeGreetingWithName(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get homeTodayOverline => 'Today\'s workout';

  @override
  String get homeViewPlan => 'View plan';

  @override
  String homeExercisesDone(int done, int total) {
    return '$done of $total exercises done';
  }

  @override
  String get homeDoneChip => 'Workout done';

  @override
  String get homeDoneMessage => 'Nice work. Now it\'s time to recover.';

  @override
  String get homeRestOverline => 'Rest day';

  @override
  String get homeRestTitle => 'Rest day';

  @override
  String homeRestMessage(String next) {
    return 'Rest is part of training too. Tomorrow: $next.';
  }

  @override
  String get homeRestMessageNoNext => 'Rest is part of training too.';

  @override
  String get homeRestTrainAnyway => 'Train anyway';

  @override
  String get homeWeekTitle => 'Your week';

  @override
  String homeWeekCount(int done, int goal) {
    return '$done of $goal workouts';
  }

  @override
  String homeWeekPlanWeek(int week, int total) {
    return 'Week $week of $total of your plan';
  }

  @override
  String get homeWeekPlanNotStarted =>
      'Your plan starts with your first workout';

  @override
  String get homeWeekPlanDone => 'Plan completed';

  @override
  String homeWeekSemantics(int done, int goal) {
    return 'Your week: $done of $goal workouts. Tap to see frequency.';
  }

  @override
  String homeWeekDayDone(String weekday) {
    return '$weekday: workout done';
  }

  @override
  String homeWeekDayPending(String weekday) {
    return '$weekday: no workout';
  }

  @override
  String homeWeekDayMissed(String weekday) {
    return '$weekday: missed workout';
  }

  @override
  String homeWeekDayRest(String weekday) {
    return '$weekday: rest day';
  }

  @override
  String homeWeekDayToday(String day) {
    return '$day, today';
  }

  @override
  String get homeTipReadMore => 'Read more';

  @override
  String get homeTipReadLess => 'Read less';

  @override
  String get homeCycleDoneOverline => 'Cycle completed';

  @override
  String homeCycleDoneTitle(int weeks) {
    return 'You completed all $weeks weeks!';
  }

  @override
  String get homeCycleDoneBody => 'Create a new plan to keep progressing.';

  @override
  String get homeLockedTitle => 'Subscribe to unlock your workouts';

  @override
  String get homeLockedBody =>
      'Your plan is still saved. Subscribe to keep training with it.';

  @override
  String get homeLockedOverline => 'Subscription';

  @override
  String get homeErrorHint => 'Check your connection and try again.';

  @override
  String get homeLoadingSemantics => 'Loading your workout';

  @override
  String subscriptionTrialEndsSoon(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Your free trial ends in $days days',
      one: 'Your free trial ends tomorrow',
    );
    return '$_temp0';
  }

  @override
  String get subscriptionTrialEndsToday => 'Your free trial ends today';

  @override
  String get subscriptionTrialEndsSoonBody => 'Subscribe to keep your plan.';

  @override
  String get planMenuTooltip => 'More plan options';

  @override
  String get planMenuRegenerate => 'Generate another plan';

  @override
  String get planMenuDownloadPdf => 'Download plan as PDF';

  @override
  String get newPlanLockedShort =>
      'Unlocks when the cycle ends or your subscription renews';

  @override
  String planProgressWeek(int week, int total) {
    return 'Week $week of $total';
  }

  @override
  String planProgressCount(int done, int total) {
    return '$done of $total workouts';
  }

  @override
  String planAdherenceLevel(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'good': 'Great',
      'ok': 'Fair',
      'other': 'Low',
    });
    return '$_temp0';
  }

  @override
  String planAdherenceSummary(String label, int pct, String level) {
    return '$label: $pct% · $level';
  }

  @override
  String get newPlanGeneratingHint =>
      'This may take a few minutes. We\'ll let you know when it\'s ready.';

  @override
  String get weeklyCompareNotYet =>
      'The comparison with last week shows up after your 2nd workout.';

  @override
  String weeklyWorkoutsValue(int done, int total) {
    return '$done of $total';
  }

  @override
  String reportBodyUpdatedAt(String date) {
    return 'Updated on $date';
  }

  @override
  String get reportBodyEmptyHint =>
      'Add your weight and height to track your progress.';

  @override
  String get measuresPurposeNote =>
      'We only use your measurements to tailor your workouts and reports.';

  @override
  String get measuresUpdateButton => 'Update measurements';

  @override
  String get menuSectionTraining => 'Training';

  @override
  String get menuSectionAccount => 'Account';

  @override
  String get menuReplayTour => 'Replay app tour';

  @override
  String get tourNextButton => 'Next';

  @override
  String get tourDoneButton => 'Done';

  @override
  String get tourSkipButton => 'Skip';

  @override
  String tourStepCounter(int current, int total) {
    return '$current of $total';
  }

  @override
  String get tourHomeTitle => 'Home';

  @override
  String get tourHomeBody =>
      'Your workout of the day and this week\'s progress are here.';

  @override
  String get tourReportsTitle => 'Reports';

  @override
  String get tourReportsBody =>
      'Track your progress: frequency, loads, volume and body measurements.';

  @override
  String get tourMenuTitle => 'Menu';

  @override
  String get tourMenuBody =>
      'History, preferences, profile, subscription, appearance and language are here.';

  @override
  String get tourAssistantTitle => 'Assistant';

  @override
  String get tourAssistantBody =>
      'Ask about exercises and machines whenever you want. You can also send a photo of a machine.';

  @override
  String get menuReplayWorkoutTour => 'Workout tutorial';

  @override
  String get tourHelpTooltip => 'View tutorial';

  @override
  String get workoutTourExecuteTitle => 'Start the exercise';

  @override
  String get workoutTourExecuteBody =>
      'Tap the exercise to open execution: sets, timer and weight.';

  @override
  String get workoutTourSwapTitle => 'Swap the exercise';

  @override
  String get workoutTourSwapBody =>
      'No machine or prefer another? Swap it for an alternative.';

  @override
  String get executionTourSetsTitle => 'Sets';

  @override
  String get executionTourSetsBody =>
      'Each set shows here. Mark each one when you finish it.';

  @override
  String get executionTourTimerTitle => 'Rest timer';

  @override
  String get executionTourTimerBody =>
      'Tap to start or pause the rest between sets.';

  @override
  String get executionTourWeightTitle => 'Weight used';

  @override
  String get executionTourWeightBody =>
      'Enter the load for this set. It shows as a reference in your next workout.';

  @override
  String get menuReplayExecutionTour => 'Execution tutorial';

  @override
  String get tutorialExecutionTitle => 'Execution tutorial';

  @override
  String get tutorialExecutionNotice =>
      'This is an example to learn how the screen works. Nothing is saved.';

  @override
  String get tutorialSampleExercise => 'Bench press (example)';

  @override
  String get menuSectionApp => 'App';

  @override
  String get menuSubscription => 'Subscription';

  @override
  String menuSubscriptionActive(String date) {
    return 'Active · renews on $date';
  }

  @override
  String get menuSubscriptionActiveNoDate => 'Active';

  @override
  String menuSubscriptionTrial(String date) {
    return 'Free trial · until $date';
  }

  @override
  String menuSubscriptionPending(String date) {
    return 'Payment pending · update by $date';
  }

  @override
  String menuSubscriptionCanceled(String date) {
    return 'Renewal canceled · access until $date';
  }

  @override
  String get menuSubscriptionInactive => 'No active subscription';

  @override
  String get onboardingAgeBlockedTitle =>
      'PersonaliA isn\'t available for your age';

  @override
  String get onboardingAgeBlockedBody =>
      'That\'s why we can\'t continue your sign-up. When you log out, we\'ll delete the account you just created and the information you entered.';

  @override
  String get onboardingAgeBlockedExit => 'Log out';

  @override
  String get onboardingAgeBlockedExiting => 'Logging out…';

  @override
  String get onboardingAgeBlockedDone => 'Your account has been deleted.';

  @override
  String get onboardingGuardianConsent =>
      'I\'m under 18 and my parents or guardians know I use PersonaliA. I\'ll train with guidance from a gym professional.';

  @override
  String get onboardingGuardianConsentAnnounce =>
      'New confirmation required for people under 18.';

  @override
  String get onboardingGuardianConsentRequired =>
      'Check your parents\' or guardians\' confirmation to continue.';

  @override
  String get healthRedFlagNotice =>
      'PersonaliA doesn\'t replace medical advice. If you\'re pregnant, have a heart condition, had recent surgery or feel severe pain, talk to a health professional before training.';

  @override
  String get editProfileBirthDateInvalid =>
      'This date of birth can\'t be used. Check it and try again.';

  @override
  String get paywallTitle => 'Your AI personal trainer, every gym day';

  @override
  String paywallPlanSummary(String days, String focus, String minutes) {
    return 'All set to build your plan: ${days}x/week · $focus · $minutes min';
  }

  @override
  String get paywallBenefitPlan => 'A 12-week plan made for you';

  @override
  String get paywallBenefitCamera => 'Form check using your camera';

  @override
  String get paywallBenefitAssistant => 'Assistant and gym machine scanner';

  @override
  String get paywallBenefitReports => 'Reports on your progress';

  @override
  String get paywallPlanMonthly => 'Monthly';

  @override
  String get paywallPlanYearly => 'Yearly';

  @override
  String paywallPriceMonthly(String price) {
    return '$price/month';
  }

  @override
  String paywallPriceYearly(String price) {
    return '$price/year';
  }

  @override
  String paywallYearlyPerMonth(String price) {
    return '≈ $price/month';
  }

  @override
  String paywallYearlySave(String percent) {
    return 'Save $percent%';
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
  String get paywallCtaTrial => 'Start 7-day free trial';

  @override
  String paywallCtaMonthly(String price) {
    return 'Subscribe for $price/month';
  }

  @override
  String paywallCtaYearly(String price) {
    return 'Subscribe for $price/year';
  }

  @override
  String paywallTrialToday(String zero) {
    return 'Today: $zero';
  }

  @override
  String paywallTrialThenMonthly(String date, String price) {
    return 'Starting $date: $price/month';
  }

  @override
  String paywallTrialThenYearly(String date, String price) {
    return 'Starting $date: $price/year';
  }

  @override
  String paywallTrialCompactMonthly(String zero, String price) {
    return 'Today: $zero · then $price/month';
  }

  @override
  String paywallTrialCompactYearly(String zero, String price) {
    return 'Today: $zero · then $price/year';
  }

  @override
  String get paywallRenewalNoticeIos =>
      'Renews automatically. Cancel at least 24 hours before the period ends in Settings > Subscriptions.';

  @override
  String get paywallRenewalNoticeAndroid =>
      'Renews automatically. Cancel anytime in Google Play > Subscriptions.';

  @override
  String get paywallLoading => 'Loading plans';

  @override
  String get paywallLoadError => 'We couldn\'t load the plans right now.';

  @override
  String get paywallOffline => 'You\'re offline. Connect to see the plans.';

  @override
  String get paywallVerifying => 'Confirming your subscription…';

  @override
  String get paywallVerifyDelayedTitle => 'We couldn\'t confirm it yet.';

  @override
  String get paywallVerifyDelayedBody =>
      'Your purchase is recorded in the store. Try again in a moment.';

  @override
  String get paywallVerifyRetry => 'Try again';

  @override
  String get paywallPendingTitle => 'Waiting for approval';

  @override
  String get paywallPendingBody =>
      'As soon as the purchase is approved, we\'ll unlock your workout. You don\'t need to buy again.';

  @override
  String get paywallPendingOk => 'Got it';

  @override
  String get paywallRestoreNone =>
      'No subscription found on this store account.';

  @override
  String get paywallClose => 'Close plans';

  @override
  String get homeNeverSubscribedTitle =>
      'Your personalized workout is one step away';

  @override
  String get homeNeverSubscribedBody =>
      'Choose a plan and we\'ll build your workout right away.';

  @override
  String get homeNeverSubscribedCta => 'See plans';

  @override
  String get homePendingTitle => 'Waiting for purchase approval';

  @override
  String get homePendingBody =>
      'Once it\'s approved, we\'ll unlock your workout.';

  @override
  String get homePendingCheck => 'Check now';

  @override
  String get homePendingStill => 'The purchase is still waiting for approval.';

  @override
  String subscriptionTrialRenewsOn(String date) {
    return 'Your subscription starts on $date';
  }

  @override
  String subscriptionTrialRenewsBody(String store) {
    return 'You can cancel anytime in $store.';
  }

  @override
  String menuSubscriptionStoreTrial(String date) {
    return 'Free trial · billing starts $date';
  }

  @override
  String get menuSubscriptionPurchasePending => 'Waiting for approval';
}
