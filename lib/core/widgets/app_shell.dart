import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/feature_tour/domain/tour_steps.dart';
import '../../features/feature_tour/presentation/feature_tour_overlay.dart';
import '../../features/feature_tour/presentation/tour_copy.dart';
import '../../features/feature_tour/state/feature_tour_store.dart';
import '../../features/home/state/feature_access.dart';
import '../l10n/l10n.dart';
import '../remote_config/feature_flags.dart';
import '../telemetry/app_telemetry.dart';

/// Espaço no fim das listas das abas para o FAB não cobrir o último item (além do inset).
const fabListBottomPadding = 88.0;

class AppShell extends ConsumerStatefulWidget {
  const AppShell({
    super.key,
    required this.child,
    required this.currentLocation,
  });

  final Widget child;
  final String currentLocation;

  /// Rota, ícone e nome de Analytics de cada aba (mesma ordem da barra inferior).
  static const _tabRoutes = [
    ('/home', Icons.home, 'home'),
    ('/reports', Icons.bar_chart, 'reports'),
    ('/menu', Icons.menu, 'menu'),
  ];

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  final _navKey = GlobalKey();
  final _fabKey = GlobalKey();
  bool _tourOpen = false;
  bool _autoTourHandled = false;

  int get _currentIndex {
    final index = AppShell._tabRoutes.indexWhere(
      (t) => widget.currentLocation.startsWith(t.$1),
    );
    return index == -1 ? 0 : index;
  }

  /// Retângulo na tela de um alvo do tour, ou null se ele ainda não foi desenhado.
  Rect? _rectFor(TourTarget target) {
    if (target == TourTarget.assistant) {
      return _boxRect(_fabKey);
    }
    final bar = _boxRect(_navKey);
    if (bar == null) return null;
    return tabSegmentRect(bar, target.tabIndex, AppShell._tabRoutes.length);
  }

  Rect? _boxRect(GlobalKey key) {
    final box = key.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  /// Monta e exibe o tour com os alvos visíveis agora. Quem não assina vê só a Início.
  void _startTour({required String source}) {
    if (_tourOpen || !mounted) return;
    final l = context.l10n;
    final targets = tourTargetsFor(
      subscribed: ref.read(featureAccessProvider),
      assistantEnabled: ref.read(featureFlagsProvider).assistantEnabled,
    );
    final resolved = <(TourTarget, TourStepView)>[
      for (final target in targets)
        if (_rectFor(target) case final rect?)
          (
            target,
            TourStepView(
              rect: rect,
              title: tourTitle(l, target),
              body: tourBody(l, target),
            ),
          ),
    ];
    if (resolved.isEmpty) return;

    final store = ref.read(featureTourStoreProvider).asData?.value;
    _tourOpen = true;
    if (source == 'auto') _autoTourHandled = true;
    AppTelemetry.instance.event('feature_tour_started', {
      'source': source,
      'steps': resolved.length,
    });
    showFeatureTour(
      context: context,
      steps: [for (final (_, view) in resolved) view],
      onClosed: (completed, step) {
        _tourOpen = false;
        AppTelemetry.instance.event(
          completed ? 'feature_tour_completed' : 'feature_tour_skipped',
          {
            'source': source,
            'last_step': resolved[step].$1.analyticsName,
            'steps': resolved.length,
          },
        );
        store?.markSeen();
      },
    );
  }

  /// Espera o frame em que os alvos aparecem antes de medi-los.
  void _scheduleTour({required String source}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _startTour(source: source);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    // Mesma ordem de _tabRoutes.
    final tabLabels = [l.navHome, l.navReports, l.navMenu];
    assert(tabLabels.length == AppShell._tabRoutes.length);

    final isActive = ref.watch(featureAccessProvider);

    // Tour automático: uma única vez por aparelho, quando ainda não foi visto.
    final tourStore = ref.watch(featureTourStoreProvider).asData?.value;
    if (tourStore != null && !tourStore.seen() && !_autoTourHandled) {
      _scheduleTour(source: 'auto');
    }
    // "Ver tutorial de novo" no Menu.
    ref.listen(featureTourReplayProvider, (previous, next) {
      if (previous != next) _scheduleTour(source: 'menu');
    });

    return Scaffold(
      body: widget.child,
      // Chat de dúvidas disponível somente para assinantes.
      // Também some quando o kill switch remoto `assistant_enabled` está desligado.
      floatingActionButton:
          isActive && ref.watch(featureFlagsProvider).assistantEnabled
          ? FloatingActionButton(
              key: _fabKey,
              tooltip: l.navAssistantTooltip,
              onPressed: () {
                AppTelemetry.instance.event('assistant_opened', {
                  'source': 'fab',
                });
                context.push('/assistant');
              },
              child: const Icon(Icons.chat_bubble_outline),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        key: _navKey,
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        onTap: (index) {
          // Sem assinatura, só a aba Início (índice 0) é permitida.
          final blocked = !isActive && index != 0;
          AppTelemetry.instance.event('nav_tab_tapped', {
            'tab': AppShell._tabRoutes[index].$3,
            'blocked': blocked,
          });
          if (blocked) return;
          context.go(AppShell._tabRoutes[index].$1);
        },
        items: [
          for (final (i, tab) in AppShell._tabRoutes.indexed)
            BottomNavigationBarItem(
              icon: Icon(
                tab.$2,
                color: !isActive && i != 0
                    ? Theme.of(context).colorScheme.outlineVariant
                    : null,
              ),
              label: tabLabels[i],
            ),
        ],
      ),
    );
  }
}
