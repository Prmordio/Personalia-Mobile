import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:personalia_app/core/billing/store_billing_controller.dart';
import 'package:personalia_app/core/locale/locale_controller.dart';
import 'package:personalia_app/core/remote_config/feature_flags.dart';
import 'package:personalia_app/core/theme/theme_mode_controller.dart';
import 'package:personalia_app/features/account/state/account_providers.dart';
import 'package:personalia_app/features/auth/state/biometric_login_service.dart';
import 'package:personalia_app/features/home/data/app_api.dart';
import 'package:personalia_app/features/home/presentation/home_screen.dart';
import 'package:personalia_app/features/home/state/feature_access.dart';
import 'package:personalia_app/features/home/state/workout_generation_controller.dart';
import 'package:personalia_app/features/menu/presentation/menu_screen.dart';
import 'package:personalia_app/features/onboarding/data/onboarding_api.dart';
import 'package:personalia_app/features/onboarding/presentation/age_blocked_screen.dart';
import 'package:personalia_app/features/onboarding/state/age_block_exit.dart';
import 'package:personalia_app/features/reports/data/reports_api.dart';
import 'package:personalia_app/features/workout/state/active_workout_session.dart';
import 'package:personalia_app/features/workout/state/completed_workout_session.dart';
import 'package:personalia_app/features/workout/state/workout_session_cache.dart';
import 'package:personalia_app/l10n/app_localizations.dart';
import 'package:personalia_app/l10n/app_localizations_pt.dart';

class _MemoryStore implements WorkoutCacheStore {
  final values = <String, String>{};
  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> write(String key, String value) async => values[key] = value;
}

class _MemoryPrefs implements ThemePreferenceStore, LocalePreferenceStore {
  @override
  Future<String?> read() async => null;
  @override
  Future<void> write(String value) async {}
}

class _NoBiometrics extends Fake implements BiometricLoginService {
  @override
  Future<bool> isEnabled() async => false;
  @override
  Future<bool> canEnable() async => false;
}

class _FakeBilling extends StoreBillingController {
  _FakeBilling({this.refreshResult = false, StoreBillingState? initial})
    : super(Dio(), () {}) {
    if (initial != null) state = initial;
  }

  bool refreshResult;
  int refreshCalls = 0;

  @override
  Future<bool> refreshStatus() async {
    refreshCalls++;
    if (refreshResult) state = state.copyWith(pending: false);
    return refreshResult;
  }
}

class _FakeAppApi extends AppApi {
  _FakeAppApi() : super(Dio());
  int generateCalls = 0;

  @override
  Future<GenerationStart> generateWorkout({String? language}) async {
    generateCalls++;
    return GenerationStart.started;
  }

  @override
  Future<String> getGenerationStatus() async => 'running';

  @override
  Future<CurrentWorkout?> getCurrentWorkout() async => null;
}

OnboardingStatus _accountStatus() => OnboardingStatus(
  profile: OnboardingProfile(name: 'Ramon', email: 'ramon@example.com'),
  disclaimerAccepted: true,
  anamnesis: null,
  trainingPreferences: null,
  nextStep: 'DONE',
  completed: true,
);

List<Override> _homeOverrides({
  required SubscriptionInfo subscription,
  required _FakeBilling billing,
  required _FakeAppApi appApi,
  CurrentWorkout? workout,
  bool unlimited = false,
}) => [
  appApiProvider.overrideWithValue(appApi),
  currentWorkoutProvider.overrideWith((ref) async => workout),
  todayWorkoutProvider.overrideWith(
    (ref) async => TodayWorkout(
      isRest: false,
      dayName: 'A',
      focusLabel: 'Superior',
      exercises: const [],
    ),
  ),
  subscriptionProvider.overrideWith((ref) async => subscription),
  unlimitedAccessProvider.overrideWith((ref) async => unlimited),
  storeBillingProvider.overrideWith((ref) => billing),
  planProgressProvider.overrideWith(
    (ref) async => PlanProgress.fromJson({'hasPlan': workout != null}),
  ),
  todayTipProvider.overrideWith(
    (ref) async => DailyTip(categoria: null, texto: null),
  ),
  accountStatusProvider.overrideWith((ref) async => _accountStatus()),
  weeklySummaryProvider.overrideWith(
    (ref) async => WeeklySummary.fromJson(const {}),
  ),
  frequencyReportProvider.overrideWith(
    (ref) async => FrequencyReport.fromJson(const {}),
  ),
  workoutSessionCacheProvider.overrideWithValue(
    WorkoutSessionCache(_MemoryStore(), () async => null),
  ),
  activeWorkoutSessionProvider.overrideWith((ref) => null),
  completedWorkoutSessionProvider.overrideWith((ref) => null),
  biometricLoginServiceProvider.overrideWithValue(_NoBiometrics()),
  localeProvider.overrideWith((ref) => LocaleController(_MemoryPrefs())),
  workoutGenerationProvider.overrideWith(
    (ref) => WorkoutGenerationController(
      appApi,
      onWorkoutReady: () {},
      pollInterval: Duration.zero,
      maxPollAttempts: 1,
    ),
  ),
];

