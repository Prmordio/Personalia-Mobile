import 'package:flutter_test/flutter_test.dart';
import 'package:personalia_app/features/home/data/app_api.dart';
import 'package:personalia_app/features/home/domain/account_banner.dart';

void main() {
  group('SubscriptionInfo store state', () {
    test(
      'a Google Play grace period is a pending payment, not a scheduled charge',
      () {
        final info = SubscriptionInfo.fromJson({
          'isValid': true,
          'status': 'active',
          'dueDate': '2026-11-20T15:30:24.000Z',
          'isFreeTrial': false,
          'provider': 'google',
          'storeState': 'grace',
        });
        expect(info.provider, 'google');
        expect(info.isInGracePeriod, isTrue);
        expect(info.isRenewalCanceled, isFalse);
        expect(info.dueDate, DateTime.utc(2026, 11, 20, 15, 30, 24));
      },
    );

    test('a canceled renewal keeps access until the due date', () {
      final info = SubscriptionInfo.fromJson({
        'isValid': true,
        'storeState': 'canceled',
        'provider': 'apple',
      });
      expect(info.isRenewalCanceled, isTrue);
      expect(info.isInGracePeriod, isFalse);
    });

    test('Mercado Pago and older backends carry no store state', () {
      final info = SubscriptionInfo.fromJson({
        'isValid': true,
        'status': 'authorized',
      });
      expect(info.provider, isNull);
      expect(info.storeState, isNull);
      expect(info.isInGracePeriod, isFalse);
      expect(info.isRenewalCanceled, isFalse);
    });

    test('a state without access never shows as grace or canceled', () {
      final info = SubscriptionInfo.fromJson({
        'isValid': false,
        'storeState': 'grace',
      });
      expect(info.isInGracePeriod, isFalse);
    });
  });

  group('storeTrial → banner', () {
    final now = DateTime(2026, 12, 2, 10);
    SubscriptionInfo trial(int daysLeft, {bool willRenew = true}) =>
        SubscriptionInfo.fromJson({
          'isValid': true,
          'provider': 'apple',
          'isFreeTrial': false,
          'storeTrial': {
            'endsAt': DateTime(
              2026,
              12,
              2 + daysLeft,
              12,
            ).toUtc().toIso8601String(),
            'willRenew': willRenew,
            'productId': 'monthly',
          },
        });

    test(
      'parses storeTrial and keeps isFreeTrial for the legacy trial only',
      () {
        final info = trial(5);
        expect(info.storeTrial?.productId, 'monthly');
        expect(info.storeTrial?.willRenew, isTrue);
        expect(info.isFreeTrial, isFalse);
      },
    );

    test('no banner while more than 3 days remain', () {
      expect(resolveAccountBanner(trial(4), now: now), isNull);
    });

    test('renewing trial within 3 days: informative banner', () {
      final banner = resolveAccountBanner(trial(3), now: now)!;
      expect(banner.kind, AccountBannerKind.storeTrialRenewing);
      expect(banner.daysLeft, 3);
      expect(banner.opensStoreManagement, isTrue);
    });

    test('canceled trial within 3 days: canceled banner', () {
      final banner = resolveAccountBanner(
        trial(1, willRenew: false),
        now: now,
      )!;
      expect(banner.kind, AccountBannerKind.canceled);
      expect(banner.opensStoreManagement, isTrue);
    });

    test('grace wins over the trial', () {
      final info = SubscriptionInfo.fromJson({
        'isValid': true,
        'provider': 'google',
        'storeState': 'grace',
        'storeTrial': {
          'endsAt': now.toUtc().toIso8601String(),
          'willRenew': true,
          'productId': 'monthly',
        },
      });
      expect(
        resolveAccountBanner(info, now: now)!.kind,
        AccountBannerKind.grace,
      );
    });

    test('a malformed storeTrial is ignored', () {
      final info = SubscriptionInfo.fromJson({
        'isValid': true,
        'storeTrial': {'endsAt': 'not-a-date'},
      });
      expect(info.storeTrial, isNull);
    });

    test('legacy backend trial still opens the paywall', () {
      final info = SubscriptionInfo.fromJson({
        'isValid': true,
        'isFreeTrial': true,
        'dueDate': DateTime(2026, 12, 4, 12).toUtc().toIso8601String(),
      });
      final banner = resolveAccountBanner(info, now: now)!;
      expect(banner.kind, AccountBannerKind.trialEnding);
      expect(banner.opensStoreManagement, isFalse);
    });
  });
}
