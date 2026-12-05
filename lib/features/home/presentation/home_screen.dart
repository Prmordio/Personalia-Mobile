import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/billing/store_billing_controller.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/telemetry/app_telemetry.dart';
import '../../../core/widgets/app_shell.dart';
import '../../account/state/account_providers.dart';
import '../../auth/presentation/biometric_offer_gate.dart';
import '../../reports/data/reports_api.dart';
import '../../workout/state/active_workout_session.dart';
import '../../workout/state/completed_workout_session.dart';
import '../../workout/state/workout_session_cache.dart';
import '../data/app_api.dart';
import '../domain/account_banner.dart';
import '../domain/home_greeting.dart';
import '../domain/home_hero_state.dart';
import '../state/feature_access.dart';
import '../state/today_workout_override.dart';
import 'widgets/account_banner.dart';
import 'widgets/home_skeleton.dart';
import 'widgets/no_workout_card.dart';
import 'widgets/plan_event_card.dart';
import 'widgets/tip_card.dart';
import 'widgets/today_workout_card.dart';
import 'widgets/week_strip_card.dart';

/// Home: responde "o que eu faço hoje?". Ordem fixa: [banner de conta] → [card de evento] →
/// Treino de hoje → Sua semana → Dica do dia. Os providers carregam em paralelo; cada card
/// some sozinho se o seu dado falhar.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _viewReported = false;

  void _refresh() {
    ref.invalidate(currentWorkoutProvider);
    ref.invalidate(todayTipProvider);
    ref.invalidate(todayWorkoutProvider);
    ref.invalidate(progressProvider);
    ref.invalidate(planProgressProvider);
    ref.invalidate(subscriptionProvider);
    ref.invalidate(weeklySummaryProvider);
    ref.invalidate(frequencyReportProvider);
    ref.invalidate(accountStatusProvider);
  }

  /// `home_viewed` uma vez por montagem, quando o estado do hero já é conhecido.
  void _reportView(
    HomeHeroState state, {
    required bool hasBanner,
    required bool hasEventCard,
  }) {
    if (_viewReported) return;
    _viewReported = true;
    AppTelemetry.instance.event('home_viewed', {
      'state': state.analyticsName,
      'has_banner': hasBanner,
      'has_event_card': hasEventCard,
    });
  }

  @override
  Widget build(BuildContext context) {
    final workoutAsync = ref.watch(currentWorkoutProvider);
    final todayWorkoutAsync = ref.watch(effectiveTodayWorkoutProvider);
    final subscriptionAsync = ref.watch(subscriptionProvider);
    final isActive = ref.watch(featureAccessProvider);
    final purchasePending = ref.watch(purchasePendingProvider);
    ref.watch(activeWorkoutSessionProvider);
    final cachedSession = ref.read(workoutSessionCacheProvider).active;
    final completedLocal = ref.watch(completedWorkoutSessionProvider);
    final cachedToday = todayWorkoutAsync.asData?.value;
    // Offline com sessão em cache (ou treino concluído agora): o hero continua funcional.
    final hasOfflineHero =
        (cachedSession != null && cachedToday != null) ||
        completedLocal?.isToday() == true;
    Widget offlineHero() => TodayWorkoutCard(
      todayAsync: todayWorkoutAsync,
      plan: null,
      isActive: isActive,
    );

    final subscription = subscriptionAsync.asData?.value;
    final banner = subscription == null
        ? null
        : resolveAccountBanner(subscription, now: DateTime.now());
    final progressAsync = ref.watch(planProgressProvider);
    final progress = progressAsync.asData?.value;
    // `home_viewed` só depois que tudo o que define o estado e as props chegou (ou falhou):
    // reportar cedo contaria descanso como "a fazer" e banner/evento como ausentes.
    final viewInputsSettled =
        !todayWorkoutAsync.isLoading &&
        !subscriptionAsync.isLoading &&
        !progressAsync.isLoading;
    final hasEventCard =
        isActive && progress != null && isPlanEventEligible(progress);

    // Sem plano e sem assinatura (pulou o paywall): "Ver planos" em vez de "Gerar meu treino",
    // que só levaria ao "assinatura necessária". Compra pendente tem card próprio.
    final neverSubscribed =
        subscription != null && !isActive && !purchasePending;
    final hero = workoutAsync.when(
      data: (workout) {
        if (workout == null) {
          if (hasOfflineHero) return offlineHero();
          if (purchasePending && !isActive) {
            return const PurchasePendingCard(hasPlan: false);
          }
          return neverSubscribed
              ? const SubscriptionLockedCard(neverSubscribed: true)
              : const NoWorkoutCard();
        }
        final status = watchTodaySessionStatus(ref, cachedToday);
        if (viewInputsSettled) {
          _reportView(
            resolveHomeHeroState(
              inProgress: status.inProgress,
              doneToday: status.doneToday,
              isRest: cachedToday?.isRest == true,
              isActive: isActive,
            ),
            hasBanner: banner != null,
            hasEventCard: hasEventCard,
          );
        }
        return TodayWorkoutCard(
          todayAsync: todayWorkoutAsync,
          plan: workout,
          isActive: isActive,
        );
      },
      loading: () => hasOfflineHero ? offlineHero() : const HomeSkeleton(),
      error: (error, stackTrace) {
        if (hasOfflineHero) return offlineHero();
        if (!subscriptionAsync.isLoading) {
          _reportView(
            HomeHeroState.error,
            hasBanner: banner != null,
            hasEventCard: false,
          );
        }
        return HomeErrorCard(onRetry: _refresh);
      },
    );
    final hasPlan = workoutAsync.asData?.value != null;
    final tip = ref.watch(todayTipProvider).asData?.value;

    final children = <Widget>[
      AnimatedSize(
        duration: const Duration(milliseconds: 200),
        child: banner != null && subscription != null
            ? Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: AccountBanner(
                  subscription: subscription,
                  banner: banner,
                ),
              )
            : const SizedBox(width: double.infinity),
      ),
      // Com plano salvo e sem acesso: "Assinar" (ou o aviso de compra pendente).
      if (hasPlan && subscription != null && !isActive) ...[
        purchasePending
            ? const PurchasePendingCard(hasPlan: true)
            : const SubscriptionLockedCard(),
        const SizedBox(height: 16),
      ],
      AnimatedSize(
        duration: const Duration(milliseconds: 200),
        child: hasPlan
            ? PlanEventCard(isActive: isActive)
            : const SizedBox(width: double.infinity),
      ),
      hero,
      if (hasPlan) ...[
        const SizedBox(height: 16),
        WeekStripCard(isActive: isActive),
        if (tip?.texto != null && tip!.texto!.isNotEmpty) TipCard(tip: tip),
      ],
    ];

    return BiometricOfferGate(
      child: Scaffold(
        appBar: AppBar(toolbarHeight: 64, title: const _GreetingTitle()),
        body: RefreshIndicator(
          onRefresh: () async => _refresh(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, fabListBottomPadding),
            children: children,
          ),
        ),
      ),
    );
  }
}

/// "Bom dia, Ramon" + data. Só o primeiro nome; o nome é PII e nunca vai para analytics.
class _GreetingTitle extends ConsumerWidget {
  const _GreetingTitle();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final now = DateTime.now();
    final greeting = l.homeGreeting(greetingPeriod(now));
    final name = firstName(
      ref.watch(accountStatusProvider).asData?.value.profile.name,
    );
    final locale = Localizations.localeOf(context).toLanguageTag();
    final date = DateFormat.MMMMEEEEd(locale).format(now);
    final dateLabel = date.isEmpty
        ? date
        : '${date[0].toUpperCase()}${date.substring(1)}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          name == null ? greeting : l.homeGreetingWithName(greeting, name),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          dateLabel,
          style: TextStyle(
            fontSize: 13,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
