import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personalia_app/features/home/data/app_api.dart';
import 'package:personalia_app/features/onboarding/data/age_block_store.dart';
import 'package:personalia_app/features/onboarding/data/onboarding_api.dart';
import 'package:personalia_app/features/onboarding/presentation/profile_form_step.dart';
import 'package:personalia_app/features/onboarding/state/onboarding_controller.dart';
import 'package:personalia_app/l10n/app_localizations.dart';

class _JsonAdapter implements HttpClientAdapter {
  _JsonAdapter(this._handler);
  final (int, Object?) Function(RequestOptions options) _handler;
  RequestOptions? lastRequest;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastRequest = options;
    final (status, body) = _handler(options);
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _Api extends OnboardingApi {
  _Api() : super(Dio());
  final calls = <String>[];
  int statusCalls = 0;
  OnboardingStatus? statusResult;
  bool? accepted;
  String? cpf;
  bool? guardian;
  Exception? profileError;
  Exception? termsError;

  @override
  Future<OnboardingStatus> getStatus() async {
    statusCalls++;
    return statusResult ??
        OnboardingStatus(
          profile: OnboardingProfile(),
          disclaimerAccepted: false,
          anamnesis: null,
          trainingPreferences: null,
          nextStep: 'PROFILE',
          completed: false,
        );
  }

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
    calls.add('profile');
    if (profileError != null) throw profileError!;
  }

  @override
  Future<void> acceptDisclaimer({
    required bool accepted,
    String? cpf,
    bool guardianAcknowledged = false,
  }) async {
    calls.add('terms');
    this.accepted = accepted;
    this.cpf = cpf;
    guardian = guardianAcknowledged;
    if (termsError != null) throw termsError!;
  }

  @override
  Future<void> saveTrainingPreferences({
    required int minTrainingDuration,
    required int maxTrainingDuration,
    required int trainingDaysPerWeek,
    required bool wantsCardio,
    required String trainingFocus,
    String? preferredGymTime,
  }) async {
    calls.add('prefs');
  }
}

class _StubAppApi extends AppApi {
  _StubAppApi() : super(Dio());
  int generateCalls = 0;
  GenerationStart startResult = GenerationStart.limitReached;

  @override
  Future<GenerationStart> generateWorkout({String? language}) async {
    generateCalls++;
    return startResult;
  }
}

const _userA = 'user-a';

/// Mesma regra do [AgeBlockStore] real: a marca tem dono e marca alheia é apagada.
class _BlockStore extends AgeBlockStore {
  String? owner;
  bool get blocked => owner != null;
  set blocked(bool value) => owner = value ? _userA : null;
  @override
  Future<bool> isBlockedFor(String? userId) async {
    if (owner == null) return false;
    if (userId != null && owner == userId) return true;
    owner = null;
    return false;
  }

  @override
  Future<void> markBlocked(String userId) async => owner = userId;
  @override
  Future<void> clear() async => owner = null;
}

final _today = DateTime(2026, 12, 2);

