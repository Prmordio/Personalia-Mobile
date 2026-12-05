import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/billing/store_billing_controller.dart';
import '../../../core/billing/store_offers.dart';
import '../../../core/connectivity/connectivity.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/telemetry/app_telemetry.dart';

/// Resumo personalizado do topo (só no onboarding). Nunca diz "seu plano está pronto":
/// o plano só é gerado depois da compra.
class PaywallSummary {
  const PaywallSummary({
    required this.daysPerWeek,
    required this.focusLabel,
    required this.minutes,
  });
  final int daysPerWeek;
  final String focusLabel;
  final int minutes;
}

/// Paywall em tela cheia de todas as entradas (ADR 0002 / design W5). A loja decide a
/// elegibilidade ao trial; desconhecida ou com erro = sem nenhuma menção a "grátis".
class PaywallScreen extends ConsumerStatefulWidget {
  const PaywallScreen({
    super.key,
    required this.source,
    required this.onPurchased,
    required this.onDismiss,
    required this.onPending,
    this.summary,
  });

  /// `onboarding` | `home` | `menu` | `subscription_required` (`paywall_viewed.source`).
  final String source;
  final PaywallSummary? summary;

  /// Compra (ou restauração) confirmada pelo backend.
  final VoidCallback onPurchased;

  /// "Agora não" ou voltar.
  final VoidCallback onDismiss;

