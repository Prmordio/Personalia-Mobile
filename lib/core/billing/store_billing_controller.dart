import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_storekit/in_app_purchase_storekit.dart';
import 'package:in_app_purchase_storekit/store_kit_2_wrappers.dart';

import '../providers.dart';
import '../telemetry/app_telemetry.dart';
import '../telemetry/user_telemetry_sync.dart';
import '../../features/home/data/app_api.dart';
import 'store_offers.dart';

const _keep = Object();

class StoreBillingState {
  const StoreBillingState({
    this.offers = const [],
    this.loading = false,
    this.busy = false,
    this.canPurchase = false,
    this.error,
    this.success = false,
    this.pending = false,
    this.verifying = false,
    this.verifyDelayed = false,
    this.restoreNone = false,
  });

  /// Um plano por produto, já com a oferta certa (ver [groupStoreOffers]).
  final List<StorePlanOffer> offers;

  /// Carregando config, produtos e elegibilidade (skeleton no paywall).
  final bool loading;
  final bool busy;
  final bool canPurchase;

  /// Chave l10n: `storeUnavailable` | `storeAlreadyActive` | `storeVerificationFailed`.
  final String? error;

  /// Compra ou restauração confirmada pelo backend.
  final bool success;

  /// A loja devolveu a compra como pendente (Ask to Buy / pagamento pendente).
  final bool pending;

  /// Pagou na loja e o app está confirmando com o backend.
  final bool verifying;

  /// O `verify` falhou depois das tentativas automáticas: a compra está na loja, mas o
  /// backend ainda não confirmou. Nunca é mostrado como "falhou".
  final bool verifyDelayed;

  /// "Restaurar compras" não achou assinatura nesta conta da loja.
  final bool restoreNone;

  List<ProductDetails> get products => [for (final o in offers) o.purchase];

  StoreBillingState copyWith({
    List<StorePlanOffer>? offers,
    bool? loading,
    bool? busy,
    bool? canPurchase,
    Object? error = _keep,
    bool? success,
    bool? pending,
    bool? verifying,
    bool? verifyDelayed,
    bool? restoreNone,
  }) => StoreBillingState(
    offers: offers ?? this.offers,
    loading: loading ?? this.loading,
    busy: busy ?? this.busy,
    canPurchase: canPurchase ?? this.canPurchase,
    error: identical(error, _keep) ? this.error : error as String?,
    success: success ?? this.success,
    pending: pending ?? this.pending,
    verifying: verifying ?? this.verifying,
    verifyDelayed: verifyDelayed ?? this.verifyDelayed,
    restoreNone: restoreNone ?? this.restoreNone,
  );
}

typedef StoreErrorReporter = void Function(
  Object error,
  StackTrace stack,
  String operation, {
  String? detail,
});

/// Funil de compra no Analytics (parâmetros só com ids de produto e códigos da loja).
typedef StoreEventReporter = void Function(
  String name,
  Map<String, Object?> params,
);

/// Elegibilidade à oferta introdutória no iOS (StoreKit 2).
typedef IntroEligibilityChecker = Future<bool> Function(String productId);

/// StoreKit 2 é o padrão do `in_app_purchase_storekit` 0.4.15 (ADR 0002, D3): o `purchaseID`
/// é o ID numérico da transação e o `applicationUserName` vira o `appAccountToken`.
/// Fora do SK2 (ex.: fallback para StoreKit 1) a elegibilidade é `false`: nunca "grátis" sem
/// a confirmação da loja.
Future<bool> storeKitIntroEligibility(String productId) async {
  if (!InAppPurchaseStoreKitPlatform.isStoreKit2Enabled) return false;
  return SK2Product.isIntroductoryOfferEligible(productId);
}

