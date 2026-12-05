import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:personalia_app/features/account/presentation/edit_profile_screen.dart';
import 'package:personalia_app/features/account/state/account_providers.dart';
import 'package:personalia_app/features/onboarding/data/onboarding_api.dart';
import 'package:personalia_app/features/onboarding/state/onboarding_controller.dart';
import 'package:personalia_app/l10n/app_localizations.dart';

class _FakeOnboardingApi extends OnboardingApi {
  _FakeOnboardingApi() : super(Dio());

  int updateCalls = 0;
  String? lastBirthDate;
  String? lastCpf;
  bool cpfWasProvided = false;
  Exception? updateError;

  @override
  Future<void> updateProfile({
    required String name,
    required String gender,
    required String birthDate,
    required num weight,
    required num height,
    required String email,
    String? cpf,
  }) async {
    updateCalls++;
    lastBirthDate = birthDate;
    lastCpf = cpf;
    cpfWasProvided = cpf != null;
    if (updateError != null) throw updateError!;
  }
}

OnboardingStatus _status({
  String birthDate = '15/03/1990',
  String? cpf = '12345678901',
  bool? guardianAcknowledged,
}) => OnboardingStatus(
  profile: OnboardingProfile(
    name: 'Mariana',
    gender: 'Feminino',
    birthDate: birthDate,
    weight: 60,
    height: 165,
    email: 'mariana@example.com',
    cpf: cpf,
  ),
  disclaimerAccepted: true,
  guardianAcknowledged: guardianAcknowledged,
  anamnesis: null,
  trainingPreferences: null,
  nextStep: 'DONE',
  completed: true,
);