  /// A loja devolveu a compra como pendente e o usuário viu o aviso.
  final VoidCallback onPending;

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends ConsumerState<PaywallScreen> {
  String? _selectedId;
  bool _viewReported = false;
  bool _closing = false;

  StoreBillingController get _billing =>
      ref.read(storeBillingProvider.notifier);

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      // `initialize` já limpa ofertas, erro e resultados da sessão anterior numa emissão só.
      _billing.initialize();
    });
  }

  List<StorePlanOffer> _visibleOffers(StoreBillingState state) => [
    for (final offer in state.offers)
      if (offer.period != PlanPeriod.unknown) offer,
  ];

  StorePlanOffer? _selected(List<StorePlanOffer> offers) {
    if (offers.isEmpty) return null;
    return offers.where((o) => o.productId == _selectedId).firstOrNull ??
        offers.where((o) => o.period == PlanPeriod.monthly).firstOrNull ??
        offers.first;
  }

  void _dismiss() {
    if (_closing) return;
    _closing = true;
    AppTelemetry.instance.event('paywall_dismissed', {'source': widget.source});
    widget.onDismiss();
  }

  void _select(StorePlanOffer offer) {
    final current = _selected(_visibleOffers(ref.read(storeBillingProvider)));
    if (offer.productId == current?.productId) return;
    setState(() => _selectedId = offer.productId);
    AppTelemetry.instance.event('paywall_plan_selected', {
      'product': offer.productId,
      'source': widget.source,
    });
  }

  Future<void> _showPending() async {
    final l = context.l10n;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.paywallPendingTitle),
        content: Text(l.paywallPendingBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l.paywallPendingOk),
          ),
        ],
      ),
    );
    if (!mounted || _closing) return;
    _closing = true;
    widget.onPending();
  }

  void _onBillingChange(StoreBillingState? previous, StoreBillingState next) {
    if (next.success && previous?.success != true && !_closing) {
      _closing = true;
      _billing.acknowledge();
      widget.onPurchased();
      return;
    }
    if (next.restoreNone && previous?.restoreNone != true) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.paywallRestoreNone)));
      _billing.acknowledge();
    }
    if (next.pending && previous?.pending != true) _showPending();
    final offers = _visibleOffers(next);
    if (!_viewReported && !next.loading && offers.isNotEmpty) {
      _viewReported = true;
      AppTelemetry.instance.event('paywall_viewed', {
        'source': widget.source,
        'trial_eligible': _selected(offers)?.trialEligible == true,
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<StoreBillingState>(storeBillingProvider, _onBillingChange);
    final state = ref.watch(storeBillingProvider);
    final l = context.l10n;
    final offers = _visibleOffers(state);
    final selected = _selected(offers);
    final loading = state.loading || (offers.isEmpty && state.error == null);
    final failed = !loading && offers.isEmpty;
    final verifyingBlocks = state.verifying;
    final online = ref.watch(isOnlineProvider).asData?.value ?? true;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final large = scale >= 1.5;

    final content = <Widget>[
      Text(
        l.paywallTitle,
        style: Theme.of(context).textTheme.headlineSmall
            ?.copyWith(fontWeight: FontWeight.bold),
      ),
      if (widget.source == 'onboarding' && widget.summary != null) ...[
        const SizedBox(height: 8),
        Text(
          l.paywallPlanSummary(
            '${widget.summary!.daysPerWeek}',
            widget.summary!.focusLabel,
            '${widget.summary!.minutes}',
          ),
          style: Theme.of(context).textTheme.titleSmall,
        ),
      ],
      const SizedBox(height: 20),
      for (final benefit in [
        l.paywallBenefitPlan,
        l.paywallBenefitCamera,
        l.paywallBenefitAssistant,
        l.paywallBenefitReports,
      ])
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(
                child: Icon(
                  Icons.check,
                  size: large ? 18 : 22,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(benefit)),
            ],
          ),
        ),
      const SizedBox(height: 12),
      if (loading)
        Semantics(
          label: l.paywallLoading,
          liveRegion: true,
          child: _PlansSkeleton(stacked: large),
        )
      else if (failed)
        _LoadError(
          message: state.error == 'storeAlreadyActive'
              ? l.storeAlreadyActive
              : (online ? l.paywallLoadError : l.paywallOffline),
          onRetry: state.error == 'storeAlreadyActive'
              ? null
              : () => _billing.initialize(),
        )
      else
        _PlanCards(
          offers: offers,
          selected: selected!,
          stacked: large,
          onSelect: _select,
        ),
      const SizedBox(height: 20),
      if (!failed)
        Text(
          Theme.of(context).platform == TargetPlatform.iOS
              ? l.paywallRenewalNoticeIos
              : l.paywallRenewalNoticeAndroid,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      const SizedBox(height: 4),
      _LegalLinks(
        termsUrl: _billing.termsUrl,
        privacyUrl: _billing.privacyUrl,
        onRestore: state.busy ? null : _billing.restore,
      ),
    ];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        // Back do sistema = "Agora não" (um só significado); ignorado durante o verify.
        if (didPop || verifyingBlocks) return;
        _dismiss();
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                  child: Semantics(
                    label: l.paywallClose,
                    button: true,
                    excludeSemantics: true,
                    child: TextButton(
                      key: const Key('paywall-not-now'),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      onPressed: verifyingBlocks ? null : _dismiss,
                      child: Text(l.btnNotNow),
                    ),
                  ),
                ),
              ),
              // O overlay do verify cobre só o conteúdo: o "Agora não" fica acessível
              // (desabilitado enquanto confirma) em qualquer tamanho de fonte.
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: content,
                              ),
                            ),
                          ),
                          if (!failed)
                            _Footer(
                              offer: loading ? null : selected,
                              compact: large,
                              busy: state.busy || !state.canPurchase,
                              error: loading || state.verifyDelayed
                                  ? null
                                  : switch (state.error) {
                                      'storeUnavailable' => l.storeUnavailable,
                                      'storeAlreadyActive' =>
                                        l.storeAlreadyActive,
                                      'storeVerificationFailed' =>
                                        l.storeVerificationFailed,
                                      _ => null,
                                    },
                              onBuy: selected == null
                                  ? null
                                  : () => _billing.buy(selected),
                            ),
                        ],
                      ),
                    ),
                    if (state.verifying || state.verifyDelayed)
                      Positioned.fill(
                        child: _VerifyOverlay(
                          delayed: state.verifyDelayed,
                          onRetry: _billing.retryVerification,
                          onRestore: _billing.restore,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Preço formatado na moeda do storefront (o "{zero}" e o equivalente mensal do anual).
String formatStorePrice(BuildContext context, double value, String currency) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  try {
    return NumberFormat.simpleCurrency(
      locale: locale,
      name: currency,
    ).format(value);
  } catch (_) {
    return '$currency ${value.toStringAsFixed(2)}';
  }
}

class _PlanCards extends StatelessWidget {
  const _PlanCards({
    required this.offers,
    required this.selected,
    required this.stacked,
    required this.onSelect,
  });
  final List<StorePlanOffer> offers;
  final StorePlanOffer selected;
  final bool stacked;
  final ValueChanged<StorePlanOffer> onSelect;

  @override
  Widget build(BuildContext context) {
    final monthly = offers
        .where((o) => o.period == PlanPeriod.monthly)
        .firstOrNull;
    final cards = [
      for (final offer in offers)
        PaywallPlanCard(
          offer: offer,
          selected: offer.productId == selected.productId,
          savingsPercent: offer.period == PlanPeriod.yearly && monthly != null
              ? yearlySavingsPercent(monthly, offer)
              : null,
          onTap: () => onSelect(offer),
        ),
    ];
    if (stacked) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final card in cards)
            Padding(padding: const EdgeInsets.only(bottom: 12), child: card),
        ],
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < cards.length; i++) ...[
            if (i > 0) const SizedBox(width: 12),
            Expanded(child: cards[i]),
          ],
        ],
      ),
    );
  }
}

