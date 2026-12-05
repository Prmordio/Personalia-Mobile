import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

/// Período de cobrança do produto, inferido do id configurado nas lojas.
enum PlanPeriod { monthly, yearly, unknown }

PlanPeriod planPeriodOf(String productId) {
  final id = productId.toLowerCase();
  if (id.contains('year') || id.contains('annual')) return PlanPeriod.yearly;
  if (id.contains('month')) return PlanPeriod.monthly;
  return PlanPeriod.unknown;
}

/// Um plano do paywall (um por `productId`), já com a oferta certa para comprar.
///
/// [purchase] é o item entregue à loja: no Android, o `GooglePlayProductDetails` da oferta
/// grátis quando ela existe (o `offerToken` dela), senão o do plano base. [price] é sempre
/// o preço recorrente do plano base, nunca o "R$ 0" da 1ª fase.
class StorePlanOffer {
  const StorePlanOffer({
    required this.productId,
    required this.purchase,
    required this.price,
    required this.rawPrice,
    required this.currencyCode,
    required this.trialEligible,
  });

  final String productId;
  final ProductDetails purchase;
  final String price;
  final double rawPrice;
  final String currencyCode;

  /// A loja confirmou a oferta de 7 dias grátis para este usuário. Desconhecido = `false`.
  final bool trialEligible;

  PlanPeriod get period => planPeriodOf(productId);

  StorePlanOffer withEligibility(bool eligible) => StorePlanOffer(
    productId: productId,
    purchase: purchase,
    price: price,
    rawPrice: rawPrice,
    currencyCode: currencyCode,
    trialEligible: eligible,
  );
}

/// 7 dias grátis no Play: fase de preço 0 com período `P7D` (ou `P1W`).
const _sevenDayPeriods = {'P7D', 'P1W'};

bool _isFreeSevenDayOffer(GooglePlayProductDetails item) {
  final index = item.subscriptionIndex;
  final offers = item.productDetails.subscriptionOfferDetails;
  if (index == null || offers == null || index >= offers.length) return false;
  final offer = offers[index];
  if (offer.offerId == null || offer.pricingPhases.isEmpty) return false;
  final first = offer.pricingPhases.first;
  return first.priceAmountMicros == 0 &&
      _sevenDayPeriods.contains(first.billingPeriod);
}

bool _isBasePlan(GooglePlayProductDetails item) {
  final index = item.subscriptionIndex;
  final offers = item.productDetails.subscriptionOfferDetails;
  if (index == null || offers == null || index >= offers.length) return false;
  return offers[index].offerId == null;
}

/// Preço recorrente (última fase) de qualquer oferta: usado só se o plano base não vier.
({String price, double raw, String currency})? _recurringPhase(
  GooglePlayProductDetails item,
) {
  final index = item.subscriptionIndex;
  final offers = item.productDetails.subscriptionOfferDetails;
  if (index == null || offers == null || index >= offers.length) return null;
  final phases = offers[index].pricingPhases;
  if (phases.isEmpty) return null;
  final last = phases.last;
  return (
    price: last.formattedPrice,
    raw: last.priceAmountMicros / 1000000.0,
    currency: last.priceCurrencyCode,
  );
}

/// Agrupa por `productId` o que a loja devolveu. O plugin Android cria um item por plano
/// base **e** um por oferta (ADR 0002, B4): sem agrupar, a oferta grátis apareceria como um
/// plano de "R$ 0". Ofertas pagas (preço introdutório) são ignoradas no MVP.
///
/// No iOS (um item por produto) a elegibilidade vem de [iosEligible] (StoreKit 2).
List<StorePlanOffer> groupStoreOffers(
  List<ProductDetails> products, {
  Map<String, bool> iosEligible = const {},
}) {
  final byId = <String, List<ProductDetails>>{};
  for (final product in products) {
    byId.putIfAbsent(product.id, () => []).add(product);
  }
  final offers = <StorePlanOffer>[];
  for (final MapEntry(key: id, value: items) in byId.entries) {
    final google = items.whereType<GooglePlayProductDetails>().toList();
    if (google.isEmpty) {
      final item = items.first;
      offers.add(
        StorePlanOffer(
          productId: id,
          purchase: item,
          price: item.price,
          rawPrice: item.rawPrice,
          currencyCode: item.currencyCode,
          trialEligible: iosEligible[id] == true,
        ),
      );
      continue;
    }
    final base = google.where(_isBasePlan).firstOrNull;
    final trial = google.where(_isFreeSevenDayOffer).firstOrNull;
    final recurring = base == null
        ? _recurringPhase(trial ?? google.first)
        : null;
    offers.add(
      StorePlanOffer(
        productId: id,
        purchase: trial ?? base ?? google.first,
        price: base?.price ?? recurring?.price ?? google.first.price,
        rawPrice: base?.rawPrice ?? recurring?.raw ?? google.first.rawPrice,
        currencyCode:
            base?.currencyCode ??
            recurring?.currency ??
            google.first.currencyCode,
        trialEligible: trial != null,
      ),
    );
  }
  // Mensal primeiro (pré-selecionado no MVP), depois anual, depois o resto.
  offers.sort((a, b) => a.period.index.compareTo(b.period.index));
  return offers;
}

/// Economia do anual frente a 12 mensalidades, arredondada para baixo (nunca exagera).
/// `null` em moedas diferentes, preço inválido ou economia abaixo de 5% (selo oculto).
int? yearlySavingsPercent(StorePlanOffer monthly, StorePlanOffer yearly) {
  if (monthly.currencyCode != yearly.currencyCode) return null;
  final twelveMonths = monthly.rawPrice * 12;
  if (twelveMonths <= 0 || yearly.rawPrice <= 0) return null;
  final percent = ((twelveMonths - yearly.rawPrice) / twelveMonths * 100)
      .floor();
  return percent >= 5 ? percent : null;
}

/// Data da 1ª cobrança de quem começa o trial agora (fim dos 7 dias).
DateTime firstChargeDate(DateTime now) => now.add(const Duration(days: 7));
