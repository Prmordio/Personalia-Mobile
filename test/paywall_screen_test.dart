import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:personalia_app/core/billing/store_billing_controller.dart';
import 'package:personalia_app/core/billing/store_offers.dart';
import 'package:personalia_app/core/connectivity/connectivity.dart';
import 'package:personalia_app/features/paywall/presentation/paywall_screen.dart';
import 'package:personalia_app/l10n/app_localizations.dart';

class _FakeBilling extends StoreBillingController {
  _FakeBilling(StoreBillingState initial) : super(Dio(), () {}) {
    state = initial;
  }
  int initCalls = 0;
  int retryCalls = 0;
  int restoreCalls = 0;
  StorePlanOffer? boughtOffer;

  void emit(StoreBillingState next) => state = next;

  @override
  Future<void> initialize() async {
    initCalls++;
  }

  @override
  Future<void> buy(StorePlanOffer offer) async {
    boughtOffer = offer;
  }

  @override
  Future<void> retryVerification() async {
    retryCalls++;
  }

  @override
  Future<void> restore() async {
    restoreCalls++;
  }

  @override
  void acknowledge() {}
}

StorePlanOffer _offer(String id, double price, {required bool eligible}) {
  final text = 'R\$ ${price.toStringAsFixed(2).replaceAll('.', ',')}';
  return StorePlanOffer(
    productId: id,
    purchase: ProductDetails(
      id: id,
      title: id,
      description: id,
      price: text,
      rawPrice: price,
      currencyCode: 'BRL',
    ),
    price: text,
    rawPrice: price,
    currencyCode: 'BRL',
    trialEligible: eligible,
  );
}

StoreBillingState _plans({required bool eligible}) => StoreBillingState(
  canPurchase: true,
  offers: [
    _offer('personalia_monthly', 24.9, eligible: eligible),
    _offer('personalia_yearly', 199.9, eligible: eligible),
  ],
);

final _freeWords = RegExp(r'gr[aá]tis|\bfree\b', caseSensitive: false);

/// Todo texto visível na árvore (Text, RichText e rótulos de semântica).
Iterable<String> _allText(WidgetTester tester) sync* {
  for (final w in tester.widgetList(find.byType(RichText))) {
    yield (w as RichText).text.toPlainText();
  }
  for (final w in tester.widgetList(find.byType(Text))) {
    final t = w as Text;
    yield t.data ?? t.textSpan?.toPlainText() ?? '';
  }
}

