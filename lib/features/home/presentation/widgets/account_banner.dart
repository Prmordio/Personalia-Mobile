import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/billing/store_billing_controller.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/locale/locale_controller.dart';
import '../../../../core/telemetry/app_telemetry.dart';
import '../../data/app_api.dart';
import '../../domain/account_banner.dart';
import '../../state/workout_generation_controller.dart';
import '../subscription_checkout.dart';

String _storeName(String? provider) =>
    provider == 'apple' ? 'App Store' : 'Google Play';

/// Banner de conta: só os estados da assinatura que pedem ação (pagamento pendente, teste
/// acabando, renovação cancelada perto do fim, 1ª cobrança do trial da loja chegando).
/// Assinatura ativa não mostra nada.
class AccountBanner extends ConsumerWidget {
  const AccountBanner({
    super.key,
    required this.subscription,
    required this.banner,
  });
  final SubscriptionInfo subscription;
  final AccountBannerInfo banner;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final due = subscription.dueDate ?? subscription.storeTrial?.endsAt;
    final dueLabel = due == null
        ? null
        : MaterialLocalizations.of(context).formatCompactDate(due.toLocal());
    final warning = banner.kind == AccountBannerKind.grace;
    final store = _storeName(subscription.provider);

    final (String title, String? body, IconData icon) = switch (banner.kind) {
      AccountBannerKind.grace => (
        l.subscriptionPaymentPending,
        dueLabel == null ? null : l.subscriptionGraceUntil(store, dueLabel),
        Icons.warning_amber_rounded,
      ),
      AccountBannerKind.trialEnding => (
        (banner.daysLeft ?? 0) <= 0
            ? l.subscriptionTrialEndsToday
            : l.subscriptionTrialEndsSoon(banner.daysLeft!),
        l.subscriptionTrialEndsSoonBody,
        Icons.card_giftcard_outlined,
      ),
      AccountBannerKind.canceled => (
        l.subscriptionRenewalCanceled,
        dueLabel == null ? null : l.subscriptionAccessUntil(dueLabel),
        Icons.schedule,
      ),
      AccountBannerKind.storeTrialRenewing => (
        l.subscriptionTrialRenewsOn(
          DateFormat.MMMd(Localizations.localeOf(context).toLanguageTag())
              .format((subscription.storeTrial?.endsAt ?? due)!.toLocal()),
        ),
        l.subscriptionTrialRenewsBody(store),
        Icons.event_outlined,
      ),
    };

    // Laranja só como fundo translúcido: texto pequeno em laranja sobre surface não passa AA.
    final background = warning
        ? scheme.secondary.withValues(alpha: 0.16)
        : scheme.surfaceContainerHigh;
    final iconColor = warning ? scheme.secondary : scheme.onSurfaceVariant;

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          AppTelemetry.instance.event('home_banner_tapped', {
            'kind': banner.kind.analyticsName,
          });
          // Trial antigo do backend → paywall; os demais (inclusive o trial da loja) se
          // resolvem no gerenciamento da loja.
          if (banner.opensStoreManagement) {
            openStoreManagement(context);
          } else {
            openSubscriptionCheckout(context, ref);
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              ExcludeSemantics(child: Icon(icon, color: iconColor)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: scheme.onSurface,
                      ),
                    ),
                    if (body != null)
                      Text(body, style: TextStyle(color: scheme.onSurface)),
                  ],
                ),
              ),
              ExcludeSemantics(
                child: Icon(
                  Icons.chevron_right,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Sem assinatura. [neverSubscribed] = sem plano e sem assinatura (pulou o paywall): copy
/// "Seu treino personalizado está a um passo" + "Ver planos" (US7). Com plano salvo, o
/// único botão cheio da Home é o "Assinar".
class SubscriptionLockedCard extends ConsumerWidget {
  const SubscriptionLockedCard({super.key, this.neverSubscribed = false});
  final bool neverSubscribed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final title = neverSubscribed
        ? l.homeNeverSubscribedTitle
        : l.homeLockedTitle;
    final body = neverSubscribed ? l.homeNeverSubscribedBody : l.homeLockedBody;
    final cta = neverSubscribed
        ? l.homeNeverSubscribedCta
        : l.subscriptionButton;
    return _LockedCardFrame(
      icon: Icons.lock_outline,
      title: title,
      body: body,
      action: ElevatedButton(
        key: const Key('home-locked-cta'),
        onPressed: () => openSubscriptionCheckout(context, ref),
        child: Text(cta),
      ),
    );
  }
}

/// Compra aguardando aprovação (Ask to Buy / pagamento pendente): o treino não é gerado
/// até a loja aprovar. "Verificar agora" pergunta ao backend de novo.
class PurchasePendingCard extends ConsumerStatefulWidget {
  const PurchasePendingCard({super.key, required this.hasPlan});
  final bool hasPlan;

  @override
  ConsumerState<PurchasePendingCard> createState() =>
      _PurchasePendingCardState();
}

class _PurchasePendingCardState extends ConsumerState<PurchasePendingCard> {
  bool _checking = false;

  Future<void> _check() async {
    setState(() => _checking = true);
    final messenger = ScaffoldMessenger.of(context);
    final l = context.l10n;
    final approved = await ref
        .read(storeBillingProvider.notifier)
        .refreshStatus();
    if (!mounted) return;
    setState(() => _checking = false);
    if (!approved) {
      messenger.showSnackBar(SnackBar(content: Text(l.homePendingStill)));
      return;
    }
    if (widget.hasPlan) {
      messenger.showSnackBar(SnackBar(content: Text(l.storePurchaseConfirmed)));
      return;
    }
    final language = ref.read(localeProvider)?.languageCode ?? 'pt';
    await ref
        .read(workoutGenerationProvider.notifier)
        .generate(language: language);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return _LockedCardFrame(
      icon: Icons.hourglass_empty,
      title: l.homePendingTitle,
      body: l.homePendingBody,
      action: OutlinedButton(
        key: const Key('home-pending-check'),
        onPressed: _checking ? null : _check,
        child: Text(l.homePendingCheck),
      ),
    );
  }
}

class _LockedCardFrame extends StatelessWidget {
  const _LockedCardFrame({
    required this.icon,
    required this.title,
    required this.body,
    required this.action,
  });
  final IconData icon;
  final String title;
  final String body;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                ExcludeSemantics(
                  child: Icon(icon, size: 16, color: scheme.onSurfaceVariant),
                ),
                const SizedBox(width: 6),
                Text(
                  l.homeLockedOverline.toUpperCase(),
                  style: TextStyle(
                    color: scheme.onSurfaceVariant,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(body, style: TextStyle(color: scheme.onSurfaceVariant)),
            const SizedBox(height: 16),
            action,
          ],
        ),
      ),
    );
  }
}
