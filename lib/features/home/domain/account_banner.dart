import '../data/app_api.dart';

/// Banner de conta da Home: só aparece quando a assinatura pede uma ação.
enum AccountBannerKind {
  /// Cobrança recusada; a loja mantém o acesso até `dueDate` (tom de alerta).
  grace('grace'),

  /// Período grátis termina em até [AccountBannerInfo.trialWarningDays] dias (tom neutro).
  trialEnding('trial_ending'),

  /// Renovação desligada e o acesso acaba em até [AccountBannerInfo.canceledWarningDays] dias.
  canceled('canceled');

  const AccountBannerKind(this.analyticsName);
  final String analyticsName;
}

class AccountBannerInfo {
  const AccountBannerInfo({required this.kind, this.daysLeft});
  final AccountBannerKind kind;

  /// Dias de calendário até `dueDate` (0 = hoje); `null` quando não se aplica.
  final int? daysLeft;

  static const trialWarningDays = 3;
  static const canceledWarningDays = 7;
}

/// Assinatura ativa, trial com mais de 3 dias ou sem assinatura (tratado pelo card de
/// bloqueio) não geram banner.
AccountBannerInfo? resolveAccountBanner(
  SubscriptionInfo subscription, {
  required DateTime now,
}) {
  if (!subscription.isValid) return null;
  if (subscription.isInGracePeriod) {
    return const AccountBannerInfo(kind: AccountBannerKind.grace);
  }
  final due = subscription.dueDate;
  if (due == null) return null;
  final days = _daysUntil(due, now);
  if (days < 0) return null;
  if (subscription.isFreeTrial && days <= AccountBannerInfo.trialWarningDays) {
    return AccountBannerInfo(
      kind: AccountBannerKind.trialEnding,
      daysLeft: days,
    );
  }
  if (subscription.isRenewalCanceled &&
      days <= AccountBannerInfo.canceledWarningDays) {
    return AccountBannerInfo(kind: AccountBannerKind.canceled, daysLeft: days);
  }
  return null;
}

int _daysUntil(DateTime due, DateTime now) {
  // Datas de calendário no fuso do aparelho (a API manda ISO em UTC).
  final d = due.toLocal();
  final n = now.toLocal();
  return DateTime.utc(
    d.year,
    d.month,
    d.day,
  ).difference(DateTime.utc(n.year, n.month, n.day)).inDays;
}
