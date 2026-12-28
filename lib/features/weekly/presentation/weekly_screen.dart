import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:health_fitness_tracker/core/date_key_service.dart';
import 'package:health_fitness_tracker/app/theme.dart';
import 'package:health_fitness_tracker/core/strings.dart';
import 'package:health_fitness_tracker/data/profile/profile_repository.dart';
import 'package:health_fitness_tracker/domain/api_models.dart';
import 'package:health_fitness_tracker/features/shared/state_views.dart';
import 'package:health_fitness_tracker/features/weekly/application/weekly_controller.dart';

/// Weekly report (PRD-01 §3.10, APP-11).
class WeeklyScreen extends ConsumerWidget {
  const WeeklyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(weeklyControllerProvider);
    final controller = ref.read(weeklyControllerProvider.notifier);
    final docAsync = ref.watch(weeklyDocProvider(state.week));
    final days = DateKeyService.weekDays(state.week);

    // Missing report → call the API once (it writes weekly/{week}).
    if (docAsync.hasValue && docAsync.value == null) {
      Future.microtask(controller.ensureReport);
    }
    final report = docAsync.value;
    if (report != null && report.suggestion == null && report.daysLogged > 0) {
      Future.microtask(controller.ensureSuggestion);
    }

    return Scaffold(
      appBar: AppBar(title: const Text(Strings.navWeekly)),
      body: Column(
        children: [
          Row(
            children: [
              IconButton(
                key: const Key('week-prev'),
                tooltip: Strings.previousWeek,
                onPressed: controller.previous,
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Text(
                  Strings.weekRange(days.first, days.last),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                key: const Key('week-next'),
                tooltip: Strings.nextWeek,
                onPressed: controller.canGoNext ? controller.next : null,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          Expanded(
            child: Builder(
              builder: (context) {
                if (state.error != null && report == null) {
                  return ErrorView(
                    message: state.error!,
                    onRetry: () => controller.ensureReport(force: true),
                  );
                }
                if (docAsync.hasError && !docAsync.hasValue) {
                  return ErrorView(
                    onRetry: () =>
                        ref.invalidate(weeklyDocProvider(state.week)),
                  );
                }
                if (report == null) {
                  return const LoadingView(label: Strings.buildingReport);
                }
                return RefreshIndicator(
                  onRefresh: () => controller.ensureReport(force: true),
                  child: _ReportView(report: report, week: state.week),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportView extends ConsumerWidget {
  const _ReportView({required this.report, required this.week});

  final WeeklyReport report;
  final String week;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final profile = ref.watch(profileProvider).value;
    final suggestion = report.suggestion;
    final decided = profile?.suggestionDecisionWeek == week;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
      children: [
        Row(
          children: [
            Expanded(
              child: _Stat(
                label: Strings.avgScore,
                value: report.avgScore?.toString() ?? '–',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _Stat(
                label: Strings.daysLogged,
                value: '${report.daysLogged}/7',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 20, 16, 12),
            child: _TrendChart(trend: report.trend),
          ),
        ),
        const SizedBox(height: 8),
        // Text alternative for the chart (accessibility).
        Semantics(
          label: Strings.trendText(report.trend),
          child: const SizedBox(key: Key('trend-text')),
        ),
        const SizedBox(height: 8),
        if (report.bestDay != null)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.emoji_events_outlined),
            title: const Text(Strings.bestDay),
            trailing: Text(Strings.dayScore(report.bestDay!)),
          ),
        if (report.worstDay != null)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.trending_down),
            title: const Text(Strings.worstDay),
            trailing: Text(Strings.dayScore(report.worstDay!)),
          ),
        const SizedBox(height: 16),
        Text(Strings.insightsTitle, style: theme.textTheme.titleLarge),
        const SizedBox(height: 4),
        if (report.insights.isEmpty)
          const ListTile(
            key: Key('insights-empty'),
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.check_circle_outline),
            title: Text(Strings.nothingToFlag),
          )
        else
          for (final i in report.insights)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                i.severity == 'warn'
                    ? Icons.warning_amber_rounded
                    : Icons.info_outline,
              ),
              title: Text(i.message, style: theme.textTheme.bodyLarge),
            ),
        if (suggestion != null && !decided) ...[
          const SizedBox(height: 8),
          _SuggestionCard(suggestion: suggestion),
        ],
        const SizedBox(height: 16),
        const DisclaimerText(),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: theme.textTheme.headlineLarge),
            Text(label, style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

class _TrendChart extends StatelessWidget {
  const _TrendChart({required this.trend});

  final List<DayScore> trend;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final lines = VitalLines.of(context);
    return ExcludeSemantics(
      child: SizedBox(
        height: 180,
        child: BarChart(
          BarChartData(
            maxY: 100,
            minY: 0,
            gridData: const FlGridData(show: false),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(),
              rightTitles: const AxisTitles(),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 40,
                  interval: 50,
                  getTitlesWidget: (v, _) => Text(
                    '${v.toInt()}',
                    style: Theme.of(context).textTheme.bodySmall,
                    softWrap: false,
                  ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (v, _) => Text(
                    Strings.weekdayShort(v.toInt()),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
            ),
            barGroups: [
              for (var i = 0; i < trend.length; i++)
                BarChartGroupData(
                  x: i,
                  barRods: [
                    BarChartRodData(
                      toY: (trend[i].score ?? 0).toDouble(),
                      color: trend[i].score == null
                          ? scheme.outlineVariant
                          : lines.move,
                      width: 20,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(8),
                      ),
                      backDrawRodData: BackgroundBarChartRodData(
                        show: true,
                        toY: 100,
                        color: lines.move.withValues(alpha: 0.12),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SuggestionCard extends ConsumerWidget {
  const _SuggestionCard({required this.suggestion});

  final GoalSuggestion suggestion;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final state = ref.watch(weeklyControllerProvider);
    final controller = ref.read(weeklyControllerProvider.notifier);
    return Card(
      key: const Key('suggestion-card'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(Strings.suggestionTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              Strings.suggestionNumbers(
                suggestion.calorieTarget,
                suggestion.waterTargetMl,
                suggestion.goal,
              ),
            ),
            const SizedBox(height: 8),
            for (final r in suggestion.rationale)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(r),
              ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  key: const Key('suggestion-keep'),
                  onPressed: state.busy ? null : controller.keep,
                  child: const Text(Strings.keepCurrent),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  key: const Key('suggestion-accept'),
                  onPressed: state.busy
                      ? null
                      : () async {
                          final error = await controller.accept(suggestion);
                          if (context.mounted) {
                            showMessage(
                              context,
                              error ?? Strings.targetsUpdated,
                            );
                          }
                        },
                  child: const Text(Strings.accept),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
