import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:personalia_app/core/billing/store_billing_controller.dart';
import 'package:personalia_app/core/billing/store_offers.dart';

class _Store implements InAppPurchase {
  final events = StreamController<List<PurchaseDetails>>.broadcast(sync: true);
  int completed = 0;
  int purchasesStarted = 0;
  String? account;
  ProductDetails? purchasedProduct;
  ProductDetails? refreshedProduct;
  bool unavailable = false;
  Object? buyError;

  /// A loja devolve `false` em `buyNonConsumable`: a compra nem abriu.
  bool refuseLaunch = false;
  final product = ProductDetails(
    id: 'monthly',
    title: 'Monthly',
    description: 'Monthly subscription',
    price: 'R\$ 24,90',
    rawPrice: 24.9,
    currencyCode: 'BRL',
  );
  @override
  Stream<List<PurchaseDetails>> get purchaseStream => events.stream;
  @override
  Future<bool> isAvailable() async => true;
  @override
  Future<ProductDetailsResponse> queryProductDetails(
    Set<String> identifiers,
  ) async => ProductDetailsResponse(
    productDetails: unavailable ? [] : [refreshedProduct ?? product],
    notFoundIDs: unavailable ? identifiers.toList() : [],
  );
  @override
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam}) async {
    if (buyError != null) throw buyError!;
    if (refuseLaunch) return false;
    purchasesStarted++;
    account = purchaseParam.applicationUserName;
    purchasedProduct = purchaseParam.productDetails;
    return true;
  }

  @override
  Future<void> completePurchase(PurchaseDetails purchase) async {
    completed++;
  }

  @override
  Future<void> restorePurchases({String? applicationUserName}) async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Backend implements HttpClientAdapter {
  int verifyStatus = 200;
  int verifyCalls = 0;
  int refreshStatus = 200;
  bool refreshValid = true;
  String? verifyOfferPhase;
  Map<String, Object?>? verifyBody;
  Map<String, dynamic>? lastVerifyPayload;

  /// Status das primeiras chamadas ao verify (depois vale [verifyStatus]).
  final verifySequence = <int>[];
  bool canPurchase = true;
  String userId = 'owner';
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? stream,
    Future<void>? cancelFuture,
  ) async {
    final isVerify = options.path.endsWith('/verify');
    final isRefresh = options.path.endsWith('/refresh');
    if (isVerify) {
      verifyCalls++;
      if (options.data is Map) {
        lastVerifyPayload = Map<String, dynamic>.from(options.data as Map);
      }
    }
    final body = options.path.endsWith('/config')
        ? {
            'enabled': true,
            'userId': userId,
            'products': ['monthly'],
            'canPurchase': canPurchase,
          }
        : isRefresh
        ? {'isValid': refreshValid}
        : verifyBody ??
              {
                'isValid': true,
                if (verifyOfferPhase != null) 'offerPhase': verifyOfferPhase,
              };
    final status = isVerify
        ? (verifySequence.isNotEmpty
              ? verifySequence.removeAt(0)
              : verifyStatus)
        : isRefresh
        ? refreshStatus
        : 200;
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late _Store store;
  late _Backend backend;
  late StoreBillingController controller;
  late bool verified;
  late List<String> reported;
  late List<String?> details;
  late List<String> events;
  setUp(() async {
    reported = [];
    details = [];
    events = [];
    store = _Store();
    backend = _Backend();
    verified = false;
    final dio = Dio(BaseOptions(baseUrl: 'https://test.local'))
      ..httpClientAdapter = backend;
    controller = StoreBillingController(
      dio,
      () => verified = true,
      store: store,
      reportError: (_, _, operation, {detail}) {
        reported.add(operation);
        details.add(detail);
      },
      trackEvent: (name, params) => events.add('$name $params'),
      platform: TargetPlatform.android,
      verifyRetryDelays: const [],
    );
    await controller.initialize();
  });
  tearDown(() async {
    controller.dispose();
    await store.events.close();
  });
  StorePlanOffer offer() => controller.state.offers.single;
  PurchaseDetails purchase() => PurchaseDetails(
    purchaseID: '123',
    productID: 'monthly',
    verificationData: PurchaseVerificationData(
      localVerificationData: '',
      serverVerificationData: 'token',
      source: 'google_play',
    ),
    transactionDate: '0',
    status: PurchaseStatus.purchased,
  )..pendingCompletePurchase = true;
  test('reports the store code when the purchase cannot start', () async {
    store.buyError = PlatformException(
      code: 'storekit_duplicate_product_object',
      message:
          'There is a pending transaction for the same product identifier.',
    );
    await controller.buy(offer());
    expect(controller.state.error, 'storeUnavailable');
    // Reason estável para filtrar no Crashlytics; a mensagem da loja vai à parte.
    expect(reported, [
      'store_billing_buy_launch_storekit_duplicate_product_object',
    ]);
    expect(details, [
      'There is a pending transaction for the same product identifier.',
    ]);
    expect(events, [
      'purchase_failed {stage: buy_launch, code: storekit_duplicate_product_object}',
    ]);
  });
  test('reports the store code of a failed purchase', () async {
    store.events.add([
      PurchaseDetails(
          productID: 'monthly',
          verificationData: PurchaseVerificationData(
            localVerificationData: '',
            serverVerificationData: '',
            source: 'app_store',
          ),
          transactionDate: '0',
          status: PurchaseStatus.error,
        )
        ..error = IAPError(
          source: 'app_store',
          code: 'storekit2_purchase_failed',
          message: 'failed',
        ),
    ]);
    await controller.pendingVerification;
    expect(controller.state.error, 'storeUnavailable');
    expect(reported, ['store_billing_purchase_storekit2_purchase_failed']);
    expect(details, ['failed']);
  });
  test('finishes a purchase the backend definitively rejected', () async {
    backend.verifyStatus = 409;
    await controller.buy(offer()); // compra aberta nesta sessão
    store.events.add([purchase()]);
    await controller.pendingVerification;
    expect(store.completed, 1);
    expect(verified, false);
    expect(controller.state.error, 'storeVerificationFailed');
    expect(controller.state.canPurchase, true);
    expect(reported, ['store_billing_verify_http_409']);
    expect(details, [null]);
  });
  test('keeps the purchase pending when the session expired', () async {
    backend.verifyStatus = 401;
    store.events.add([purchase()]);
    await controller.pendingVerification;
    expect(store.completed, 0);
    expect(controller.state.error, 'storeVerificationFailed');
  });
  test('does not finish an unverified purchase', () async {
    backend.verifyStatus = 500;
    store.events.add([purchase()]);
    await controller.pendingVerification;
    expect(store.completed, 0);
    expect(verified, false);
    expect(controller.state.error, 'storeVerificationFailed');
    expect(controller.state.verifyDelayed, true);
    expect(backend.verifyCalls, 1);
  });
  test('retries a transient verify failure and then succeeds', () async {
    controller.dispose();
    final dio = Dio(BaseOptions(baseUrl: 'https://test.local'))
      ..httpClientAdapter = backend;
    controller = StoreBillingController(
      dio,
      () => verified = true,
      store: store,
      reportError: (_, _, operation, {detail}) => reported.add(operation),
      trackEvent: (name, params) => events.add('$name $params'),
      platform: TargetPlatform.android,
      verifyRetryDelays: const [Duration.zero, Duration.zero, Duration.zero],
    );
    await controller.initialize();
    backend.verifySequence.addAll([503, 500]);
    store.events.add([purchase()]);
    await controller.pendingVerification;
    expect(backend.verifyCalls, 3);
    expect(verified, true);
    expect(store.completed, 1);
    expect(reported, isEmpty);
    expect(controller.state.verifyDelayed, false);
  });
  test('a definitive rejection is not retried', () async {
    controller.dispose();
    final dio = Dio(BaseOptions(baseUrl: 'https://test.local'))
      ..httpClientAdapter = backend;
    controller = StoreBillingController(
      dio,
      () => verified = true,
      store: store,
      reportError: (_, _, operation, {detail}) => reported.add(operation),
      trackEvent: (name, params) => events.add('$name $params'),
      platform: TargetPlatform.android,
      verifyRetryDelays: const [Duration.zero, Duration.zero],
    );
    await controller.initialize();
    backend.verifyStatus = 409;
    store.events.add([purchase()]);
    await controller.pendingVerification;
    expect(backend.verifyCalls, 1);
    expect(controller.state.verifyDelayed, false);
  });
  test('a pending purchase never calls verify nor unlocks access', () async {
    store.events.add([purchase()..status = PurchaseStatus.pending]);
    await controller.pendingVerification;
    expect(backend.verifyCalls, 0);
    expect(store.completed, 0);
    expect(verified, false);
    expect(controller.state.pending, true);
    expect(events, ['purchase_pending {product: monthly}']);
  });
  test(
    'finishes only after server verification and refreshes access',
    () async {
      store.events.add([purchase()]);
      await controller.pendingVerification;
      expect(store.completed, 1);
      expect(verified, true);
      expect(controller.state.success, true);
      expect(events, [
        'purchase_completed {product: monthly, valid: true, has_trial: false}',
      ]);
    },
  );
  test('tracks a cancelled purchase without reporting an error', () async {
    store.events.add([purchase()..status = PurchaseStatus.canceled]);
    await controller.pendingVerification;
    expect(reported, isEmpty);
    expect(events, ['purchase_cancelled {product: monthly}']);
  });
  test('binds the store purchase to the authenticated account', () async {
    await controller.buy(offer());
    expect(store.account, 'owner');
    expect(events, ['purchase_started {product: monthly, has_trial: false}']);
  });
  test('rechecks existing access before another subscription', () async {
    backend.canPurchase = false;
    await controller.buy(offer());
    expect(store.account, isNull);
    expect(controller.state.error, 'storeAlreadyActive');
  });
  test(
    'uses fresh store details rather than the displayed cached object',
    () async {
      store.refreshedProduct = ProductDetails(
        id: 'monthly',
        title: 'Fresh Monthly',
        description: 'Fresh offer',
        price: store.product.price,
        rawPrice: 24.9,
        currencyCode: 'BRL',
      );
      await controller.buy(offer());
      expect(store.purchasedProduct, same(store.refreshedProduct));
    },
  );
  test('does not launch a product the store no longer offers', () async {
    store.unavailable = true;
    await controller.buy(offer());
    expect(store.purchasedProduct, isNull);
    expect(controller.state.error, 'storeUnavailable');
  });
  test('shows a changed price for review before purchase', () async {
    store.refreshedProduct = ProductDetails(
      id: 'monthly',
      title: 'Monthly',
      description: 'Subscription',
      price: 'R\$ 29,90',
      rawPrice: 29.9,
      currencyCode: 'BRL',
    );
    await controller.buy(offer());
    expect(store.purchasedProduct, isNull);
    expect(controller.state.products.single.price, 'R\$ 29,90');
    expect(controller.state.canPurchase, true);
  });
  test('serializes taps while checking access and store details', () async {
    final first = controller.buy(offer());
    final second = controller.buy(offer());
    await Future.wait([first, second]);
    expect(store.purchasesStarted, 1);
    expect(store.purchasedProduct, same(store.product));
    expect(controller.state.busy, true);
  });

  test(
    'iOS uses introEligibility and falls back to ineligible on error',
    () async {
      controller.dispose();
      final dio = Dio(BaseOptions(baseUrl: 'https://test.local'))
        ..httpClientAdapter = backend;
      var shouldThrow = false;
      controller = StoreBillingController(
        dio,
        () => verified = true,
        store: store,
        reportError: (_, _, operation, {detail}) => reported.add(operation),
        trackEvent: (name, params) => events.add('$name $params'),
        introEligibility: (_) async {
          if (shouldThrow) throw PlatformException(code: 'sk2_error');
          return true;
        },
        platform: TargetPlatform.iOS,
        verifyRetryDelays: const [],
      );
      await controller.initialize();
      expect(controller.state.offers.single.trialEligible, isTrue);

      shouldThrow = true;
      await controller.initialize();
      expect(controller.state.offers.single.trialEligible, isFalse);
    },
  );

  test(
    'iOS verify sends purchaseID (transaction id) and maps offerPhase',
    () async {
      controller.dispose();
      final dio = Dio(BaseOptions(baseUrl: 'https://test.local'))
        ..httpClientAdapter = backend;
      controller = StoreBillingController(
        dio,
        () => verified = true,
        store: store,
        reportError: (_, _, operation, {detail}) => reported.add(operation),
        trackEvent: (name, params) => events.add('$name $params'),
        introEligibility: (_) async => true,
        platform: TargetPlatform.iOS,
        verifyRetryDelays: const [],
      );
      await controller.initialize();

      backend.verifyOfferPhase = 'free_trial';
      store.events.add([purchase()]);
      await controller.pendingVerification;
      expect(backend.lastVerifyPayload, {'provider': 'apple', 'token': '123'});
      expect(events, [
        'purchase_completed {product: monthly, valid: true, has_trial: true}',
      ]);

      events.clear();
      backend.verifyOfferPhase = 'base';
      store.events.add([purchase()]);
      await controller.pendingVerification;
      expect(events, [
        'purchase_completed {product: monthly, valid: true, has_trial: false}',
      ]);
    },
  );

  test(
    'retryVerification retries an unverified purchase once and completes it',
    () async {
      backend.verifyStatus = 500;
      store.events.add([purchase()]);
      await controller.pendingVerification;
      expect(controller.state.verifyDelayed, isTrue);
      expect(store.completed, 0);

      backend.verifyStatus = 200;
      await controller.retryVerification();
      expect(backend.verifyCalls, 2);
      expect(store.completed, 1);
      expect(controller.state.verifyDelayed, isFalse);
      expect(controller.state.success, isTrue);
      expect(verified, isTrue);
    },
  );

  test(
    'restore sets restoreNone when no active subscription is found',
    () async {
      backend.refreshValid = false;
      await controller.restore();
      expect(controller.state.restoreNone, isTrue);
      expect(controller.state.success, isFalse);
      expect(events, ['restore_completed {valid: false}']);
    },
  );

  test(
    'restore succeeds and clears pending when subscription is valid',
    () async {
      store.events.add([purchase()..status = PurchaseStatus.pending]);
      await controller.pendingVerification;
      expect(controller.state.pending, isTrue);

      backend.refreshValid = true;
      await controller.restore();
      expect(controller.state.success, isTrue);
      expect(controller.state.pending, isFalse);
      expect(controller.state.restoreNone, isFalse);
      expect(verified, isTrue);
    },
  );

  test(
    'refreshStatus clears pending only when backend confirms valid access',
    () async {
      store.events.add([purchase()..status = PurchaseStatus.pending]);
      await controller.pendingVerification;
      expect(controller.state.pending, isTrue);

      backend.refreshValid = false;
      expect(await controller.refreshStatus(), isFalse);
      expect(controller.state.pending, isTrue);

      backend.refreshValid = true;
      expect(await controller.refreshStatus(), isTrue);
      expect(controller.state.pending, isFalse);
      expect(verified, isTrue);
    },
  );

  test('a failed reload clears previously loaded offers', () async {
    expect(controller.state.offers, isNotEmpty);
    store.unavailable = true;
    await controller.initialize();
    expect(controller.state.offers, isEmpty);
    expect(controller.state.error, 'storeUnavailable');
    expect(controller.state.canPurchase, false);
  });
  test('verify 200 with storeState pending marks the purchase pending without completing it', () async {
    backend.verifyBody = {'isValid': false, 'storeState': 'pending'};
    store.events.add([purchase()]);
    await controller.pendingVerification;
    expect(controller.state.success, false);
    expect(controller.state.pending, true);
    expect(controller.state.verifying, false);
    expect(store.completed, 0);
  });
  test(
    'restore waits for queued verification before "nothing to restore"',
    () async {
      backend.refreshValid = false;
      // Uma compra restaurada chega pelo stream e é verificada com sucesso.
      store.events.add([purchase()..status = PurchaseStatus.restored]);
      await controller.restore();
      expect(controller.state.success, true);
      expect(controller.state.restoreNone, false);
    },
  );
  test('restore does not emit restoreNone when queued verification failed with 5xx', () async {
    backend.verifyStatus = 500;
    backend.refreshValid = false;
    store.events.add([purchase()..status = PurchaseStatus.restored]);
    await controller.restore();
    expect(controller.state.verifyDelayed, true);
    expect(controller.state.error, 'storeVerificationFailed');
    expect(controller.state.restoreNone, false);
  });

  test('a replayed 409 transaction this session did not open is left for its owner', () async {
    backend.verifyStatus = 409;
    store.events.add([purchase()]);
    await controller.pendingVerification;
    expect(store.completed, 0);
    expect(verified, false);
    expect(controller.state.error, isNull);
    expect(controller.state.verifyDelayed, false);
    // Nada falhou para quem está logado: sem Crashlytics e sem purchase_failed.
    expect(reported, isEmpty);
    expect(events, isEmpty);
  });
  test('a purchase the store refused to open does not claim later 409 replays', () async {
    store.refuseLaunch = true;
    await controller.buy(offer());
    expect(store.purchasesStarted, 0);
    expect(controller.state.error, 'storeUnavailable');
    reported.clear();
    events.clear();
    backend.verifyStatus = 409;
    store.events.add([purchase()]);
    await controller.pendingVerification;
    expect(store.completed, 0);
    expect(reported, isEmpty);
    expect(events, isEmpty);
  });
  test('a launch that threw does not claim later 409 replays', () async {
    store.buyError = PlatformException(code: 'storekit_generic');
    await controller.buy(offer());
    reported.clear();
    events.clear();
    backend.verifyStatus = 409;
    store.events.add([purchase()]);
    await controller.pendingVerification;
    expect(store.completed, 0);
    expect(reported, isEmpty);
    expect(events, isEmpty);
  });
  test('initialize starts from a clean state in a single emission', () async {
    store.events.add([purchase()]);
    await controller.pendingVerification;
    expect(controller.state.success, true);
    expect(controller.state.offers, hasLength(1));
    final snapshots = <StoreBillingState>[];
    final removeListener = controller.addListener(
      snapshots.add,
      fireImmediately: false,
    );
    final loading = controller.initialize();
    // A 1ª emissão já está limpa: o skeleton não mostra oferta nem resultado antigo.
    expect(snapshots, hasLength(1));
    expect(snapshots.first.loading, true);
    expect(snapshots.first.offers, isEmpty);
    expect(snapshots.first.success, false);
    expect(snapshots.first.canPurchase, false);
    expect(snapshots.first.restoreNone, false);
    expect(snapshots.first.verifyDelayed, false);
    expect(snapshots.first.error, isNull);
    await loading;
    removeListener();
    expect(controller.state.offers, hasLength(1));
    expect(controller.state.canPurchase, true);
  });
  test(
    'a 409 during "Restaurar compras" is finished (user-initiated)',
    () async {
      backend.verifyStatus = 409;
      backend.refreshValid = false;
      store.events.add([purchase()..status = PurchaseStatus.restored]);
      await controller.restore();
      expect(store.completed, 1);
    },
  );
  test('switching account drops the previous session purchase state', () async {
    backend.verifyStatus = 500;
    store.events.add([purchase()]);
    await controller.pendingVerification;
    expect(controller.state.verifyDelayed, true);
    store.events.add([purchase()..status = PurchaseStatus.pending]);
    await controller.pendingVerification;
    expect(controller.state.pending, true);
    backend.userId = 'someone-else';
    await controller.initialize();
    expect(controller.state.pending, false);
    expect(controller.state.verifyDelayed, false);
    // Sem compra não verificada herdada: "Tentar de novo" não reenvia a da conta anterior.
    final before = backend.verifyCalls;
    await controller.retryVerification();
    expect(backend.verifyCalls, before);
  });
}
