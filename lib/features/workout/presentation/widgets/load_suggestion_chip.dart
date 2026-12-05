import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../reports/presentation/report_format.dart';

/// Sugestão de carga do exercício (ADR 0003, US1/US2). Só renderiza quando há um número —
/// o chamador decide não mostrar nada para `{kind: 'no-history'}`/ausente/suprimido.
class LoadSuggestionChip extends StatelessWidget {
  const LoadSuggestionChip({
    super.key,
    required this.suggestedWeightKg,
    required this.onUse,
  });

  final double suggestedWeightKg;
  final VoidCallback onUse;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final weight = ReportFormat.of(context).number(suggestedWeightKg);
    return Semantics(
      button: true,
      label: l.restLoadSuggestionSemantics(weight),
      child: Material(
        key: const Key('load-suggestion-chip'),
        color: scheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onUse,
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: scheme.primary.withValues(alpha: 0.25)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l.restLoadSuggestion(weight),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  l.restLoadSuggestionUse,
                  style: TextStyle(
                    color: scheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
