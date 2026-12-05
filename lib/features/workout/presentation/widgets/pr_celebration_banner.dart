import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../reports/presentation/report_format.dart';

/// Faixa não-bloqueante de recorde pessoal (ADR 0003, US3), exibida na lista "Treino de
/// hoje" ao voltar do exercício — nunca um modal, nunca trava o toque nos cards abaixo.
/// Some sozinha após ~4s ou com um toque/arraste pra cima; chama [onDismissed] uma única vez.
class PrCelebrationBanner extends StatefulWidget {
  const PrCelebrationBanner({
    super.key,
    required this.exerciseName,
    required this.weightKg,
    required this.previousMaxKg,
    required this.onDismissed,
  });

  final String exerciseName;
  final double weightKg;
  final double previousMaxKg;
  final VoidCallback onDismissed;

  @override
  State<PrCelebrationBanner> createState() => _PrCelebrationBannerState();
}

class _PrCelebrationBannerState extends State<PrCelebrationBanner> {
  Timer? _timer;
  bool _dismissed = false;

  @override
  void initState() {
    super.initState();
    HapticFeedback.mediumImpact();
    _timer = Timer(const Duration(seconds: 4), _dismiss);
  }

  void _dismiss() {
    if (_dismissed) return;
    _dismissed = true;
    _timer?.cancel();
    widget.onDismissed();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final fmt = ReportFormat.of(context);
    final weight = fmt.number(widget.weightKg);
    final delta = fmt.number(widget.weightKg - widget.previousMaxKg);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    final content = Dismissible(
      key: ValueKey('pr-celebration-${widget.exerciseName}'),
      direction: DismissDirection.up,
      onDismissed: (_) => _dismiss(),
      child: Semantics(
        liveRegion: true,
        label: l.prCelebrationSemantics(widget.exerciseName, weight, delta),
        child: GestureDetector(
          onTap: _dismiss,
          child: Container(
            key: const Key('pr-celebration-banner'),
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: scheme.celebration.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: scheme.celebration),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Text('🏆', style: TextStyle(fontSize: 20)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.prCelebrationTitle,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: scheme.celebration,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(l.prCelebrationBody(widget.exerciseName, weight, delta)),
                    ],
                  ),
                ),
                Semantics(
                  button: true,
                  label: l.prCelebrationDismiss,
                  child: IconButton(
                    key: const Key('pr-celebration-dismiss'),
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: _dismiss,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (reduceMotion) return content;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      builder: (context, t, child) =>
          Align(alignment: Alignment.topCenter, heightFactor: t, child: child),
      child: content,
    );
  }
}