class StoreBillingController extends StateNotifier<StoreBillingState> {
  StoreBillingController(
    this._dio,
    this._onVerified, {
    InAppPurchase? store,
    StoreErrorReporter? reportError,
    StoreEventReporter? trackEvent,
    IntroEligibilityChecker? introEligibility,
    this._platform,
    this.verifyRetryDelays = const [
      Duration(seconds: 2),
      Duration(seconds: 5),
      Duration(seconds: 10),
    ],
    this.loadTimeout = const Duration(seconds: 8),
  }) : _store = store ?? InAppPurchase.instance,
       _reportError = reportError ?? AppTelemetry.instance.recoverableError,
       _trackEvent = trackEvent ?? AppTelemetry.instance.event,
       _introEligibility = introEligibility ?? storeKitIntroEligibility,
       super(const StoreBillingState());
  final Dio _dio;
  final void Function() _onVerified;
  final InAppPurchase _store;
  final StoreErrorReporter _reportError;
  final StoreEventReporter _trackEvent;
  final IntroEligibilityChecker _introEligibility;
  final TargetPlatform? _platform;

  /// Espera entre as tentativas automáticas do `verify` (contrato `store-billing` 1.1.0).
  final List<Duration> verifyRetryDelays;

  /// Acima disso o paywall sai do skeleton para o estado de erro.
  final Duration loadTimeout;

  StreamSubscription<List<PurchaseDetails>>? _listener;
  String? _userId;
  String? termsUrl;
  String? privacyUrl;
  Future<void> _queue = Future.value();

  /// Compra paga na loja que o backend ainda não confirmou ("Tentar de novo").
  PurchaseDetails? _unverified;

  /// Produtos comprados com a oferta grátis (fallback de `has_trial` sem `offerPhase`).
  final _trialProducts = <String>{};

  /// Produtos cuja compra foi aberta nesta sessão (ou "Restaurar compras" em andamento):
  /// só essas transações podem ser finalizadas depois de um 409 (compra de outra conta).
  final _launchedProducts = <String>{};
  bool _restoring = false;

  /// Cache de elegibilidade de trial no iOS (SK2) por sessão.
  final _eligibilityCache = <String, bool>{};

  @visibleForTesting
  Future<void> get pendingVerification => _queue;
  TargetPlatform get _target => _platform ?? defaultTargetPlatform;
  String get _provider => _target == TargetPlatform.iOS ? 'apple' : 'google';

  Future<void> initialize() async {
    if (kIsWeb ||
        ![TargetPlatform.android, TargetPlatform.iOS].contains(_target)) {
      if (mounted) state = const StoreBillingState(error: 'storeUnavailable');
      return;
    }
    // Toda carga começa limpa, numa única emissão: ofertas, erro e resultados da sessão
    // anterior (compra confirmada, "nada a restaurar", confirmação atrasada) não sobrevivem
    // a um reload nem a uma troca de conta. `pending` continua: a loja mantém a compra
    // pendente (Ask to Buy) até resolver, e a troca de conta abaixo também o limpa.
    _eligibilityCache.clear();  // Limpa cache de elegibilidade ao recarregar
    state = state.copyWith(
      offers: const [],
      loading: true,
      busy: true,
      canPurchase: false,
      error: null,
      success: false,
      verifyDelayed: false,
      restoreNone: false,
    );
    try {
      final config = (await _dio.post(
        '/app/store-billing/config',
        data: {'provider': _provider},
      )).data;
      if (!mounted) return;
      final userId = config['userId'] as String;
      if (_userId != null && _userId != userId) {
        // Outra conta: nada da sessão anterior vale (compra não verificada, trial, pendente).
        _unverified = null;
        _trialProducts.clear();
        _launchedProducts.clear();
        _eligibilityCache.clear();  // Limpa cache de elegibilidade do usuário anterior
        state = state.copyWith(pending: false, verifyDelayed: false);
      }
      _userId = userId;
      termsUrl = config['termsUrl'] as String?;
      privacyUrl = config['privacyUrl'] as String?;
      if (config['enabled'] != true || !await _store.isAvailable()) {
        throw StateError('Unavailable');
      }
      _listener ??= _store.purchaseStream.listen(
        (purchases) {
          _queue = _queue.then((_) => _process(purchases)).catchError((
            Object _,
          ) {
            if (mounted) {
              state = state.copyWith(
                busy: false,
                verifying: false,
                error: 'storeVerificationFailed',
              );
            }
          });
        },
        onError: (Object _) {
          if (mounted) {
            state = state.copyWith(
              busy: false,
              verifying: false,
              error: 'storeVerificationFailed',
            );
          }
        },
      );
      final ids = Set<String>.from(config['products'] as List);
      final response = await _store
          .queryProductDetails(ids)
          .timeout(loadTimeout);
      if (!mounted) return;
      if (response.error != null ||
          response.notFoundIDs.isNotEmpty ||
          response.productDetails.isEmpty) {
        throw StateError('Products unavailable');
      }
      final offers = groupStoreOffers(
        response.productDetails,
        iosEligible: await _iosEligibility(ids),
      );
      if (!mounted) return;
      final canPurchase = config['canPurchase'] == true;
      state = state.copyWith(
        offers: offers,
        loading: false,
        busy: false,
        canPurchase: canPurchase,
        error: canPurchase ? null : 'storeAlreadyActive',
      );
    } catch (_) {
      if (mounted) {
        // Sem planos antigos na tela: o paywall mostra o erro com "Tentar de novo".
        state = state.copyWith(
          offers: const [],
          loading: false,
          busy: false,
          canPurchase: false,
          error: 'storeUnavailable',
        );
      }
    }
  }

