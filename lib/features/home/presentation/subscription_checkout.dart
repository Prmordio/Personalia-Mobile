import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/locale/locale_controller.dart';
import '../../paywall/presentation/paywall_route.dart';
import '../data/app_api.dart';
import '../state/workout_generation_controller.dart';

/// Abre o paywall em tela cheia (`/paywall`). Assinatura paga já ativa (loja ou Mercado
/// Pago) não vê o paywall: recebe o aviso de assinatura ativa. [source] identifica a
/// entrada no funil (`paywall_viewed`): `home`, `menu`, `subscription_required`.
Future<void> openSubscriptionCheckout(
  BuildContext context,
  WidgetRef ref, {
  String source = 'home',
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final l = context.l10n;
  try {
    final subscription = await ref.read(appApiProvider).getSubscription();
    if (subscription.isValid && !subscription.isFreeTrial) {
      messenger.showSnackBar(
        SnackBar(content: Text(l.subscriptionAlreadyActive)),
      );
      return;
    }
  } catch (_) {
    // Sem a checagem o paywall abre do mesmo jeito: a compra recheca o acesso antes.
  }
  if (!context.mounted) return;
  final outcome = await context.push<PaywallOutcome>(
    '/paywall?source=${normalizePaywallSource(source)}',
  );
  if (!context.mounted || outcome != PaywallOutcome.purchased) return;
  await onPaywallPurchased(context, ref);
}

/// Depois da compra verificada fora do onboarding: sem plano, dispara a geração (a Home
/// mostra o progresso no card do treino); com plano, só libera o acesso.
Future<void> onPaywallPurchased(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  final l = context.l10n;
  CurrentWorkout? plan;
  try {
    plan = await ref.read(appApiProvider).getCurrentWorkout();
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text(l.storePurchaseConfirmed)));
    return;
  }
  if (plan != null) {
    messenger.showSnackBar(SnackBar(content: Text(l.storePurchaseConfirmed)));
    return;
  }
  final language = ref.read(localeProvider)?.languageCode ?? 'pt';
  final outcome = await ref
      .read(workoutGenerationProvider.notifier)
      .generate(language: language);
  if (outcome == GenerateOutcome.failed) {
    messenger.showSnackBar(SnackBar(content: Text(l.errCannotStartGeneration)));
  }
}

/// Gerenciamento da assinatura na loja do aparelho (trial, renovação, pagamento).
Future<void> openStoreManagement(BuildContext context) => launchUrl(
  Uri.parse(
    Theme.of(context).platform == TargetPlatform.iOS
        ? 'https://apps.apple.com/account/subscriptions'
        : 'https://play.google.com/store/account/subscriptions',
  ),
  mode: LaunchMode.externalApplication,
);

/// Mostrado quando o "Gerar meu treino" é recusado por falta de assinatura.
Future<void> showSubscriptionRequiredDialog(
  BuildContext context,
  WidgetRef ref,
) {
  final l = context.l10n;
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l.subscriptionRequiredTitle),
      content: Text(l.subscriptionRequiredDesc),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(l.btnNotNow),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.of(dialogContext).pop();
            openSubscriptionCheckout(
              context,
              ref,
              source: 'subscription_required',
            );
          },
          child: Text(l.homeNeverSubscribedCta),
        ),
      ],
    ),
  );
}
