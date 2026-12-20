import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';

/// Um balão do tour: o retângulo do elemento destacado e o texto explicativo.
class TourStepView {
  const TourStepView({
    required this.rect,
    required this.title,
    required this.body,
  });

  final Rect rect;
  final String title;
  final String body;
}

const double tourBubbleMaxWidth = 260;
const double tourBubbleMargin = 16;
const double tourArrowHeight = 10;
const double tourArrowHalfWidth = 10;
const double tourBubbleGap = 6;
const double _bubbleRadius = 24;
const double _holeRadius = 24;
const double _bubblePadding = 14;
const double _holePadding = 6;

/// Posição do balão em relação ao alvo: fica acima ou abaixo dele, centralizado no alvo
/// (dentro da tela), e a seta aponta para o centro do alvo.
class TourBubbleLayout {
  const TourBubbleLayout({
    required this.left,
    required this.width,
    required this.arrowX,
    required this.above,
  });

  final double left;
  final double width;

  /// Posição horizontal da ponta da seta, em relação ao balão.
  final double arrowX;

  /// `true`: balão acima do alvo, com a seta apontando para baixo.
  final bool above;
}

TourBubbleLayout tourBubbleLayout(Rect target, Size screen) {
  final width = math.min(
    tourBubbleMaxWidth,
    screen.width - 2 * tourBubbleMargin,
  );
  final left = _clamp(
    target.center.dx - width / 2,
    tourBubbleMargin,
    screen.width - tourBubbleMargin - width,
  );
  final arrowX = _clamp(
    target.center.dx - left,
    _bubbleRadius + tourArrowHalfWidth,
    width - _bubbleRadius - tourArrowHalfWidth,
  );
  return TourBubbleLayout(
    left: left,
    width: width,
    arrowX: arrowX,
    above: target.center.dy > screen.height / 2,
  );
}

double _clamp(double value, double min, double max) =>
    math.min(math.max(value, min), max);

/// Insere o tour sobre a interface. [onClosed] recebe `completed` (terminou o último passo)
/// e o índice do passo em que a pessoa estava, para o Analytics.
void showFeatureTour({
  required BuildContext context,
  required List<TourStepView> steps,
  required void Function(bool completed, int step) onClosed,
}) {
  OverlayEntry? entry;
  entry = OverlayEntry(
    builder: (_) => FeatureTourOverlay(
      steps: steps,
      onClosed: (completed, step) {
        entry?.remove();
        entry = null;
        onClosed(completed, step);
      },
    ),
  );
  Overlay.of(context, rootOverlay: true).insert(entry!);
}

/// Tour de funcionalidades: deixa a tela cinza e opaca, destaca um elemento por vez e
/// liga um balão a ele com uma seta. Toques no fundo são bloqueados para não disparar
/// ações por trás durante o tour.
class FeatureTourOverlay extends StatefulWidget {
  const FeatureTourOverlay({
    super.key,
    required this.steps,
    required this.onClosed,
  });

  final List<TourStepView> steps;
  final void Function(bool completed, int step) onClosed;

  @override
  State<FeatureTourOverlay> createState() => _FeatureTourOverlayState();
}

class _FeatureTourOverlayState extends State<FeatureTourOverlay> {
  int _index = 0;

  bool get _isLast => _index == widget.steps.length - 1;

  void _next() {
    if (_isLast) {
      widget.onClosed(true, _index);
    } else {
      setState(() => _index++);
    }
  }

  void _skip() => widget.onClosed(false, _index);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final step = widget.steps[_index];
    final size = MediaQuery.sizeOf(context);
    final layout = tourBubbleLayout(step.rect, size);
    final hole = step.rect.inflate(_holePadding);

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {},
              child: CustomPaint(
                painter: _ScrimPainter(
                  hole: hole,
                  color: Colors.grey.shade800.withValues(alpha: 0.97),
                ),
              ),
            ),
          ),
          Positioned(
            left: layout.left,
            width: layout.width,
            top: layout.above ? null : step.rect.bottom + tourBubbleGap,
            bottom: layout.above
                ? size.height - step.rect.top + tourBubbleGap
                : null,
            child: _Bubble(
              layout: layout,
              color: scheme.surface,
              shadowColor: Colors.black,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    step.body,
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l.tourStepCounter(_index + 1, widget.steps.length),
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 8,
                    children: [
                      TextButton(
                        onPressed: _skip,
                        child: Text(l.tourSkipButton),
                      ),
                      FilledButton(
                        onPressed: _next,
                        child: Text(
                          _isLast ? l.tourDoneButton : l.tourNextButton,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Balão com seta: o conteúdo fica dentro do corpo arredondado, e a seta sai da borda que
/// fica voltada para o alvo.
class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.layout,
    required this.color,
    required this.shadowColor,
    required this.child,
  });

  final TourBubbleLayout layout;
  final Color color;
  final Color shadowColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final arrowOnBottom = layout.above;
    return CustomPaint(
      painter: _BubblePainter(
        arrowX: layout.arrowX,
        arrowOnBottom: arrowOnBottom,
        color: color,
        shadowColor: shadowColor,
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          _bubblePadding,
          arrowOnBottom ? _bubblePadding : _bubblePadding + tourArrowHeight,
          _bubblePadding,
          arrowOnBottom ? _bubblePadding + tourArrowHeight : _bubblePadding,
        ),
        child: child,
      ),
    );
  }
}

class _BubblePainter extends CustomPainter {
  _BubblePainter({
    required this.arrowX,
    required this.arrowOnBottom,
    required this.color,
    required this.shadowColor,
  });

  final double arrowX;
  final bool arrowOnBottom;
  final Color color;
  final Color shadowColor;

  @override
  void paint(Canvas canvas, Size size) {
    final bodyTop = arrowOnBottom ? 0.0 : tourArrowHeight;
    final bodyBottom = arrowOnBottom
        ? size.height - tourArrowHeight
        : size.height;
    final path = Path()
      ..addRRect(
        RRect.fromLTRBR(
          0,
          bodyTop,
          size.width,
          bodyBottom,
          const Radius.circular(_bubbleRadius),
        ),
      );
    final base = arrowOnBottom ? bodyBottom : bodyTop;
    final tip = arrowOnBottom ? size.height : 0.0;
    path
      ..moveTo(arrowX - tourArrowHalfWidth, base)
      ..lineTo(arrowX, tip)
      ..lineTo(arrowX + tourArrowHalfWidth, base)
      ..close();
    canvas.drawShadow(path, shadowColor.withValues(alpha: 0.25), 2, false);
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_BubblePainter old) =>
      old.arrowX != arrowX ||
      old.arrowOnBottom != arrowOnBottom ||
      old.color != color ||
      old.shadowColor != shadowColor;
}

/// Véu cinza e opaco com um recorte no elemento destacado, que continua visível.
class _ScrimPainter extends CustomPainter {
  _ScrimPainter({required this.hole, required this.color});

  final Rect hole;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final full = Path()..addRect(Offset.zero & size);
    final cutout = Path()
      ..addRRect(
        RRect.fromRectAndRadius(hole, const Radius.circular(_holeRadius)),
      );
    final scrim = Path.combine(PathOperation.difference, full, cutout);
    canvas.drawPath(scrim, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_ScrimPainter old) =>
      old.hole != hole || old.color != color;
}
