import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/billing/store_billing_controller.dart';
import '../../home/data/app_api.dart';
import '../../home/presentation/subscription_checkout.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/remote_config/feature_flags.dart';
import '../../../core/providers.dart';
import '../../../core/startup_task.dart';
import '../../../core/theme/theme_mode_controller.dart';
import '../../../core/widgets/app_shell.dart';
import '../../account/state/account_deletion_service.dart';
import '../../auth/state/biometric_login_service.dart';
import '../../feature_tour/state/feature_tour_store.dart';

class MenuScreen extends ConsumerWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    // "Tirar dúvidas" saiu: é o mesmo que o FAB (ambos dependem de `assistantEnabled`).
    final assistantEnabled = ref.watch(featureFlagsProvider).assistantEnabled;
    final training = [
      (l.menuCurrentWorkout, Icons.fitness_center, '/workout/current'),
      (l.menuHistory, Icons.history, '/workout/last'),
      if (assistantEnabled) (l.menuSearchMachine, Icons.photo_camera, '/assistant?machine=1'),
      (l.menuTrainingPreferences, Icons.tune, '/account/preferences'),
      (l.menuReplayWorkoutTour, Icons.school_outlined, '/workout/today?tour=1'),
      (l.menuReplayExecutionTour, Icons.timer_outlined, '/workout/tutorial/execution?source=menu'),
    ];

    ListTile link((String, IconData, String) item) => ListTile(
          leading: Icon(item.$2),
          title: Text(item.$1),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push(item.$3),
        );

    return Scaffold(
      appBar: AppBar(title: Text(l.menuTitle)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: fabListBottomPadding),
        children: [
          _SectionHeader(l.menuSectionTraining),
          for (final item in training) link(item),
          _SectionHeader(l.menuSectionAccount),
          const _SubscriptionTile(),
          link((l.menuUpdateProfile, Icons.person, '/account/profile')),
          const _BiometricToggle(),
          _SectionHeader(l.menuSectionApp),
          ListTile(
            leading: const Icon(Icons.lightbulb_outline),
            title: Text(l.menuReplayTour),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => ref.read(featureTourReplayProvider.notifier).state++,
          ),
          ListTile(
            leading: const Icon(Icons.brightness_6_outlined),
            title: Text(l.menuAppearance),
            trailing: DropdownButton<ThemeMode>(
              value: ref.watch(themeModeProvider),
              underline: const SizedBox.shrink(),
              items: [
                DropdownMenuItem(
                  value: ThemeMode.system,
                  child: Text(l.appearanceSystem),
                ),
                DropdownMenuItem(value: ThemeMode.light, child: Text(l.appearanceLight)),
                DropdownMenuItem(value: ThemeMode.dark, child: Text(l.appearanceDark)),
              ],
              onChanged: (mode) async {
                if (mode == null) return;
                try {
                  await ref.read(themeModeProvider.notifier).select(mode);
                } catch (_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l.errAppearanceSave)),
                    );
                  }
                }
              },
            ),
          ),
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(l.menuLanguage),
            trailing: _LanguageDropdown(),
          ),
          const Divider(),
          ListTile(
            leading: Icon(Icons.logout, color: scheme.error),
            title: Text(l.menuLogout, style: TextStyle(color: scheme.error)),
            onTap: () async {
              await ref.read(tokenStorageProvider).clear();
              ref.read(authRefreshProvider).value++;
            },
          ),
          const _DeleteAccountTile(),
          // Diagnóstico: só aparece quando algum serviço nativo falhou ao subir.
          if (startupFailures.isNotEmpty) ...[
            const Divider(),
            for (final failure in startupFailures)
              ListTile(
                dense: true,
                leading: Icon(
                  Icons.warning_amber_outlined,
                  color: scheme.error,
                ),
                title: SelectableText(
                  failure,
                  style: TextStyle(color: scheme.error, fontSize: 12),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Semantics(
        header: true,
        child: Text(
          title,
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.primary),
        ),
      ),
    );
  }
}

/// Linha "Assinatura" com o status no subtítulo (design W7). Assinatura de loja ativa ou em
/// trial abre o gerenciamento da loja; inativa abre o paywall; compra pendente verifica de
/// novo. Pagamento pendente ganha ícone de alerta e texto em `secondary` (nunca só cor).
class _SubscriptionTile extends ConsumerWidget {
  const _SubscriptionTile();

  static String? subtitle(BuildContext context, SubscriptionInfo s, {bool purchasePending = false}) {
    final l = context.l10n;
    final due = s.dueDate;
    final date = due == null ? null : MaterialLocalizations.of(context).formatCompactDate(due.toLocal());
    if (!s.isValid && purchasePending) return l.menuSubscriptionPurchasePending;
    if (!s.isValid) return l.menuSubscriptionInactive;
    final trial = s.storeTrial;
    if (trial != null && !s.isInGracePeriod) {
      if (!trial.willRenew) {
        return l.menuSubscriptionCanceled(MaterialLocalizations.of(context).formatCompactDate(trial.endsAt.toLocal()));
      }
      final locale = Localizations.localeOf(context).toLanguageTag();
      return l.menuSubscriptionStoreTrial(DateFormat.MMMd(locale).format(trial.endsAt.toLocal()));
    }
    if (s.isInGracePeriod) return date == null ? l.subscriptionPaymentPending : l.menuSubscriptionPending(date);
    if (s.isFreeTrial) return date == null ? l.subscriptionFreeTrial : l.menuSubscriptionTrial(date);
    if (s.isRenewalCanceled) return date == null ? l.subscriptionRenewalCanceled : l.menuSubscriptionCanceled(date);
    return date == null ? l.menuSubscriptionActiveNoDate : l.menuSubscriptionActive(date);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subscription = ref.watch(subscriptionProvider).asData?.value;
    final purchasePending = ref.watch(purchasePendingProvider);
    final pending = subscription?.isInGracePeriod == true;
    final accent = pending ? Theme.of(context).colorScheme.secondary : null;
    final status = subscription == null ? null : subtitle(context, subscription, purchasePending: purchasePending);
    return ListTile(
      leading: Icon(pending ? Icons.warning_amber_rounded : Icons.subscriptions_outlined, color: accent),
      title: Text(context.l10n.menuSubscription, style: TextStyle(color: accent)),
      subtitle: status == null ? null : Text(status, style: TextStyle(color: accent)),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => _onTap(context, ref, subscription, purchasePending),
    );
  }