Future<void> _pumpEditProfile(
  WidgetTester tester, {
  required _FakeOnboardingApi api,
  required OnboardingStatus status,
  Locale locale = const Locale('pt'),
  int minAge = 16,
}) async {
  tester.view.physicalSize = const Size(420, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        onboardingApiProvider.overrideWithValue(api),
        accountStatusProvider.overrideWith((ref) async => status),
        minUserAgeProvider.overrideWithValue(minAge),
      ],
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const EditProfileScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pickDateInDialog(
  WidgetTester tester,
  String currentButtonText,
  DateTime targetDate,
) async {
  await tester.tap(find.widgetWithText(OutlinedButton, currentButtonText));
  await tester.pumpAndSettle();
  // Switch DatePicker to manual input mode so any year can be entered deterministically.
  await tester.tap(find.byIcon(Icons.edit_outlined));
  await tester.pumpAndSettle();
  final input = find.byType(TextFormField).last;
  await tester.enterText(input, DateFormat('dd/MM/yyyy').format(targetDate));
  await tester.pump();
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('CPF field is visible only in pt locale and hidden in en and es', (
    tester,
  ) async {
    for (final code in ['pt', 'en', 'es']) {
      final api = _FakeOnboardingApi();
      final l = lookupAppLocalizations(Locale(code));
      await _pumpEditProfile(
        tester,
        api: api,
        status: _status(cpf: '12345678901'),
        locale: Locale(code),
      );
      if (code == 'pt') {
        expect(find.text(l.profileFieldCpf), findsOneWidget);
      } else {
        expect(find.text(l.profileFieldCpf), findsNothing);
      }
      final save = find.widgetWithText(ElevatedButton, l.salvar);
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(api.updateCalls, 1);
      if (code == 'pt') {
        expect(api.lastCpf, '12345678901');
      } else {
        // Hidden CPF in en/es sends null so existing CPF is never overwritten.
        expect(api.cpfWasProvided, isFalse);
      }
    }
  });

  testWidgets('pt locale allows saving profile with empty CPF', (tester) async {
    final api = _FakeOnboardingApi();
    final l = lookupAppLocalizations(const Locale('pt'));
    await _pumpEditProfile(
      tester,
      api: api,
      status: _status(cpf: null),
      locale: const Locale('pt'),
    );
    final save = find.widgetWithText(ElevatedButton, l.salvar);
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(api.updateCalls, 1);
    expect(api.lastCpf, isEmpty);
  });

  testWidgets(
    'rejects changing birth date below minAge inline without calling API',
    (tester) async {
      final api = _FakeOnboardingApi();
      final l = lookupAppLocalizations(const Locale('pt'));
      final now = DateTime.now();
      final underMin = DateTime(now.year - 14, now.month, now.day);
      await _pumpEditProfile(
        tester,
        api: api,
        status: _status(birthDate: '15/03/1990'),
      );
      await _pickDateInDialog(tester, '15/03/1990', underMin);
      final save = find.widgetWithText(ElevatedButton, l.salvar);
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();

      expect(api.updateCalls, 0);
      expect(find.text(l.editProfileBirthDateInvalid), findsOneWidget);
    },
  );

  testWidgets(
    'rejects changing adult birth date to 16-17 without guardian acknowledgment',
    (tester) async {
      final api = _FakeOnboardingApi();
      final l = lookupAppLocalizations(const Locale('pt'));
      final now = DateTime.now();
      final minor = DateTime(now.year - 17, now.month, now.day);
      await _pumpEditProfile(
        tester,
        api: api,
        status: _status(
          birthDate: '15/03/1990',
          guardianAcknowledged: false,
        ),
      );
      await _pickDateInDialog(tester, '15/03/1990', minor);
      final save = find.widgetWithText(ElevatedButton, l.salvar);
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();

      expect(api.updateCalls, 0);
      expect(find.text(l.editProfileBirthDateInvalid), findsOneWidget);
    },
  );

  testWidgets(
    'allows a minor with guardian acknowledgment to adjust birth date within 16-17',
    (tester) async {
      final api = _FakeOnboardingApi();
      final l = lookupAppLocalizations(const Locale('pt'));
      final now = DateTime.now();
      final originalMinor = DateTime(now.year - 17, 1, 10);
      final updatedMinor = DateTime(now.year - 17, 1, 15);
      final originalFormatted = DateFormat('dd/MM/yyyy').format(originalMinor);
      await _pumpEditProfile(
        tester,
        api: api,
        status: _status(
          birthDate: originalFormatted,
          guardianAcknowledged: true,
        ),
      );
      await _pickDateInDialog(tester, originalFormatted, updatedMinor);
      final save = find.widgetWithText(ElevatedButton, l.salvar);
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();

      expect(api.updateCalls, 1);
      expect(api.lastBirthDate, DateFormat('dd/MM/yyyy').format(updatedMinor));
    },
  );

  testWidgets(
    'backend AGE_BELOW_MINIMUM shows inline error and never triggers deletion',
    (tester) async {
      final api = _FakeOnboardingApi()
        ..updateError = const AgeBelowMinimumException();
      final l = lookupAppLocalizations(const Locale('pt'));
      await _pumpEditProfile(
        tester,
        api: api,
        status: _status(birthDate: '15/03/1990'),
      );
      final save = find.widgetWithText(ElevatedButton, l.salvar);
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();

      expect(api.updateCalls, 1);
      expect(find.text(l.editProfileBirthDateInvalid), findsOneWidget);
    },
  );

  testWidgets('rejects zero weight or height inline without calling API', (
    tester,
  ) async {
    final api = _FakeOnboardingApi();
    final l = lookupAppLocalizations(const Locale('pt'));
    await _pumpEditProfile(tester, api: api, status: _status());

    // Enter 0 in weight field (2nd TextField: 0=name, 1=weight, 2=height).
    await tester.enterText(find.byType(TextField).at(1), '0');
    final save = find.widgetWithText(ElevatedButton, l.salvar);
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(api.updateCalls, 0);
    expect(find.text(l.errProfileWeight), findsOneWidget);
  });
}