  /// Só no iOS; falha ou demora = não elegível (D3).
  /// Timeout aumentado para 5s para permitir SK2 inicializar em primeira execução.
  Future<Map<String, bool>> _iosEligibility(Set<String> ids) async {
    if (_provider != 'apple') return const {};
    final result = <String, bool>{};
    await Future.wait(
      ids.map((id) async {
        // Check cache local primeiro (mesma sessão)
        if (_eligibilityCache.containsKey(id)) {
          result[id] = _eligibilityCache[id]!;
          return;
        }
        try {
          result[id] = await _introEligibility(id)
              .timeout(const Duration(seconds: 5));
          _eligibilityCache[id] = result[id]!;
        } catch (e) {
          debugPrint('[SK2] Elegibilidade falhou para $id: $e');
          result[id] = false;
          _eligibilityCache[id] = false;
        }
      }),
    );
    return result;
  }

  Future<void> buy(StorePlanOffer offer) async {
    if (state.busy || !state.canPurchase || _userId == null) return;
    state = state.copyWith(busy: true, error: null, restoreNone: false);
    // Etapa da falha, para o Crashlytics dizer onde a loja recusou a compra.
    var stage = 'config';
    // Produto marcado como "lançado nesta sessão"; desmarcado se a loja não abriu a compra.
    String? launching;
    try {
      // Recheck access immediately before offering a second recurring payment.
      final config = (await _dio.post(
        '/app/store-billing/config',
        data: {'provider': _provider},
      )).data;
      if (config['canPurchase'] != true || config['userId'] != _userId) {
        if (mounted) {
          state = state.copyWith(busy: false, error: 'storeAlreadyActive');
        }
        return;
      }
      if (!mounted) return;
      final allowedIds = Set<String>.from(config['products'] as List);
      if (config['enabled'] != true || !allowedIds.contains(offer.productId)) {
        throw StateError('Product unavailable');
      }
      stage = 'product';
      // ProductDetails and its offer may become stale while the paywall is open. Regroup:
      // on Android the first item of an id may be the base plan or any offer (B4).
      final response = await _store.queryProductDetails({offer.productId});
      if (!mounted) return;
      if (response.error != null ||
          response.notFoundIDs.contains(offer.productId) ||
          response.productDetails.isEmpty) {
        throw StateError('Product unavailable');
      }
      final fresh = groupStoreOffers(
        response.productDetails,
        iosEligible: {offer.productId: offer.trialEligible},
      ).firstWhere((item) => item.productId == offer.productId);
      final offers = [
        for (final item in state.offers)
          item.productId == offer.productId ? fresh : item,
      ];
      if (fresh.price != offer.price ||
          fresh.currencyCode != offer.currencyCode ||
          fresh.trialEligible != offer.trialEligible) {
        // Let the user review a changed price or offer before opening the purchase flow.
        state = state.copyWith(offers: offers, busy: false, canPurchase: true);
        return;
      }
      state = state.copyWith(offers: offers);
      stage = 'launch';
      launching = fresh.productId;
      _launchedProducts.add(fresh.productId);
      final launched = await _store.buyNonConsumable(
        purchaseParam: PurchaseParam(
          // Android: the item of the free offer carries its offerToken.
          productDetails: fresh.purchase,
          // iOS StoreKit 2: becomes the transaction's appAccountToken (= userId UUID).
          applicationUserName: _userId,
        ),
      );
      if (launched) {
        // Último lançamento vence: sem elegibilidade agora, não conta como trial.
        fresh.trialEligible
            ? _trialProducts.add(fresh.productId)
            : _trialProducts.remove(fresh.productId);
        _trackEvent('purchase_started', {
          'product': fresh.productId,
          'has_trial': fresh.trialEligible,
        });
      } else {
        // A loja não abriu a compra: o produto não conta como lançado nesta sessão.
        _launchedProducts.remove(fresh.productId);
        _report('buy_$stage', StateError('not_launched'), StackTrace.current);
      }
      if (!launched && mounted) {
        state = state.copyWith(
          busy: false,
          canPurchase: true,
          error: 'storeUnavailable',
        );
      }
    } catch (error, stack) {
      // Falhou antes de a loja abrir a compra: desfaz a marca de "lançado nesta sessão".
      if (launching != null) _launchedProducts.remove(launching);
      _report('buy_$stage', error, stack);
      if (mounted) {
        state = state.copyWith(
          busy: false,
          canPurchase: true,
          error: 'storeUnavailable',
        );
      }
    }
  }