void main() {
  final l = AppLocalizationsPt();

  group('HomeScreen store trial and pending states', () {
    testWidgets(
      'shows neverSubscribed card when user has no plan and no subscription',
      (tester) async {
        final billing = _FakeBilling();
        final appApi = _FakeAppApi();
        await tester.pumpWidget(
          ProviderScope(
            overrides: _homeOverrides(
              subscription: SubscriptionInfo(isValid: false, isFreeTrial: false),
              billing: billing,
              appApi: appApi,
            ),
            child: const MaterialApp(
              locale: Locale('pt'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: HomeScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(l.homeNeverSubscribedTitle), findsOneWidget);
        expect(find.text(l.homeNeverSubscribedCta), findsOneWidget);
        expect(find.text(l.generateWorkoutButton), findsNothing);
      },
    );

    testWidgets(
      'shows PurchasePendingCard for remote storeState=pending and checks status on tap',
      (tester) async {
        final billing = _FakeBilling(refreshResult: false);
        final appApi = _FakeAppApi();
        await tester.pumpWidget(
          ProviderScope(
            overrides: _homeOverrides(
              subscription: SubscriptionInfo(
                isValid: false,
                isFreeTrial: false,
                provider: 'apple',
                storeState: 'pending',
              ),
              billing: billing,
              appApi: appApi,
            ),
            child: const MaterialApp(
              locale: Locale('pt'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: HomeScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(l.homePendingTitle), findsOneWidget);
        expect(find.text(l.homePendingCheck), findsOneWidget);

        // Still pending → snackbar and no generation started.
        await tester.tap(find.byKey(const Key('home-pending-check')));
        await tester.pumpAndSettle();
        expect(billing.refreshCalls, 1);
        expect(find.text(l.homePendingStill), findsOneWidget);
        expect(appApi.generateCalls, 0);

        // Now approved → starts workout generation automatically (no plan yet).
        billing.refreshResult = true;
        await tester.tap(find.byKey(const Key('home-pending-check')));
        await tester.pumpAndSettle();
        expect(billing.refreshCalls, 2);
        expect(appApi.generateCalls, 1);
      },
    );

    testWidgets(
      'shows storeTrialRenewing banner within 3 days with formatted date and store name',
      (tester) async {
        final endsAt = DateTime.now().add(const Duration(days: 2));
        final billing = _FakeBilling();
        final appApi = _FakeAppApi();
        await tester.pumpWidget(
          ProviderScope(
            overrides: _homeOverrides(
              subscription: SubscriptionInfo(
                isValid: true,
                isFreeTrial: false,
                provider: 'apple',
                storeState: 'active',
                dueDate: endsAt,
                storeTrial: StoreTrialInfo(
                  endsAt: endsAt,
                  willRenew: true,
                  productId: 'personalia_monthly',
                ),
              ),
              billing: billing,
              appApi: appApi,
            ),
            child: const MaterialApp(
              locale: Locale('pt'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: HomeScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final expectedDate = DateFormat.MMMd('pt').format(endsAt.toLocal());
        expect(
          find.text(l.subscriptionTrialRenewsOn(expectedDate)),
          findsOneWidget,
        );
        expect(
          find.text(l.subscriptionTrialRenewsBody('App Store')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'shows canceled banner when storeTrial has willRenew=false within 3 days',
      (tester) async {
        final endsAt = DateTime.now().add(const Duration(days: 1));
        final billing = _FakeBilling();
        final appApi = _FakeAppApi();
        await tester.pumpWidget(
          ProviderScope(
            overrides: _homeOverrides(
              subscription: SubscriptionInfo(
                isValid: true,
                isFreeTrial: false,
                provider: 'google',
                storeState: 'canceled',
                storeTrial: StoreTrialInfo(
                  endsAt: endsAt,
                  willRenew: false,
                  productId: 'personalia_monthly',
                ),
              ),
              billing: billing,
              appApi: appApi,
            ),
            child: const MaterialApp(
              locale: Locale('pt'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: HomeScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(l.subscriptionRenewalCanceled), findsOneWidget);
      },
    );
  });

  group('MenuScreen subscription subtitles', () {
    Future<void> pumpMenu(
      WidgetTester tester,
      SubscriptionInfo subscription, {
      bool localPending = false,
    }) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            subscriptionProvider.overrideWith((ref) async => subscription),
            storeBillingProvider.overrideWith(
              (ref) => _FakeBilling(
                initial: StoreBillingState(pending: localPending),
              ),
            ),
            featureFlagsProvider.overrideWithValue(const FeatureFlags()),
            themeModeProvider.overrideWith(
              (ref) => ThemeModeController(_MemoryPrefs()),
            ),
            localeProvider.overrideWith(
              (ref) => LocaleController(_MemoryPrefs()),
            ),
            biometricLoginServiceProvider.overrideWithValue(_NoBiometrics()),
          ],
          child: const MaterialApp(
            locale: Locale('pt'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: MenuScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('shows storeTrial renewing subtitle', (tester) async {
      final endsAt = DateTime(2026, 12, 9, 12);
      await pumpMenu(
        tester,
        SubscriptionInfo(
          isValid: true,
          isFreeTrial: false,
          provider: 'apple',
          storeState: 'active',
          storeTrial: StoreTrialInfo(endsAt: endsAt, willRenew: true),
        ),
      );
      final expectedDate = DateFormat.MMMd('pt').format(endsAt.toLocal());
      expect(
        find.text(l.menuSubscriptionStoreTrial(expectedDate)),
        findsOneWidget,
      );
    });

    testWidgets('shows canceled subtitle when storeTrial willRenew is false', (
      tester,
    ) async {
      final endsAt = DateTime(2026, 12, 9, 12);
      await pumpMenu(
        tester,
        SubscriptionInfo(
          isValid: true,
          isFreeTrial: false,
          provider: 'google',
          storeState: 'canceled',
          storeTrial: StoreTrialInfo(endsAt: endsAt, willRenew: false),
        ),
      );
      expect(find.textContaining('Renovação cancelada'), findsOneWidget);
    });

    testWidgets('shows pending subtitle when purchase is awaiting approval', (
      tester,
    ) async {
      await pumpMenu(
        tester,
        SubscriptionInfo(
          isValid: false,
          isFreeTrial: false,
          provider: 'apple',
          storeState: 'pending',
        ),
      );
      expect(find.text(l.menuSubscriptionPurchasePending), findsOneWidget);
    });

    testWidgets('shows inactive subtitle when never subscribed', (
      tester,
    ) async {
      await pumpMenu(
        tester,
        SubscriptionInfo(isValid: false, isFreeTrial: false),
      );
      expect(find.text(l.menuSubscriptionInactive), findsOneWidget);
    });
  });

  group('AgeBlockedScreen', () {
    for (final deleted in [true, false]) {
      testWidgets(
        'is non-poppable, hides minAge number, and exits cleanly (deleted=$deleted)',
        (tester) async {
          var exited = 0;
          final fakeExit = AgeBlockExit(
            onboardingCompleted: () async => !deleted,
            deleteAccount: () async => exited++,
            logout: () async => exited++,
            clearBlock: () async {},
          );
          await tester.pumpWidget(
            ProviderScope(
              overrides: [ageBlockExitProvider.overrideWithValue(fakeExit)],
              child: const MaterialApp(
                locale: Locale('pt'),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: AgeBlockedScreen(),
              ),
            ),
          );
          await tester.pumpAndSettle();

          final popScope = tester.widget<PopScope>(find.byType(PopScope));
          expect(popScope.canPop, isFalse);
          expect(find.text(l.onboardingAgeBlockedTitle), findsOneWidget);
          expect(find.text(l.onboardingAgeBlockedBody), findsOneWidget);
          expect(find.textContaining('16'), findsNothing);

          await tester.tap(find.byKey(const Key('age-blocked-exit')));
          // Spinner keeps animating until the router redirects away in production.
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 100));
          expect(exited, 1);
          expect(
            find.text(l.onboardingAgeBlockedDone),
            deleted ? findsOneWidget : findsNothing,
          );
        },
      );
    }
  });
}
