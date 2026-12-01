import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/telemetry/app_telemetry.dart';
import '../../data/app_api.dart';
import '../../domain/account_banner.dart';
import '../subscription_checkout.dart';

String _storeName(String? provider) =>
    provider == 'apple' ? 'App Store' : 'Google Play';

/// Banner de conta: só os estados da assinatura que pedem ação (pagamento pendente, teste
/// acabando, renovação cancelada perto do fim). Assinatura ativa não mostra nada.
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
    final due = subscription.dueDate;
    final dueLabel = due == null
        ? null
        : MaterialLocalizations.of(context).formatCompactDate(due.toLocal());
    final warning = banner.kind == AccountBannerKind.grace;

    final (String title, String? body, IconData icon) = switch (banner.kind) {
      AccountBannerKind.grace => (
        l.subscriptionPaymentPending,
        dueLabel == null
            ? null
            : l.subscriptionGraceUntil(
                _storeName(subscription.provider),
                dueLabel,
              ),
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
          if (banner.kind == AccountBannerKind.trialEnding) {
            openSubscriptionCheckout(context, ref);
          } else {
            showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              builder: (_) => const StoreSubscriptionSheet(),
            );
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

/// Sem assinatura: o plano continua salvo; o único botão cheio da Home é o "Assinar".
class SubscriptionLockedCard extends ConsumerWidget {
  const SubscriptionLockedCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                  child: Icon(
                    Icons.lock_outline,
                    size: 16,
                    color: scheme.onSurfaceVariant,
                  ),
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
              l.homeLockedTitle,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              l.homeLockedBody,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => openSubscriptionCheckout(context, ref),
              child: Text(l.subscriptionButton),
            ),
          ],
        ),
      ),
    );
  }
}