  Future<void> restore() async {
    if (state.busy || _userId == null || _listener == null) return;
    state = state.copyWith(
      busy: true,
      error: null,
      restoreNone: false,
      verifyDelayed: false,
    );
    try {
      _restoring = true;
      await _store.restorePurchases(applicationUserName: _userId);
      // Compras restauradas chegam pelo stream e são verificadas na fila: espera a fila
      // antes do refresh para não mostrar "nada a restaurar" no meio da verificação.
      await _queue;
      final result = (await _dio.post('/app/store-billing/refresh')).data;
      final valid = result['isValid'] == true || state.success;
      _trackEvent('restore_completed', {'valid': valid});
      _onVerified();
      if (valid) _unverified = null;
      // Uma verificação restaurada que ficou pendente/atrasada ou falhou não é "nenhuma
      // assinatura encontrada": mantém o estado que a fila deixou (verifyDelayed/erro/pending).
      final queueOutcome =
          state.verifyDelayed || state.error != null || state.pending;
      if (!valid && queueOutcome) {
        if (mounted) state = state.copyWith(busy: false);
        return;
      }
      if (mounted) {
        state = state.copyWith(
          busy: false,
          canPurchase: !valid,
          success: valid,
          pending: valid ? false : null,
          restoreNone: !valid,
        );
      }
    } catch (error, stack) {
      _report('restore', error, stack);
      if (mounted) {
        state = state.copyWith(busy: false, error: 'storeVerificationFailed');
      }
    } finally {
      _restoring = false;
    }
  }

  /// "Verificar agora" da compra pendente: pergunta ao backend (que reconcilia com a loja).
  /// Devolve `true` quando a assinatura já está ativa.
  Future<bool> refreshStatus() async {
    try {
      final result = (await _dio.post('/app/store-billing/refresh')).data;
      final valid = result is Map && result['isValid'] == true;
      if (valid) {
        _onVerified();
        if (mounted) state = state.copyWith(pending: false);
      }
      return valid;
    } catch (error, stack) {
      _report('refresh', error, stack);
      return false;
    }
  }

  /// "Tentar de novo" depois do `verify` atrasado: uma tentativa, sem backoff.
  Future<void> retryVerification() async {
    final purchase = _unverified;
    if (purchase == null || state.verifying) return;
    _queue = _queue.then((_) => _verify(purchase, retries: const []));
    await _queue;
  }