void main() {
  OnboardingController build(
    _Api api, [
    _BlockStore? store,
    String? userId = _userA,
  ]) => OnboardingController(
    api,
    AppApi(Dio()),
    ageBlockStore: store ?? _BlockStore(),
    readUserId: () async => userId,
    clock: () => _today,
  );

  Future<bool> submit(
    OnboardingController c,
    DateTime birthDate, {
    bool accepted = true,
    bool guardian = false,
  }) => c.submitProfileForm(
    name: 'Test User',
    gender: 'Masculino',
    birthDate: birthDate,
    weight: 80,
    height: 180,
    email: 'test@example.com',
    accepted: accepted,
    guardianAcknowledged: guardian,
  );

  test('adult: no CPF sent and terms required before any HTTP call', () async {
    final api = _Api();
    final c = build(api);
    expect(await submit(c, DateTime(1990, 3, 15), accepted: false), isFalse);
    expect(c.state.fieldErrors, contains('accepted'));
    expect(api.calls, isEmpty);
    expect(await submit(c, DateTime(1990, 3, 15)), isTrue);
    expect(api.calls, ['profile', 'terms']);
    expect(api.cpf, isNull);
    expect(api.guardian, isFalse);
    expect(c.state.step, OnboardingStep.mainGoal);
    c.dispose();
  });

  test(
    '16-17 needs the guardian checkbox; it is sent only for minors',
    () async {
      final api = _Api();
      final c = build(api);
      // 17 anos, aniversário de 18 amanhã.
      final minor = DateTime(2008, 12, 3);
      expect(await submit(c, minor), isFalse);
      expect(
        c.state.fieldErrors['guardian'],
        'onboardingGuardianConsentRequired',
      );
      expect(api.calls, isEmpty);
      expect(await submit(c, minor, guardian: true), isTrue);
      expect(api.guardian, isTrue);
      // 18 hoje: adulto não precisa do aceite (a tela só envia `true` com o checkbox
      // visível; o controller não descarta o aceite pedido pelo backend).
      final adultApi = _Api();
      final adult = build(adultApi);
      expect(await submit(adult, DateTime(2008, 12, 2)), isTrue);
      expect(adultApi.guardian, isFalse);
      c.dispose();
      adult.dispose();
    },
  );

  test(
    'AGE_BELOW_MINIMUM from the backend blocks and persists the flag',
    () async {
      final api = _Api()..profileError = const AgeBelowMinimumException();
      final store = _BlockStore();
      final c = build(api, store);
      // A data local é "adulta": só o backend decide o bloqueio.
      expect(await submit(c, DateTime(1990, 1, 1)), isFalse);
      expect(c.state.ageBlocked, isTrue);
      expect(store.blocked, isTrue);
      expect(api.calls, ['profile']);
      c.dispose();
    },
  );

  test('a generic 400 does not block', () async {
    final api = _Api()
      ..profileError = OnboardingValidationException({'birthDate': 'invalid'});
    final store = _BlockStore();
    final c = build(api, store);
    expect(await submit(c, DateTime(1990, 1, 1)), isFalse);
    expect(c.state.ageBlocked, isFalse);
    expect(store.blocked, isFalse);
    c.dispose();
  });

  test('GUARDIAN_ACK_REQUIRED shows the guardian error', () async {
    final api = _Api()..termsError = const GuardianAckRequiredException();
    final c = build(api);
    expect(await submit(c, DateTime(2009, 1, 1), guardian: true), isFalse);
    expect(
      c.state.fieldErrors['guardian'],
      'onboardingGuardianConsentRequired',
    );
    c.dispose();
  });

  group('OnboardingApi contract 1.1.0', () {
    test(
      'maps 400 AGE_BELOW_MINIMUM, GUARDIAN_ACK_REQUIRED, and generic 400',
      () async {
        OnboardingApi apiWith(int status, Object? body) {
          final dio = Dio(BaseOptions(baseUrl: 'https://test.local'))
            ..httpClientAdapter = _JsonAdapter((_) => (status, body));
          return OnboardingApi(dio);
        }

        await expectLater(
          apiWith(400, {
            'code': 'AGE_BELOW_MINIMUM',
            'minAge': 16,
            'errors': {'birthDate': 'too young'},
          }).updateProfile(
            name: 'Ana',
            gender: 'Feminino',
            birthDate: '01/01/2015',
            weight: 50,
            height: 155,
            email: 'ana@example.com',
          ),
          throwsA(isA<AgeBelowMinimumException>()),
        );

        await expectLater(
          apiWith(400, {
            'code': 'GUARDIAN_ACK_REQUIRED',
            'errors': {'guardianAcknowledged': 'required'},
          }).acceptDisclaimer(accepted: true),
          throwsA(isA<GuardianAckRequiredException>()),
        );

        await expectLater(
          apiWith(400, {
            'errors': {'birthDate': 'invalid date'},
          }).updateProfile(
            name: 'Ana',
            gender: 'Feminino',
            birthDate: '99/99/1990',
            weight: 50,
            height: 155,
            email: 'ana@example.com',
          ),
          throwsA(isA<OnboardingValidationException>()),
        );
      },
    );

    test(
      'acceptDisclaimer omits empty cpf and false guardianAcknowledged',
      () async {
        final adapter = _JsonAdapter((_) => (200, {'accepted': true}));
        final dio = Dio(BaseOptions(baseUrl: 'https://test.local'))
          ..httpClientAdapter = adapter;
        final api = OnboardingApi(dio);

        await api.acceptDisclaimer(
          accepted: true,
          cpf: '',
          guardianAcknowledged: false,
        );
        expect(adapter.lastRequest?.data, {'accepted': true});

        await api.acceptDisclaimer(accepted: true, guardianAcknowledged: true);
        expect(adapter.lastRequest?.data, {
          'accepted': true,
          'guardianAcknowledged': true,
        });
      },
    );
  });

  group('OnboardingController resume and paywall routing', () {
    test(
      'resume restores ageBlocked directly from store without calling API',
      () async {
        final api = _Api();
        final store = _BlockStore()..blocked = true;
        final c = build(api, store);

        await c.resume();

        expect(c.state.resumed, isTrue);
        expect(c.state.ageBlocked, isTrue);
        expect(api.statusCalls, 0);
        c.dispose();
      },
    );

    test(
      'another account on the same device is never trapped by the flag',
      () async {
        final store = _BlockStore()..blocked = true; // marcada para user-a
        final api = _Api();
        final other = build(api, store, 'user-b');
        await other.resume();
        expect(other.state.ageBlocked, isFalse);
        expect(api.statusCalls, 1);
        // A marca alheia é descartada.
        expect(store.blocked, isFalse);
        other.dispose();
      },
    );

    test('without a session the flag never blocks', () async {
      final store = _BlockStore()..blocked = true;
      final c = build(_Api(), store, null);
      await c.resume();
      expect(c.state.ageBlocked, isFalse);
      c.dispose();
    });

    test(
      'AGE_BELOW_MINIMUM marks the flag for the current account only',
      () async {
        final api = _Api()..profileError = const AgeBelowMinimumException();
        final store = _BlockStore();
        final c = build(api, store, 'user-c');
        expect(await submit(c, DateTime(1990, 1, 1)), isFalse);
        expect(store.owner, 'user-c');
        c.dispose();
      },
    );

    test(
      'resume maps legacy DISCLAIMER_CPF and unknown nextStep to profile',
      () async {
        for (final nextStep in ['DISCLAIMER_CPF', 'FUTURE_UNKNOWN_STEP']) {
          final api = _Api()
            ..statusResult = OnboardingStatus(
              profile: OnboardingProfile(name: 'Ana', email: 'ana@example.com'),
              disclaimerAccepted: false,
              guardianAcknowledged: true,
              anamnesis: null,
              trainingPreferences: null,
              nextStep: nextStep,
              completed: false,
            );
          final c = build(api);
          await c.resume();
          expect(
            c.state.step,
            OnboardingStep.name,
            reason: 'nextStep=$nextStep',
          );
          expect(c.state.guardianAcknowledged, isTrue);
          c.dispose();
        }
      },
    );

    test('submitTrainingPreferences skips paywall when user has paid/allowlisted access', () async {
      final api = _Api();
      final appApi = _StubAppApi();
      final c = OnboardingController(
        api,
        appApi,
        ageBlockStore: _BlockStore(),
        hasPaidAccess: (_) async => true,
        clock: () => _today,
      );
      c.state = const OnboardingState(
        email: 'demo@apple.com',
        minTrainingDuration: 45,
        maxTrainingDuration: 60,
        trainingDaysPerWeek: 4,
        wantsCardio: false,
        trainingFocus: 'corpo_todo',
      );

      expect(await c.submitTrainingPreferences(), isTrue);
      await pumpEventQueue();
      expect(appApi.generateCalls, 1);
      expect(c.state.step, isNot(OnboardingStep.paywall));
      c.dispose();
    });

    test('submitTrainingPreferences opens paywall with onboarding source when no paid access', () async {
      final api = _Api();
      final appApi = _StubAppApi();
      final c = OnboardingController(
        api,
        appApi,
        ageBlockStore: _BlockStore(),
        hasPaidAccess: (_) async => false,
        clock: () => _today,
      );
      c.state = const OnboardingState(
        email: 'new@example.com',
        minTrainingDuration: 45,
        maxTrainingDuration: 60,
        trainingDaysPerWeek: 4,
        wantsCardio: false,
        trainingFocus: 'corpo_todo',
      );

      expect(await c.submitTrainingPreferences(), isTrue);
      expect(appApi.generateCalls, 0);
      expect(c.state.step, OnboardingStep.paywall);
      expect(c.state.paywallSource, paywallSourceOnboarding);
      c.dispose();
    });
  });

  for (final language in ['pt', 'en', 'es']) {
    testWidgets(
      'form has no CPF and shows the guardian card for minors ($language)',
      (tester) async {
        final api = _Api();
        final controller = OnboardingController(
          api,
          AppApi(Dio()),
          ageBlockStore: _BlockStore(),
        );
        controller.state = const OnboardingState(
          name: 'Test User',
          gender: 'Masculino',
          weight: 80,
          height: 180,
          email: 'test@example.com',
          resumed: true,
        ).copyWith(birthDate: DateTime(1990, 3, 15));
        final container = ProviderContainer(
          overrides: [
            onboardingControllerProvider.overrideWith((ref) => controller),
            minUserAgeProvider.overrideWithValue(16),
          ],
        );
        final l = lookupAppLocalizations(Locale(language));
        try {
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: MaterialApp(
                locale: Locale(language),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: const ProfileFormStep(),
              ),
            ),
          );
          expect(find.text(l.onboardingProfileFormTitle), findsOneWidget);
          expect(find.byType(CheckboxListTile), findsNothing);
          final button = find.widgetWithText(ElevatedButton, l.continuar);
          await tester.tap(button);
          await tester.pumpAndSettle();
          expect(find.text(l.onboardingBodyFormTitle), findsOneWidget);
          expect(
            find.byWidgetPredicate(
              (w) =>
                  w is TextField &&
                  w.decoration?.labelText == l.profileFieldCpf,
            ),
            findsNothing,
          );
          // Termos desmarcados: Continuar desabilitado.
          expect(tester.widget<ElevatedButton>(button).onPressed, isNull);
          expect(find.byKey(const Key('guardian-consent')), findsNothing);

          // Data de 17 anos: aparece o card dos responsáveis e trava o Continuar.
          final birthDate = find.byWidgetPredicate(
            (w) =>
                w is TextField &&
                w.decoration?.labelText == l.profileFieldBirthDate,
          );
          final now = DateTime.now();
          final minor = DateTime(now.year - 17, now.month, now.day);
          String two(int v) => v.toString().padLeft(2, '0');
          await tester.ensureVisible(birthDate);
          await tester.enterText(
            birthDate,
            '${two(minor.day)}${two(minor.month)}${minor.year}',
          );
          await tester.pumpAndSettle();
          expect(find.byKey(const Key('guardian-consent')), findsOneWidget);
          expect(find.text(l.onboardingGuardianConsent), findsOneWidget);

          final terms = find.widgetWithText(
            CheckboxListTile,
            l.disclaimerCheckbox,
          );
          await tester.scrollUntilVisible(
            terms,
            200,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.tap(terms);
          await tester.pump();
          expect(tester.widget<ElevatedButton>(button).onPressed, isNull);
          final guardian = find.widgetWithText(
            CheckboxListTile,
            l.onboardingGuardianConsent,
          );
          await tester.ensureVisible(guardian);
          await tester.tap(guardian);
          await tester.pump();
          expect(tester.widget<ElevatedButton>(button).onPressed, isNotNull);

          await tester.tap(button);
          await tester.pumpAndSettle();
          expect(api.calls, ['profile', 'terms']);
          expect(api.cpf, isNull);
          expect(api.guardian, isTrue);
          expect(controller.state.step, OnboardingStep.mainGoal);
        } finally {
          await tester.pumpWidget(const SizedBox.shrink());
          container.dispose();
        }
      },
    );
  }

  testWidgets(
    'changing birthDate from minor to adult hides and unchecks guardian consent',
    (tester) async {
      final api = _Api();
      final controller = OnboardingController(
        api,
        AppApi(Dio()),
        ageBlockStore: _BlockStore(),
      );
      final now = DateTime.now();
      final minor = DateTime(now.year - 17, now.month, now.day);
      final adult = DateTime(now.year - 25, now.month, now.day);
      controller.state = const OnboardingState(
        name: 'Test User',
        gender: 'Masculino',
        weight: 80,
        height: 180,
        email: 'test@example.com',
        resumed: true,
      ).copyWith(birthDate: minor);
      final container = ProviderContainer(
        overrides: [
          onboardingControllerProvider.overrideWith((ref) => controller),
          minUserAgeProvider.overrideWithValue(16),
        ],
      );
      final l = lookupAppLocalizations(const Locale('pt'));
      String two(int v) => v.toString().padLeft(2, '0');
      try {
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(
              locale: Locale('pt'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: ProfileFormStep(),
            ),
          ),
        );
        final button = find.widgetWithText(ElevatedButton, l.continuar);
        await tester.tap(button);
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('guardian-consent')), findsOneWidget);
        final guardian = find.widgetWithText(
          CheckboxListTile,
          l.onboardingGuardianConsent,
        );
        await tester.scrollUntilVisible(
          guardian,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(guardian);
        await tester.pump();
        expect(tester.widget<CheckboxListTile>(guardian).value, isTrue);

        // Switch to 25 years old: guardian card disappears.
        final birthDate = find.byWidgetPredicate(
          (w) =>
              w is TextField &&
              w.decoration?.labelText == l.profileFieldBirthDate,
        );
        await tester.scrollUntilVisible(
          birthDate,
          -200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.enterText(
          birthDate,
          '${two(adult.day)}${two(adult.month)}${adult.year}',
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('guardian-consent')), findsNothing);

        // Switch back to 17: guardian checkbox must be unchecked.
        await tester.enterText(
          birthDate,
          '${two(minor.day)}${two(minor.month)}${minor.year}',
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('guardian-consent')), findsOneWidget);
        expect(tester.widget<CheckboxListTile>(guardian).value, isFalse);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        container.dispose();
      }
    },
  );

  testWidgets(
    'GUARDIAN_ACK_REQUIRED from backend surfaces guardian consent even when local date did not show it',
    (tester) async {
      final api = _Api()..termsError = const GuardianAckRequiredException();
      final controller = OnboardingController(
        api,
        AppApi(Dio()),
        ageBlockStore: _BlockStore(),
      );
      final now = DateTime.now();
      // Device thinks user turned 18 today (adult locally), but backend (different timezone)
      // still sees 17 and rejects with GUARDIAN_ACK_REQUIRED.
      controller.state = const OnboardingState(
        name: 'Test User',
        gender: 'Masculino',
        weight: 80,
        height: 180,
        email: 'test@example.com',
        disclaimerAccepted: true,
        resumed: true,
      ).copyWith(birthDate: DateTime(now.year - 18, now.month, now.day));
      final container = ProviderContainer(
        overrides: [
          onboardingControllerProvider.overrideWith((ref) => controller),
          minUserAgeProvider.overrideWithValue(16),
        ],
      );
      final l = lookupAppLocalizations(const Locale('pt'));
      try {
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(
              locale: Locale('pt'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: ProfileFormStep(),
            ),
          ),
        );
        final button = find.widgetWithText(ElevatedButton, l.continuar);
        await tester.tap(button);
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('guardian-consent')), findsNothing);

        await tester.tap(button);
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('guardian-consent')), findsOneWidget);
        expect(find.text(l.onboardingGuardianConsentRequired), findsOneWidget);
        expect(tester.widget<ElevatedButton>(button).onPressed, isNull);

        // User checks the surfaced guardian card and resubmits → sends guardianAcknowledged: true.
        api.termsError = null;
        final guardian = find.widgetWithText(
          CheckboxListTile,
          l.onboardingGuardianConsent,
        );
        await tester.scrollUntilVisible(
          guardian,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(guardian);
        await tester.pump();
        expect(tester.widget<ElevatedButton>(button).onPressed, isNotNull);

        await tester.tap(button);
        await tester.pumpAndSettle();
        expect(api.guardian, isTrue);
        expect(controller.state.step, OnboardingStep.mainGoal);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        container.dispose();
      }
    },
  );
}