Future<void> _pump(
  WidgetTester tester,
  StoreBillingState state, {
  String language = 'pt',
  double textScale = 1,
  Size size = const Size(390, 844),
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        storeBillingProvider.overrideWith((ref) => _FakeBilling(state)),
        isOnlineProvider.overrideWith((ref) => Stream.value(true)),
      ],
      child: MaterialApp(
        locale: Locale(language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: PaywallScreen(
          source: 'onboarding',
          summary: const PaywallSummary(
            daysPerWeek: 4,
            focusLabel: 'Corpo todo',
            minutes: 60,
          ),
          onPurchased: () {},
          onDismiss: () {},
          onPending: () {},
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

void _expectInsideScreen(WidgetTester tester, Finder finder, Size size) {
  expect(finder, findsOneWidget);
  final rect = tester.getRect(finder);
  expect(rect.top, greaterThanOrEqualTo(0));
  expect(rect.bottom, lessThanOrEqualTo(size.height));
  expect(rect.left, greaterThanOrEqualTo(0));
  expect(rect.right, lessThanOrEqualTo(size.width));
  expect(finder.hitTestable(), findsOneWidget);
}

void main() {
  for (final language in ['pt', 'en', 'es']) {
    group('PaywallScreen ($language)', () {
      testWidgets('eligible: trial CTA and billing lines', (tester) async {
        await _pump(tester, _plans(eligible: true), language: language);
        final l = lookupAppLocalizations(Locale(language));
        expect(find.text(l.paywallCtaTrial), findsOneWidget);
        expect(find.byKey(const Key('paywall-billing-0')), findsOneWidget);
        expect(_allText(tester).any(_freeWords.hasMatch), isTrue);
      });

      final noTrialStates = <String, StoreBillingState>{
        'ineligible': _plans(eligible: false),
        'loading': const StoreBillingState(loading: true, busy: true),
        'error': const StoreBillingState(error: 'storeUnavailable'),
        'already active': const StoreBillingState(error: 'storeAlreadyActive'),
        'verifying': _plans(eligible: false)
            .copyWith(verifying: true, busy: true),
        'verify delayed': _plans(eligible: false)
            .copyWith(verifyDelayed: true, error: 'storeVerificationFailed'),
      };
      for (final MapEntry(key: name, value: state) in noTrialStates.entries) {
        testWidgets('$name: never mentions free', (tester) async {
          await _pump(tester, state, language: language);
          final hits = _allText(tester).where(_freeWords.hasMatch).toList();
          expect(hits, isEmpty, reason: hits.join(' | '));
          expect(find.byKey(const Key('paywall-billing-0')), findsNothing);
        });
      }
    });
  }

  for (final eligible in [true, false]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('390x844 at ${scale}x font keeps CTA and "Agora não" visible '
          '(eligible: $eligible)', (tester) async {
        const size = Size(390, 844);
        await _pump(
          tester,
          _plans(eligible: eligible),
          textScale: scale,
          size: size,
        );
        expect(tester.takeException(), isNull);
        _expectInsideScreen(tester, find.byKey(const Key('paywall-cta')), size);
        _expectInsideScreen(
          tester,
          find.byKey(const Key('paywall-not-now')),
          size,
        );
      });
    }
  }

  testWidgets('"Agora não" calls onDismiss once', (tester) async {
    var dismissed = 0;
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          storeBillingProvider.overrideWith(
            (ref) => _FakeBilling(_plans(eligible: true)),
          ),
          isOnlineProvider.overrideWith((ref) => Stream.value(true)),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: PaywallScreen(
            source: 'home',
            onPurchased: () {},
            onDismiss: () => dismissed++,
            onPending: () {},
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('paywall-not-now')));
    await tester.tap(find.byKey(const Key('paywall-not-now')));
    expect(dismissed, 1);
  });

  testWidgets('hides personalized summary outside onboarding and shows it in onboarding', (
    tester,
  ) async {
    final l = lookupAppLocalizations(const Locale('pt'));
    for (final source in ['onboarding', 'home', 'menu', 'subscription_required']) {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            storeBillingProvider.overrideWith(
              (ref) => _FakeBilling(_plans(eligible: true)),
            ),
            isOnlineProvider.overrideWith((ref) => Stream.value(true)),
          ],
          child: MaterialApp(
            locale: const Locale('pt'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: PaywallScreen(
              source: source,
              summary: const PaywallSummary(
                daysPerWeek: 4,
                focusLabel: 'Corpo todo',
                minutes: 60,
              ),
              onPurchased: () {},
              onDismiss: () {},
              onPending: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final summaryText = l.paywallPlanSummary('4', 'Corpo todo', '60');
      expect(
        find.text(summaryText),
        source == 'onboarding' ? findsOneWidget : findsNothing,
        reason: 'source=$source',
      );
    }
  });

  testWidgets('offline error shows offline copy and retry calls initialize', (
    tester,
  ) async {
    final billing = _FakeBilling(
      const StoreBillingState(error: 'storeUnavailable'),
    );
    final l = lookupAppLocalizations(const Locale('pt'));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          storeBillingProvider.overrideWith((ref) => billing),
          isOnlineProvider.overrideWith((ref) => Stream.value(false)),
        ],
        child: MaterialApp(
          locale: const Locale('pt'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: PaywallScreen(
            source: 'home',
            onPurchased: () {},
            onDismiss: () {},
            onPending: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(l.paywallOffline), findsOneWidget);
    final before = billing.initCalls;
    await tester.tap(find.text(l.btnRetry));
    await tester.pump();
    expect(billing.initCalls, before + 1);
  });

  testWidgets('switching plan updates CTA price and period', (tester) async {
    final l = lookupAppLocalizations(const Locale('pt'));
    await _pump(tester, _plans(eligible: false));
    // Monthly preselected; yearly offers 33% savings (199.9 vs 298.8).
    expect(find.text(l.paywallCtaMonthly('R\$ 24,90')), findsOneWidget);
    expect(find.text(l.paywallYearlySave('33')), findsOneWidget);

    await tester.tap(find.byKey(const Key('paywall-plan-personalia_yearly')));
    await tester.pump();
    expect(find.text(l.paywallCtaYearly('R\$ 199,90')), findsOneWidget);
  });

  testWidgets('hides yearly savings badge when savings are below 5%', (
    tester,
  ) async {
    await _pump(
      tester,
      StoreBillingState(
        canPurchase: true,
        offers: [
          _offer('personalia_monthly', 10.0, eligible: false),
          _offer('personalia_yearly', 116.0, eligible: false),
        ],
      ),
    );
    expect(find.textContaining('Economize'), findsNothing);
  });

  testWidgets('pending purchase shows dialog and calls onPending after acknowledgement', (
    tester,
  ) async {
    final billing = _FakeBilling(_plans(eligible: true));
    var pendingCalled = 0;
    final l = lookupAppLocalizations(const Locale('pt'));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          storeBillingProvider.overrideWith((ref) => billing),
          isOnlineProvider.overrideWith((ref) => Stream.value(true)),
        ],
        child: MaterialApp(
          locale: const Locale('pt'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: PaywallScreen(
            source: 'onboarding',
            onPurchased: () {},
            onDismiss: () {},
            onPending: () => pendingCalled++,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    billing.emit(billing.state.copyWith(pending: true));
    await tester.pumpAndSettle();
    expect(find.text(l.paywallPendingTitle), findsOneWidget);
    expect(pendingCalled, 0);

    await tester.tap(find.text(l.paywallPendingOk));
    await tester.pumpAndSettle();
    expect(pendingCalled, 1);
  });

  testWidgets('restoreNone shows snackbar and success calls onPurchased once', (
    tester,
  ) async {
    final billing = _FakeBilling(_plans(eligible: true));
    var purchased = 0;
    final l = lookupAppLocalizations(const Locale('pt'));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          storeBillingProvider.overrideWith((ref) => billing),
          isOnlineProvider.overrideWith((ref) => Stream.value(true)),
        ],
        child: MaterialApp(
          locale: const Locale('pt'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: PaywallScreen(
            source: 'home',
            onPurchased: () => purchased++,
            onDismiss: () {},
            onPending: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    billing.emit(billing.state.copyWith(restoreNone: true));
    await tester.pumpAndSettle();
    expect(find.text(l.paywallRestoreNone), findsOneWidget);

    billing.emit(billing.state.copyWith(success: true));
    await tester.pumpAndSettle();
    expect(purchased, 1);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets(
      'verifyDelayed overlay at 390x844 (${scale}x font) keeps retry, restore, and "Agora não" hit-testable',
      (tester) async {
        const size = Size(390, 844);
        final l = lookupAppLocalizations(const Locale('pt'));
        await _pump(
          tester,
          _plans(eligible: true).copyWith(
            verifyDelayed: true,
            error: 'storeVerificationFailed',
          ),
          textScale: scale,
          size: size,
        );
        expect(tester.takeException(), isNull);
        _expectInsideScreen(
          tester,
          find.byKey(const Key('paywall-not-now')),
          size,
        );
        _expectInsideScreen(tester, find.text(l.paywallVerifyRetry), size);
        _expectInsideScreen(
          tester,
          find.descendant(
            of: find.byType(Card),
            matching: find.text(l.storeRestore),
          ),
          size,
        );
      },
    );
  }

  testWidgets(
    'shows storeAlreadyActive message even when StoreBillingController populated offers',
    (tester) async {
      final l = lookupAppLocalizations(const Locale('pt'));
      await _pump(
        tester,
        _plans(eligible: false).copyWith(
          canPurchase: false,
          error: 'storeAlreadyActive',
        ),
      );
      expect(find.text(l.storeAlreadyActive), findsOneWidget);
    },
  );

  testWidgets(
    'shows storeVerificationFailed message on definitive verify rejection with offers loaded',
    (tester) async {
      final l = lookupAppLocalizations(const Locale('pt'));
      await _pump(
        tester,
        _plans(eligible: false).copyWith(
          canPurchase: true,
          verifyDelayed: false,
          error: 'storeVerificationFailed',
        ),
      );
      expect(find.text(l.storeVerificationFailed), findsOneWidget);
    },
  );
}