  /// O paywall já reagiu a sucesso/sem compras: limpa para a próxima abertura.
  void acknowledge() {
    if (!mounted) return;
    state = state.copyWith(
      success: false,
      restoreNone: false,
      verifyDelayed: false,
      error: null,
    );
    // Limpa cache de elegibilidade ao fechar paywall
    _eligibilityCache.clear();
  }

  Future<void> _process(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      if (!mounted) return;
      if (purchase.status == PurchaseStatus.pending) {
        // Ask to Buy / pagamento pendente: não chama o verify nem libera o treino. Quando a
        // loja concluir, o stream (ou a reconciliação do backend) ativa o acesso.
        _trackEvent('purchase_pending', {'product': purchase.productID});
        state = state.copyWith(busy: false, pending: true, error: null);
      } else if (purchase.status == PurchaseStatus.error ||
          purchase.status == PurchaseStatus.canceled) {
        if (purchase.status == PurchaseStatus.error) {
          _report(
            'purchase',
            purchase.error ?? StateError('unknown'),
            StackTrace.current,
          );
        } else {
          _trackEvent('purchase_cancelled', {'product': purchase.productID});
        }
        // Cancelado na folha nativa: volta ao paywall em silêncio.
        state = state.copyWith(
          busy: false,
          canPurchase: true,
          error: purchase.status == PurchaseStatus.error
              ? 'storeUnavailable'
              : null,
        );
      } else if (purchase.status == PurchaseStatus.purchased ||
          purchase.status == PurchaseStatus.restored) {
        await _verify(purchase, retries: verifyRetryDelays);
      }
    }
  }

  Future<void> _verify(
    PurchaseDetails purchase, {
    required List<Duration> retries,
  }) async {
    if (!mounted) return;
    state = state.copyWith(
      busy: true,
      verifying: true,
      verifyDelayed: false,
      error: null,
    );
    // StoreKit 2: purchaseID = numeric transaction id. Google: purchaseToken.
    final token = _provider == 'apple'
        ? purchase.purchaseID
        : purchase.verificationData.serverVerificationData;
    if (token == null || token.isEmpty) {
      _report('verify', StateError('Missing transaction'), StackTrace.current);
      if (mounted) {
        state = state.copyWith(
          busy: false,
          verifying: false,
          canPurchase: true,
          error: 'storeVerificationFailed',
        );
      }
      return;
    }
    for (var attempt = 0; ; attempt++) {
      try {
        final result = (await _dio.post(
          '/app/store-billing/verify',
          data: {'provider': _provider, 'token': token},
        )).data;
        final valid = result is Map && result['isValid'] == true;
        // `storeState: pending` ⇒ `isValid: false` (contrato store-billing): aguardando a loja.
        final storePending =
            !valid && result is Map && result['storeState'] == 'pending';
        // Never finish a purchase that has not been verified by our backend, nor one the
        // store still holds as pending (acknowledge/finish só depois da aprovação).
        if (!storePending && purchase.pendingCompletePurchase) {
          await _store.completePurchase(purchase);
        }
        if (storePending) {
          _trackEvent('purchase_pending', {'product': purchase.productID});
        } else if (purchase.status == PurchaseStatus.purchased) {
          final phase = result is Map ? result['offerPhase'] : null;
          _trackEvent('purchase_completed', {
            'product': purchase.productID,
            'valid': valid,
            'has_trial': phase is String
                ? phase == 'free_trial'
                : _trialProducts.contains(purchase.productID),
          });
        }
        _unverified = null;
        _onVerified();
        if (mounted) {
          state = state.copyWith(
            busy: false,
            verifying: false,
            verifyDelayed: false,
            success: valid,
            pending: valid ? false : (storePending ? true : null),
          );
        }
        return;
      } catch (error, stack) {
        final definitive = _isDefinitiveRejection(error);
        if (!definitive && attempt < retries.length) {
          await Future<void>.delayed(retries[attempt]);
          if (!mounted) return;
          continue;
        }
        // 409 = compra de outra conta. Transação reentregue pela loja que esta sessão não
        // abriu (ex.: outra pessoa no mesmo aparelho) não é finalizada nem mostrada aqui:
        // continua na fila para a conta dona. Também não vira erro no Crashlytics nem
        // `purchase_failed`: nada falhou para o usuário atual, que nem tentou comprar.
        final foreign =
            error is DioException &&
            error.response?.statusCode == 409 &&
            !_restoring &&
            !_launchedProducts.contains(purchase.productID);
        if (foreign) {
          if (mounted) {
            state = state.copyWith(busy: false, verifying: false);
          }
          return;
        }
        _report('verify', error, stack);
        // Recusa definitiva (outra conta, ambiente ou produto inválido) nunca será aceita:
        // finalizar só tira a transação da fila do StoreKit, que senão bloqueia novas compras
        // do produto (storekit_duplicate_product_object). O acesso continua decidido pelo backend.
        if (definitive && purchase.pendingCompletePurchase) {
          await _store.completePurchase(purchase);
        }
        _unverified = definitive ? null : purchase;
        if (mounted) {
          state = state.copyWith(
            busy: false,
            verifying: false,
            canPurchase: definitive,
            error: 'storeVerificationFailed',
            // Pagou e o backend ainda não confirmou: "Confirmando…" vira "ainda não".
            verifyDelayed: !definitive,
          );
        }
        return;
      }
    }
  }

  /// 4xx do backend, exceto sessão expirada, timeout e rate limit, que podem dar certo depois.
  static bool _isDefinitiveRejection(Object error) {
    final status = error is DioException ? error.response?.statusCode : null;
    return status != null &&
        status >= 400 &&
        status < 500 &&
        !const {401, 408, 429}.contains(status);
  }

  /// Só código e mensagem do erro da loja (sem token): ex. `storekit_duplicate_product_object`.
  void _report(String stage, Object error, StackTrace stack) {
    final (code, message) = switch (error) {
      PlatformException e => (e.code, e.message),
      IAPError e => (e.code, e.message),
      // Mensagens do payment são fixas (ex. "Purchase belongs to a different account").
      DioException e => (
        'http_${e.response?.statusCode ?? e.type.name}',
        _backendMessage(e.response?.data),
      ),
      StateError e => (e.message, null),
      TimeoutException _ => ('timeout', null),
      _ => (error.runtimeType.toString(), null),
    };
    // Reason estável (filtro no Crashlytics); a mensagem variável vai em custom key.
    _reportError(
      error,
      stack,
      'store_billing_${stage}_$code',
      detail: message == null || message.isEmpty
          ? null
          : (message.length > 120 ? message.substring(0, 120) : message),
    );
    _trackEvent('purchase_failed', {'stage': stage, 'code': code});
  }

  static String? _backendMessage(Object? data) {
    final message = data is Map ? data['message'] : null;
    return message is String ? message : null;
  }

  @override
  void dispose() {
    _listener?.cancel();
    super.dispose();
  }
}

final storeBillingProvider =
    StateNotifierProvider<StoreBillingController, StoreBillingState>((ref) {
      return StoreBillingController(ref.watch(apiClientProvider).dio, () {
        ref.invalidate(subscriptionProvider);
        // Renovação pode liberar o "novo plano" no dashboard.
        ref.invalidate(planProgressProvider);
        // Plano mudou: atualiza a user property `plan` e o tópico `plan_<x>`.
        unawaited(ref.read(userTelemetrySyncProvider).sync());
      });
    });

/// Compra aguardando aprovação: pelo retorno da loja nesta sessão ou pelo estado `pending`
/// que o backend devolve (sobrevive a reinícios do app).
final purchasePendingProvider = Provider.autoDispose<bool>((ref) {
  final local = ref.watch(storeBillingProvider.select((s) => s.pending));
  final subscription = ref.watch(subscriptionProvider).asData?.value;
  final remote =
      subscription != null &&
      !subscription.isValid &&
      subscription.storeState == 'pending';
  return local || remote;
});
