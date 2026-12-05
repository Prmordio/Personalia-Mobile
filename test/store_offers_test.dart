import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:personalia_app/core/billing/store_offers.dart';

PricingPhaseWrapper _phase(int micros, String period, String formatted) =>
    PricingPhaseWrapper(
      billingCycleCount: 1,
      billingPeriod: period,
      formattedPrice: formatted,
      priceAmountMicros: micros,
      priceCurrencyCode: 'BRL',
      recurrenceMode: RecurrenceMode.infiniteRecurring,
    );

final _recurring = _phase(24900000, 'P1M', r'R$ 24,90');

SubscriptionOfferDetailsWrapper _offer(
  String token,
  List<PricingPhaseWrapper> phases, {
  String? offerId,
}) => SubscriptionOfferDetailsWrapper(
  basePlanId: 'monthly-base',
  offerId: offerId,
  offerTags: const [],
  offerIdToken: token,
  pricingPhases: phases,
);

List<GooglePlayProductDetails> _android(
  String id,
  List<SubscriptionOfferDetailsWrapper> offers,
) => GooglePlayProductDetails.fromProductDetails(
  ProductDetailsWrapper(
    description: 'Subscription',
    name: id,
    productId: id,
    productType: ProductType.subs,
    subscriptionOfferDetails: offers,
    title: id,
  ),
);

String? _token(ProductDetails item) =>
    (item as GooglePlayProductDetails).offerToken;

void main() {
  group('groupStoreOffers (Android)', () {
    test(
      'base plan + free 7-day offer + paid offer collapse into one plan',
      () {
        final items = _android('personalia_monthly', [
          _offer('base', [_recurring]),
          _offer('free7', [
            _phase(0, 'P7D', 'Grátis'),
            _recurring,
          ], offerId: 'trial-7d'),
          _offer('intro', [
            _phase(9900000, 'P1M', r'R$ 9,90'),
            _recurring,
          ], offerId: 'intro-paid'),
        ]);
        expect(items, hasLength(3));
        final offers = groupStoreOffers(items);
        expect(offers, hasLength(1));
        final plan = offers.single;
        expect(plan.productId, 'personalia_monthly');
        expect(plan.trialEligible, isTrue);
        // Compra com o token da oferta grátis; preço exibido é o recorrente, nunca R$ 0.
        expect(_token(plan.purchase), 'free7');
        expect(plan.price, r'R$ 24,90');
        expect(plan.rawPrice, 24.9);
        expect(plan.currencyCode, 'BRL');
      },
    );

    test('P1W is also a 7-day free trial', () {
      final offers = groupStoreOffers(
        _android('personalia_monthly', [
          _offer('base', [_recurring]),
          _offer('week', [
            _phase(0, 'P1W', 'Grátis'),
            _recurring,
          ], offerId: 't'),
        ]),
      );
      expect(offers.single.trialEligible, isTrue);
      expect(_token(offers.single.purchase), 'week');
    });

    test('without the free offer (ineligible) the base plan is bought', () {
      final offers = groupStoreOffers(
        _android('personalia_monthly', [
          _offer('base', [_recurring]),
          _offer('intro', [
            _phase(9900000, 'P1M', r'R$ 9,90'),
            _recurring,
          ], offerId: 'intro-paid'),
        ]),
      );
      expect(offers.single.trialEligible, isFalse);
      expect(_token(offers.single.purchase), 'base');
      expect(offers.single.price, r'R$ 24,90');
    });

    test('a free offer of another length is not the 7-day trial', () {
      final offers = groupStoreOffers(
        _android('personalia_monthly', [
          _offer('base', [_recurring]),
          _offer('m', [_phase(0, 'P1M', 'Grátis'), _recurring], offerId: 'x'),
        ]),
      );
      expect(offers.single.trialEligible, isFalse);
    });

    test('no base plan returned: price comes from the recurring phase', () {
      final offers = groupStoreOffers(
        _android('personalia_monthly', [
          _offer('free7', [
            _phase(0, 'P7D', 'Grátis'),
            _recurring,
          ], offerId: 't'),
        ]),
      );
      expect(offers.single.price, r'R$ 24,90');
      expect(offers.single.rawPrice, 24.9);
      expect(offers.single.trialEligible, isTrue);
    });

    test('monthly comes before yearly', () {
      final offers = groupStoreOffers([
        ..._android('personalia_yearly', [
          _offer('y', [_phase(199900000, 'P1Y', r'R$ 199,90')]),
        ]),
        ..._android('personalia_monthly', [
          _offer('base', [_recurring]),
        ]),
      ]);
      expect(offers.map((o) => o.productId), [
        'personalia_monthly',
        'personalia_yearly',
      ]);
    });
  });

  group('groupStoreOffers (iOS)', () {
    ProductDetails product(String id) => ProductDetails(
      id: id,
      title: id,
      description: id,
      price: r'R$ 24,90',
      rawPrice: 24.9,
      currencyCode: 'BRL',
    );
    test('eligibility comes from StoreKit; unknown means not eligible', () {
      final offers = groupStoreOffers(
        [product('monthly'), product('yearly')],
        iosEligible: {'monthly': true},
      );
      expect(
        offers.firstWhere((o) => o.productId == 'monthly').trialEligible,
        isTrue,
      );
      expect(
        offers.firstWhere((o) => o.productId == 'yearly').trialEligible,
        isFalse,
      );
    });
  });

  test(
    'yearlySavingsPercent floors and hides small or mixed-currency savings',
    () {
      StorePlanOffer plan(String id, double price, [String currency = 'BRL']) =>
          StorePlanOffer(
            productId: id,
            purchase: ProductDetails(
              id: id,
              title: id,
              description: id,
              price: '$price',
              rawPrice: price,
              currencyCode: currency,
            ),
            price: '$price',
            rawPrice: price,
            currencyCode: currency,
            trialEligible: false,
          );
      expect(yearlySavingsPercent(plan('m', 24.9), plan('y', 199.9)), 33);
      expect(yearlySavingsPercent(plan('m', 10), plan('y', 115)), isNull);
      expect(yearlySavingsPercent(plan('m', 10), plan('y', 60, 'USD')), isNull);
    },
  );
}
