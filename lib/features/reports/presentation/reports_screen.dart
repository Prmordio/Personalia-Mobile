import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/app_shell.dart';
import '../data/reports_api.dart';
import '../domain/weekly_comparison.dart';
import 'report_format.dart';
import 'widgets/report_charts.dart';
import 'widgets/report_scaffold.dart';

/// Aba "Relatórios": resumo da semana + relatórios em tela (cada um com PDF no topo).
class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(weeklySummaryProvider);
    final l = context.l10n;

    final accent = Theme.of(context).colorScheme.secondary;
    final reports = [
      (
        l.reportLoadEvolution,
        l.reportLoadEvolutionDesc,
        Icons.trending_up,
        '/reports/load-evolution',
      ),
      (l.reportBody, l.reportBodyDesc, Icons.monitor_weight, '/reports/body'),
      (
        l.reportVolume,
        l.reportVolumeDesc,
        Icons.fitness_center,
        '/reports/volume',
      ),
      (
        l.reportFrequency,
        l.reportFrequencyDesc,
        Icons.calendar_month,
        '/reports/frequency',
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l.reportsTitle)),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(weeklySummaryProvider),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, fabListBottomPadding),
          children: [
            summaryAsync.when(
              data: (summary) => _WeeklySummaryCard(summary: summary),
              loading: () => const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, stackTrace) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(l.errLoadWeeklySummary),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              l.reportsYourReports,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            for (final (title, description, icon, route) in reports)
              Card(
                child: ListTile(
                  leading: Icon(icon, color: accent),
                  title: Text(title),
                  subtitle: Text(description),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(route),
                ),
              ),
            Card(
              child: ListTile(
                leading: Icon(Icons.picture_as_pdf, color: accent),
                title: Text(l.reportPlanPdf),
                subtitle: Text(l.reportPlanPdfDesc),
                trailing: const Icon(Icons.download),
                onTap: () => sharePdfReport(context, ref, ReportPdf.plan),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeeklySummaryCard extends StatelessWidget {
  const _WeeklySummaryCard({required this.summary});
  final WeeklySummary summary;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = ReportFormat.of(context);
    return ReportCard(
      title: l.weeklySummaryTitle,
      subtitle: summary.weekPeriod.isEmpty ? null : summary.weekPeriod,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatTile(
                value: l.weeklyWorkoutsValue(
                  summary.workoutsExecuted,
                  summary.workoutsPlanned,
                ),
                label: l.statWorkouts,
              ),
              StatTile(
                value: '${summary.trainingTimeMinutes.round()} min',
                label: l.statTime,
              ),
              StatTile(
                value: fmt.kg(summary.totalTonnageKg.round()),
                label: l.statTonnage,
              ),
            ],
          ),
          _WeeklyComparisonLine(comparison: resolveWeeklyComparison(summary)),
        ],
      ),
    );
  }
}

/// Comparação de tonelagem: ícone + texto em `onSurface` (sem emoji nem vermelho, porque
/// cair a tonelagem numa semana não é necessariamente ruim).
class _WeeklyComparisonLine extends StatelessWidget {
  const _WeeklyComparisonLine({required this.comparison});
  final WeeklyComparison comparison;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final Widget line;
    switch (comparison) {
      case WeeklyComparisonHidden():
        return const SizedBox.shrink();
      case WeeklyComparisonNotYet():
        line = Text(
          l.weeklyCompareNotYet,
          style: TextStyle(color: scheme.onSurfaceVariant),
        );
      case WeeklyComparisonChange(
        :final percentage,
        :final samePeriod,
        :final isUp,
      ):
        final pct = percentage.toStringAsFixed(0);
        final text = switch ((samePeriod, isUp)) {
          (true, true) => l.tonnageEvolutionSamePeriodUp(pct),
          (true, false) => l.tonnageEvolutionSamePeriodDown(pct),
          (false, true) => l.tonnageEvolutionUp(pct),
          (false, false) => l.tonnageEvolutionDown(pct),
        };
        line = Row(
          children: [
            ExcludeSemantics(
              child: Icon(
                isUp ? Icons.trending_up : Icons.trending_down,
                size: 18,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(text, style: TextStyle(color: scheme.onSurface)),
            ),
          ],
        );
    }
    return Padding(padding: const EdgeInsets.only(top: 12), child: line);
  }
}
