import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../data/reports_api.dart';
import 'report_format.dart';
import 'widgets/report_charts.dart';
import 'widgets/report_scaffold.dart';
import 'widgets/update_measures_dialog.dart';

/// Data da última pesagem: o último item do histórico com peso (salvar só a altura não cria
/// entrada nova), já no fuso local.
DateTime? lastWeighIn(BodyReport report) {
  for (final entry in report.history.reversed) {
    if (entry.weight != null) return entry.date;
  }
  return null;
}

class BodyReportScreen extends StatelessWidget {
  const BodyReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ReportScaffold<BodyReport>(
      title: l.reportBody,
      provider: bodyReportProvider,
      pdf: ReportPdf.biometrics,
      builder: (context, report) {
        final fmt = ReportFormat.of(context);
        final weighIns = report.history.where((h) => h.weight != null).toList();
        final change = report.weightChange;
        return [
          ReportCard(
            title: l.reportBodyToday,
            subtitle: switch (lastWeighIn(report)) {
              null => null,
              final date => l.reportBodyUpdatedAt(fmt.shortDate(date)),
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (report.weight == null && report.height == null) ...[
                  Text(
                    l.reportBodyEmptyHint,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ] else
                  Row(
                    children: [
                      StatTile(
                        value: fmt.kg(report.weight),
                        label: l.reportBodyWeight,
                      ),
                      StatTile(
                        value: '${fmt.number(report.height, decimals: 0)} cm',
                        label: l.reportBodyHeight,
                      ),
                      StatTile(
                        value: fmt.number(report.bmi),
                        label: l.reportBodyBmi,
                      ),
                    ],
                  ),
                if (report.bmiCategory != null) ...[
                  const SizedBox(height: 12),
                  Center(
                    child: Chip(
                      label: Text(l.reportBodyBmiCategory(report.bmiCategory!)),
                      backgroundColor: Theme.of(context).colorScheme.secondary
                          .withValues(alpha: 0.12),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                _UpdateMeasuresButton(report: report),
              ],
            ),
          ),
          ReportCard(
            title: l.reportBodyWeightEvolution,
            subtitle: switch (change) {
              null => null,
              < 0 => l.reportBodyWeightLost(fmt.number(-change)),
              > 0 => l.reportBodyWeightGained(fmt.number(change)),
              _ => l.reportBodyWeightStable,
            },
            child: weighIns.length < 2
                ? Text(
                    l.reportBodyChartHint,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  )
                : SimpleLineChart(
                    values: weighIns.map((h) => h.weight!).toList(),
                    semanticLabel:
                        '${l.reportBodyWeightEvolution}: '
                        '${weighIns.map((h) => '${fmt.shortDate(h.date)} ${fmt.kg(h.weight)}').join(', ')}',
                  ),
          ),
          if (weighIns.isNotEmpty)
            ReportCard(
              title: l.reportBodyHistory,
              child: Column(
                children: [
                  for (var i = weighIns.length - 1; i >= 0; i--)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(fmt.kg(weighIns[i].weight)),
                      subtitle: Text(fmt.fullDate(weighIns[i].date)),
                      trailing: i == 0
                          ? null
                          : _Delta(
                              weighIns[i].weight! - weighIns[i - 1].weight!,
                            ),
                    ),
                ],
              ),
            ),
        ];
      },
    );
  }
}

class _UpdateMeasuresButton extends ConsumerWidget {
  const _UpdateMeasuresButton({required this.report});
  final BodyReport report;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FilledButton.tonalIcon(
      onPressed: () => showUpdateMeasuresDialog(
        context,
        ref,
        weight: report.weight,
        height: report.height,
      ),
      icon: const Icon(Icons.edit_outlined),
      label: Text(context.l10n.measuresUpdateButton),
    );
  }
}

/// Variação entre pesagens com sinal ±, sem verde/vermelho: ganhar peso pode ser o objetivo.
class _Delta extends StatelessWidget {
  const _Delta(this.value);
  final num value;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    if (value == 0) return Text('=', style: TextStyle(color: color));
    return Text(
      ReportFormat.of(context).signedKg(value),
      style: TextStyle(color: color, fontWeight: FontWeight.w600),
    );
  }
}
