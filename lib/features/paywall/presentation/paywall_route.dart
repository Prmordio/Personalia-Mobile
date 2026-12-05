import 'package:flutter/material.dart';

import 'paywall_screen.dart';

/// Resultado do paywall aberto como rota (`/paywall?source=...`).
enum PaywallOutcome { purchased, pending, dismissed }

/// Fontes aceitas em `paywall_viewed.source`; qualquer outra vira `home`.
const paywallSources = {'home', 'menu', 'subscription_required'};

String normalizePaywallSource(String? source) =>
    paywallSources.contains(source) ? source! : 'home';

/// Paywall fora do onboarding: `fullscreenDialog`, sem resumo personalizado. Fecha com o
/// resultado; quem abriu decide o que fazer (gerar treino, só liberar, nada).
class PaywallRoutePage extends StatelessWidget {
  const PaywallRoutePage({super.key, required this.source});
  final String source;

  @override
  Widget build(BuildContext context) {
    void close(PaywallOutcome outcome) => Navigator.of(context).pop(outcome);
    return PaywallScreen(
      source: source,
      onPurchased: () => close(PaywallOutcome.purchased),
      onDismiss: () => close(PaywallOutcome.dismissed),
      onPending: () => close(PaywallOutcome.pending),
    );
  }
}
