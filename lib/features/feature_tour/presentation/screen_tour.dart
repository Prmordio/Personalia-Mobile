import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../../../core/telemetry/app_telemetry.dart';
import '../state/feature_tour_store.dart';
import 'feature_tour_overlay.dart';

/// Um balão de um tour de tela: o widget destacado (pela [target]) e o texto.
class ScreenTourStep {
  const ScreenTourStep({
    required this.target,
    required this.name,
    required this.title,
    required this.body,
  });

  final GlobalKey target;

  /// Nome de Analytics do passo (baixa cardinalidade, sem texto do usuário).
  final String name;
  final String title;
  final String body;
}

/// Retângulo na tela do widget com [key], ou null se ele não está desenhado agora.
Rect? rectOfKey(GlobalKey key) {
  final box = key.currentContext?.findRenderObject();
  if (box is! RenderBox || !box.hasSize || !box.attached) return null;
  return box.localToGlobal(Offset.zero) & box.size;
}

/// Tour de uma tela. Rola até cada alvo que está montado, mede e abre o balão. Alvos que
/// não estão montados (fora da lista preguiçosa) são pulados.
class ScreenTour {
  ScreenTour(this.tourId);

  final String tourId;
  bool _open = false;
  bool _autoStarted = false;

  bool get isOpen => _open;

  /// Abre o tour. Retorna `false` se já há um aberto ou se nenhum alvo está visível.
  Future<bool> start(
    BuildContext context, {
    required List<ScreenTourStep> steps,
    required String source,
    FeatureTourStore? store,
    VoidCallback? onClosed,
  }) async {
    if (_open) return false;
    _open = true;
    for (final step in steps) {
      final target = step.target.currentContext;
      if (target != null) {
        await Scrollable.ensureVisible(
          target,
          alignment: 0.3,
          duration: const Duration(milliseconds: 250),
        );
      }
    }
    if (!context.mounted) {
      _open = false;
      return false;
    }

    final resolved = <(ScreenTourStep, TourStepView)>[];
    for (final step in steps) {
      final rect = rectOfKey(step.target);
      if (rect != null) {
        resolved.add((
          step,
          TourStepView(rect: rect, title: step.title, body: step.body),
        ));
      }
    }
    if (resolved.isEmpty) {
      _open = false;
      return false;
    }

    AppTelemetry.instance.event('feature_tour_started', {
      'tour': tourId,
      'source': source,
      'steps': resolved.length,
    });
    showFeatureTour(
      context: context,
      steps: [for (final (_, view) in resolved) view],
      onClosed: (completed, step) {
        _open = false;
        AppTelemetry.instance.event(
          completed ? 'feature_tour_completed' : 'feature_tour_skipped',
          {
            'tour': tourId,
            'source': source,
            'last_step': resolved[step].$1.name,
            'steps': resolved.length,
          },
        );
        store?.markSeen(tourId);
        onClosed?.call();
      },
    );
    return true;
  }

  /// Tour automático: uma única vez por aparelho. Tenta depois de cada frame até que os
  /// alvos existam (a lista pode ainda estar carregando).
  void maybeAuto(
    BuildContext context, {
    required List<ScreenTourStep> Function() steps,
    required FeatureTourStore? store,
  }) {
    if (_autoStarted || _open || store == null || store.seen(tourId)) return;
    // Garante um frame: sem ele o callback pode nunca rodar fora de um build.
    SchedulerBinding.instance.scheduleFrame();
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      if (!context.mounted || _autoStarted || _open) return;
      final started = await start(
        context,
        steps: steps(),
        source: 'auto',
        store: store,
      );
      if (started) _autoStarted = true;
    });
  }
}