  Future<void> _onTap(BuildContext context, WidgetRef ref, SubscriptionInfo? subscription, bool purchasePending) async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    if (subscription != null && !subscription.isValid && purchasePending) {
      final approved = await ref.read(storeBillingProvider.notifier).refreshStatus();
      messenger.showSnackBar(SnackBar(content: Text(approved ? l.storePurchaseConfirmed : l.homePendingStill)));
      return;
    }
    // Loja (ativa, em trial, cancelada ou em carência): tudo se resolve na loja.
    if (subscription != null && subscription.isValid && subscription.provider != null) {
      await openStoreManagement(context);
      return;
    }
    if (!context.mounted) return;
    await openSubscriptionCheckout(context, ref, source: 'menu');
  }
}

class _LanguageDropdown extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final locale = ref.watch(localeProvider);

    return DropdownButton<Locale?>(
      value: locale,
      underline: const SizedBox.shrink(),
      items: [
        DropdownMenuItem(value: null, child: Text(l.langSystem)),
        DropdownMenuItem(value: const Locale('pt'), child: Text(l.langPortuguese)),
        DropdownMenuItem(value: const Locale('en'), child: Text(l.langEnglish)),
        DropdownMenuItem(value: const Locale('es'), child: Text(l.langSpanish)),
      ],
      onChanged: (selected) async {
        try {
          await ref.read(localeProvider.notifier).select(selected);
        } catch (_) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l.errLanguageSave)),
            );
          }
        }
      },
    );
  }
}

/// Liga/desliga o login por biometria neste aparelho. Some se o aparelho não tiver biometria.
class _BiometricToggle extends ConsumerStatefulWidget {
  const _BiometricToggle();

  @override
  ConsumerState<_BiometricToggle> createState() => _BiometricToggleState();
}

class _BiometricToggleState extends ConsumerState<_BiometricToggle> {
  bool? _enabled;
  bool _available = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final service = ref.read(biometricLoginServiceProvider);
    final enabled = await service.isEnabled();
    final available = enabled || await service.canEnable();
    if (!mounted) return;
    setState(() {
      _enabled = enabled;
      _available = available;
    });
  }

  Future<void> _toggle(bool value) async {
    setState(() => _busy = true);
    final service = ref.read(biometricLoginServiceProvider);
    var ok = true;
    if (value) {
      ok = await service.enable();
    } else {
      await service.disable();
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.errBiometricToggleFailed)),
      );
    }
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_enabled == null || !_available) return const SizedBox.shrink();
    return SwitchListTile(
      secondary: const Icon(Icons.fingerprint),
      title: Text(context.l10n.biometricToggleTitle),
      subtitle: Text(context.l10n.biometricToggleSubtitle),
      value: _enabled!,
      onChanged: _busy ? null : _toggle,
    );
  }
}

/// Exclusão da conta: pede confirmação num modal e, confirmada, apaga a conta e desloga.
class _DeleteAccountTile extends ConsumerWidget {
  const _DeleteAccountTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return ListTile(
      key: const Key('menu-delete-account'),
      leading: Icon(Icons.delete_forever_outlined, color: Theme.of(context).colorScheme.error),
      title: Text(l.menuDeleteAccount, style: TextStyle(color: Theme.of(context).colorScheme.error)),
      onTap: () => _confirmAndDelete(context, ref),
    );
  }

  Future<void> _confirmAndDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => const _DeleteAccountDialog(),
    );
    if (confirmed != true || !context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    final l = context.l10n;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const PopScope(canPop: false, child: Center(child: CircularProgressIndicator())),
    );
    final navigator = Navigator.of(context, rootNavigator: true);
    try {
      await ref.read(accountDeletionServiceProvider).deleteAccount();
      navigator.pop();
      messenger.showSnackBar(SnackBar(content: Text(l.deleteAccountDone)));
    } catch (_) {
      navigator.pop();
      messenger.showSnackBar(SnackBar(content: Text(l.errDeleteAccount)));
    }
  }
}

class _DeleteAccountDialog extends StatelessWidget {
  const _DeleteAccountDialog();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      icon: Icon(Icons.warning_amber_rounded, color: Theme.of(context).colorScheme.error),
      title: Text(l.deleteAccountTitle),
      content: SingleChildScrollView(child: Text(l.deleteAccountMessage)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l.deleteAccountCancel),
        ),
        FilledButton(
          key: const Key('delete-account-confirm'),
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
            foregroundColor: Theme.of(context).colorScheme.onError,
          ),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l.deleteAccountConfirm),
        ),
      ],
    );
  }
}