/// Card de plano do tipo radio: seleção indicada por borda **e** ícone (nunca só cor).
class PaywallPlanCard extends StatelessWidget {
  const PaywallPlanCard({
    super.key,
    required this.offer,
    required this.selected,
    required this.onTap,
    this.savingsPercent,
  });
  final StorePlanOffer offer;
  final bool selected;
  final VoidCallback onTap;
  final int? savingsPercent;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final yearly = offer.period == PlanPeriod.yearly;
    final name = yearly ? l.paywallPlanYearly : l.paywallPlanMonthly;
    final price = yearly
        ? l.paywallPriceYearly(offer.price)
        : l.paywallPriceMonthly(offer.price);
    final perMonth = yearly
        ? l.paywallYearlyPerMonth(
            formatStorePrice(context, offer.rawPrice / 12, offer.currencyCode),
          )
        : null;
    final save = savingsPercent == null
        ? null
        : l.paywallYearlySave('$savingsPercent');
    return Semantics(
      inMutuallyExclusiveGroup: true,
      selected: selected,
      button: true,
      excludeSemantics: true,
      label: l.paywallPlanSemantics(
        name,
        price,
        perMonth == null ? '' : ', $perMonth',
        save == null ? '' : ', $save',
      ),
      child: Material(
        color: selected
            ? scheme.primary.withValues(alpha: 0.08)
            : scheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: Key('paywall-plan-${offer.productId}'),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      selected
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      size: 20,
                      color: selected ? scheme.primary : scheme.outline,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                if (save != null) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.secondary.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      save,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 6),
                Text(price, style: Theme.of(context).textTheme.titleMedium),
                if (perMonth != null)
                  Text(perMonth, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Rodapé fixo: linha de cobrança (só quando elegível) + CTA. Enquanto carrega, o CTA fica
/// desabilitado e sem texto de oferta: nunca "grátis" antes da confirmação da loja.
class _Footer extends StatelessWidget {
  const _Footer({
    required this.offer,
    required this.compact,
    required this.busy,
    required this.onBuy,
    this.error,
  });
  final StorePlanOffer? offer;
  final bool compact;
  final bool busy;
  final VoidCallback? onBuy;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final offer = this.offer;
    final yearly = offer?.period == PlanPeriod.yearly;
    final lines = <String>[];
    String? cta;
    if (offer != null) {
      if (offer.trialEligible) {
        final locale = Localizations.localeOf(context).toLanguageTag();
        final date = DateFormat.MMMd(locale)
            .format(firstChargeDate(DateTime.now()));
        final zero = formatStorePrice(context, 0, offer.currencyCode);
        if (compact) {
          lines.add(
            yearly
                ? l.paywallTrialCompactYearly(zero, offer.price)
                : l.paywallTrialCompactMonthly(zero, offer.price),
          );
        } else {
          lines
            ..add(l.paywallTrialToday(zero))
            ..add(
              yearly
                  ? l.paywallTrialThenYearly(date, offer.price)
                  : l.paywallTrialThenMonthly(date, offer.price),
            );
        }
        cta = l.paywallCtaTrial;
      } else {
        cta = yearly
            ? l.paywallCtaYearly(offer.price)
            : l.paywallCtaMonthly(offer.price);
      }
    }
    final maxHeight = MediaQuery.sizeOf(context).height * 0.4;
    return Material(
      elevation: 8,
      color: Theme.of(context).colorScheme.surface,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: SingleChildScrollView(
          reverse: true,
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final line in lines)
                Text(
                  line,
                  key: Key('paywall-billing-${lines.indexOf(line)}'),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              ElevatedButton(
                key: const Key('paywall-cta'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: offer == null || busy ? null : onBuy,
                child: Text(cta ?? ' '),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LegalLinks extends StatelessWidget {
  const _LegalLinks({
    required this.termsUrl,
    required this.privacyUrl,
    required this.onRestore,
  });
  final String? termsUrl;
  final String? privacyUrl;
  final VoidCallback? onRestore;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Widget link(String label, VoidCallback? onTap) => TextButton(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 8),
      ),
      onPressed: onTap,
      child: Text(label),
    );
    void open(String url) =>
        launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    return Wrap(
      spacing: 4,
      children: [
        if (termsUrl != null && termsUrl!.startsWith('https://'))
          link(l.storeTerms, () => open(termsUrl!)),
        if (privacyUrl != null && privacyUrl!.startsWith('https://'))
          link(l.storePrivacy, () => open(privacyUrl!)),
        link(l.storeRestore, onRestore),
      ],
    );
  }
}

class _PlansSkeleton extends StatelessWidget {
  const _PlansSkeleton({required this.stacked});
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;
    Widget block() => Container(
      height: 96,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
    );
    if (stacked) {
      return Column(children: [block(), const SizedBox(height: 12), block()]);
    }
    return Row(
      children: [
        Expanded(child: block()),
        const SizedBox(width: 12),
        Expanded(child: block()),
      ],
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(
                child: Icon(Icons.warning_amber_rounded, color: scheme.error),
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(message)),
            ],
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: onRetry,
              child: Text(context.l10n.btnRetry),
            ),
          ],
        ],
      ),
    );
  }
}

/// "Confirmando sua assinatura…" e, depois das tentativas automáticas, "ainda não
/// conseguimos confirmar" com tentar de novo / restaurar. Nunca "falhou".
class _VerifyOverlay extends StatelessWidget {
  const _VerifyOverlay({
    required this.delayed,
    required this.onRetry,
    required this.onRestore,
  });
  final bool delayed;
  final VoidCallback onRetry;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    // Fica abaixo da barra do "Agora não", que volta a funcionar na variante "ainda não"
    // (leva à Home, que reconcilia a compra). Rola com fonte grande, sem overflow.
    return ColoredBox(
      color: Colors.black54,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Semantics(
                liveRegion: true,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: delayed
                      ? [
                          Text(
                            l.paywallVerifyDelayedTitle,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(l.paywallVerifyDelayedBody),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: onRetry,
                            child: Text(l.paywallVerifyRetry),
                          ),
                          TextButton(
                            onPressed: onRestore,
                            child: Text(l.storeRestore),
                          ),
                        ]
                      : [
                          const Center(child: CircularProgressIndicator()),
                          const SizedBox(height: 16),
                          Text(l.paywallVerifying, textAlign: TextAlign.center),
                        ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
