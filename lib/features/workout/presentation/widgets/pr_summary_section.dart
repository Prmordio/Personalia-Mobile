import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../home/data/app_api.dart';
import '../../../reports/presentation/report_format.dart';

/// Seção de PRs no resumo pós-treino (ADR 0003, US4). O chamador só a renderiza quando
/// [records] não está vazio — sem PR na sessão, a tela fica idêntica à de hoje.
class PrSummarySection extends StatelessWidget {
  const PrSummarySection({super.key, required this.records});

  final List<SessionPersonalRecord> records;

  @override
  Widget build(BuildContext context) {
    if (records.isEmpty) return const SizedBox.shrink();
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final fmt = ReportFormat.of(context);
    return Container(
      key: const Key('pr-summary-section'),
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.celebration.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.celebration.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.prSummaryTitle(records.length),
            style: TextStyle(fontWeight: FontWeight.bold, color: scheme.celebration),
          ),
          const SizedBox(height: 8),
          for (final r in records)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text(
                l.prSummaryItem(
                  r.exerciseName,
                  fmt.number(r.currentKg),
                  fmt.number(r.currentKg - r.previousMaxKg),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
