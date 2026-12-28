import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:health_fitness_tracker/app/router.dart';
import 'package:health_fitness_tracker/app/session.dart';
import 'package:health_fitness_tracker/app/theme.dart';
import 'package:health_fitness_tracker/core/constants.dart';
import 'package:health_fitness_tracker/core/failures.dart';
import 'package:health_fitness_tracker/core/strings.dart';
import 'package:health_fitness_tracker/data/api/api_client.dart';
import 'package:health_fitness_tracker/data/profile/profile_repository.dart';
import 'package:health_fitness_tracker/domain/api_models.dart';
import 'package:health_fitness_tracker/domain/log_entry.dart';
import 'package:health_fitness_tracker/domain/profile.dart';
import 'package:health_fitness_tracker/features/dashboard/presentation/weather_card.dart';
import 'package:health_fitness_tracker/features/shared/day_line.dart';
import 'package:health_fitness_tracker/features/shared/state_views.dart';

/// Dashboard (PRD-01 §3.4, APP-10).
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  Future<void> _refresh(BuildContext context, WidgetRef ref) async {
    ref.invalidate(weatherProvider);
    try {
      await ref.read(vitalApiProvider).dailyScore();
    } on AppFailure catch (f) {
      if (context.mounted) showMessage(context, f.message);
    }
  }

  void _quickWater(BuildContext context, WidgetRef ref) {
    final actions = ref.read(logActionsProvider);
    final id = actions.add(LogType.water, {'ml': AppConstants.quickWaterMl});
    final today = ref.read(todayKeyProvider);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          persist: false,
          content: Text(Strings.waterAdded(AppConstants.quickWaterMl)),
          action: SnackBarAction(
            label: Strings.undo,
            onPressed: () => actions.delete(
              LogEntry(
                id: id,
                type: LogType.water,
                dateKey: today,
                loggedAt: DateTime.now(),
                value: const {},
              ),
            ),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileProvider);
    final today = ref.watch(todayKeyProvider);
    final logsAsync = ref.watch(dayLogsProvider(today));
    final dailyAsync = ref.watch(dailyScoreProvider(today));

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('dashboard-add'),
        onPressed: () => _showAddSheet(context),
        icon: const Icon(Icons.add),
        label: const Text(Strings.addLog),
      ),
      body: SafeArea(
        bottom: false,
        child: profileAsync.when(
          loading: () => const LoadingView(),
          error: (_, _) => ErrorView(
            message: Strings.errorGeneric,
            onRetry: () => ref.invalidate(profileProvider),
          ),
          data: (profile) {
            if (profile == null) return const LoadingView();
            final logs = logsAsync.value ?? const <LogEntry>[];
            if (logsAsync.isLoading && !logsAsync.hasValue) {
              return const LoadingView();
            }
            if (logsAsync.hasError && !logsAsync.hasValue) {
              return ErrorView(
                onRetry: () => ref.invalidate(dayLogsProvider(today)),
              );
            }
            final daily = dailyAsync.value;
            final offline = logs.any((l) => l.pending);
            final updating =
                !offline &&
                logs.any(
                  (l) =>
                      l.createdAt == null ||
                      daily?.updatedAt == null ||
                      l.createdAt!.isAfter(daily!.updatedAt!),
                );
            final totals = DayTotals.of(logs);
            return RefreshIndicator(
              onRefresh: () => _refresh(context, ref),
              child: ListView(
                padding: const EdgeInsets.only(bottom: 120),
                children: [
                  if (offline) const OfflineBanner(),
                  if (!context.hasApiBaseUrl)
                    const OfflineBanner(message: Strings.errApiNotConfigured),
                  _Header(streakDays: profile.streakDays),
                  _StatusPanel(daily: daily, updating: updating),
                  const SizedBox(height: 22),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _TodayRoute(
                      profile: profile,
                      daily: daily,
                      totals: totals,
                      onQuickWater: () => _quickWater(context, ref),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const WeatherCard(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  static void _showAddSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final type in LogType.values)
                ListTile(
                  key: Key('add-${type.name}'),
                  minTileHeight: 64,
                  leading: LogTypeBadge(type: type),
                  title: Text(Strings.logType(type.name)),
                  onTap: () {
                    Navigator.of(sheet).pop();
                    context.push(Routes.add(type));
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.streakDays});

  final int streakDays;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  Strings.navDashboard,
                  style: theme.textTheme.headlineLarge,
                ),
                Text(
                  Strings.dateLine(DateTime.now()),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: scheme.onSurface,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.local_fire_department,
                  size: 20,
                  color: scheme.surface,
                ),
                const SizedBox(width: 6),
                Text(
                  Strings.streakDays(streakDays),
                  key: const Key('streak-days'),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.surface,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The day's one-line status from the API score; tap for the breakdown.
class _StatusPanel extends StatelessWidget {
  const _StatusPanel({required this.daily, required this.updating});

  final DailyScore? daily;
  final bool updating;

  void _breakdown(BuildContext context, DailyScore d) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                Strings.scoreBreakdown,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              for (final (name, value, weight) in [
                (Strings.componentCalories, d.components.calories, 30),
                (Strings.componentWater, d.components.water, 20),
                (Strings.componentExercise, d.components.exercise, 25),
                (Strings.componentSleep, d.components.sleep, 15),
                (Strings.componentStreak, d.components.streak, 10),
              ])
                _ComponentRow(name: name, value: value, weight: weight),
              const SizedBox(height: 12),
              const DisclaimerText(),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final d = daily;
    final empty = d == null || d.score == 0;
    final text = empty
        ? Strings.statusReady
        : Strings.statusLine(d.label, d.score);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Semantics(
        label: d == null
            ? Strings.scoreNotYet
            : Strings.scoreSemantics(d.score, d.label),
        excludeSemantics: true,
        button: d != null,
        child: InkWell(
          key: const Key('score-card'),
          borderRadius: BorderRadius.circular(16),
          onTap: d == null ? null : () => _breakdown(context, d),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(
              children: [
                Icon(Icons.route, size: 20, color: scheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    updating ? Strings.updating : text,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                if (d != null)
                  Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ComponentRow extends StatelessWidget {
  const _ComponentRow({
    required this.name,
    required this.value,
    required this.weight,
  });

  final String name;
  final double value;
  final int weight;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(Strings.componentWeight(name, weight))),
              Text(value.round().toString()),
            ],
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(value: (value / 100).clamp(0, 1)),
        ],
      ),
    );
  }
}

/// Today's four stops. Fill comes from the API's score components so the app
/// never re-implements the score (AGENT.md §6.4); only plain sums are shown.
class _TodayRoute extends StatelessWidget {
  const _TodayRoute({
    required this.profile,
    required this.daily,
    required this.totals,
    required this.onQuickWater,
  });

  final Profile profile;
  final DailyScore? daily;
  final DayTotals totals;
  final VoidCallback onQuickWater;

  @override
  Widget build(BuildContext context) {
    final lines = VitalLines.of(context);
    final theme = Theme.of(context);
    final targets = profile.targetsView;
    final goal = daily?.waterGoalMl ?? targets?.waterTargetMl ?? 0;
    final base = targets?.waterTargetMl ?? goal;
    final waterProgress = goal == 0 ? 0.0 : totals.waterMl / goal;
    final target = targets?.calorieTarget ?? 0;
    final consumed = totals.kcal.round();
    final left = target - consumed;
    final fuelProgress = target == 0 ? 0.0 : consumed / target;
    final c = daily?.components;
    final moveProgress = c == null ? 0.0 : c.exercise / 100;
    final restProgress = c == null ? 0.0 : c.sleep / 100;
    // The calories component is how close the day is to target (API-owned).
    final fuelReached = c != null
        ? totals.mealCount > 0 && c.calories >= 80
        : fuelProgress >= 1;

    return DayLine(
      stops: [
        RouteStop(
          stopKey: const Key('stop-water'),
          name: Strings.stopHydrate,
          color: lines.water,
          progress: waterProgress,
          reached: waterProgress >= 1,
          value: Text(
            Strings.mlOf(totals.waterMl, goal),
            key: const Key('water-progress'),
          ),
          note: waterProgress >= 1
              ? Strings.waterDone
              : Strings.waterToGo(goal - totals.waterMl),
          extra: goal > base
              ? Text(
                  Strings.waterGoalRaised(goal - base),
                  key: const Key('water-bonus-note'),
                  style: theme.textTheme.bodySmall,
                )
              : null,
          actions: [
            FilledButton.tonalIcon(
              key: const Key('water-quick-add'),
              onPressed: onQuickWater,
              icon: const Icon(Icons.add),
              label: Text(Strings.ml(AppConstants.quickWaterMl)),
            ),
          ],
        ),
        RouteStop(
          stopKey: const Key('stop-fuel'),
          name: Strings.stopFuel,
          color: lines.food,
          progress: fuelProgress,
          reached: fuelReached,
          value: Wrap(
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              Text('$consumed', key: const Key('calories-consumed')),
              Text(' ${Strings.ofTarget(target)} kcal'),
            ],
          ),
          note: totals.mealCount == 0
              ? Strings.fuelNone
              : left >= 0
              ? Strings.kcalLeft(left)
              : Strings.kcalOver(-left),
          extra: Row(
            children: [
              for (final (label, value, tgt) in [
                (
                  Strings.protein,
                  totals.proteinG,
                  targets?.macros.proteinG ?? 0,
                ),
                (Strings.carbs, totals.carbsG, targets?.macros.carbsG ?? 0),
                (Strings.fat, totals.fatG, targets?.macros.fatG ?? 0),
              ])
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: _MacroBar(
                      label: label,
                      value: value,
                      target: tgt,
                      color: lines.food,
                    ),
                  ),
                ),
            ],
          ),
          actions: [
            OutlinedButton.icon(
              key: const Key('stop-fuel-add'),
              onPressed: () => context.push(Routes.add(LogType.meal)),
              icon: const Icon(Icons.add),
              label: Text(Strings.logType('meal')),
            ),
          ],
        ),
        RouteStop(
          stopKey: const Key('stop-move'),
          name: Strings.stopMove,
          color: lines.move,
          progress: moveProgress,
          reached: moveProgress >= 1,
          value: Text(Strings.moveValue(totals.workoutMin, totals.kcalBurned)),
          note: moveProgress >= 1
              ? (totals.kcalBurned > 0
                    ? Strings.moveBurned(totals.kcalBurned)
                    : Strings.moveDone)
              : totals.workoutMin == 0
              ? Strings.moveHint
              : null,
          actions: [
            OutlinedButton.icon(
              key: const Key('stop-move-add'),
              onPressed: () => context.push(Routes.add(LogType.workout)),
              icon: const Icon(Icons.add),
              label: Text(Strings.logType('workout')),
            ),
          ],
        ),
        RouteStop(
          stopKey: const Key('stop-rest'),
          name: Strings.stopRest,
          color: lines.rest,
          progress: restProgress,
          reached: restProgress >= 1,
          value: Text(Strings.hours(totals.sleepHours)),
          note: totals.sleepHours > 0 ? Strings.restDone : Strings.restHint,
          actions: [
            OutlinedButton.icon(
              key: const Key('stop-rest-add'),
              onPressed: () => context.push(Routes.add(LogType.sleep)),
              icon: const Icon(Icons.add),
              label: Text(Strings.logType('sleep')),
            ),
          ],
        ),
      ],
    );
  }
}

/// One macro: name, thin bar, grams. Three sit side by side under Fuel.
class _MacroBar extends StatelessWidget {
  const _MacroBar({
    required this.label,
    required this.value,
    required this.target,
    required this.color,
  });

  final String label;
  final double value;
  final int target;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.labelMedium),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          minHeight: 8,
          color: color,
          backgroundColor: color.withValues(alpha: 0.22),
          value: target == 0 ? 0 : (value / target).clamp(0, 1).toDouble(),
        ),
        const SizedBox(height: 4),
        Text(
          Strings.gramsOf(value.round(), target),
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}
