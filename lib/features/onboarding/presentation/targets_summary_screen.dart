import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:health_fitness_tracker/app/router.dart';
import 'package:health_fitness_tracker/app/theme.dart';
import 'package:health_fitness_tracker/core/strings.dart';
import 'package:health_fitness_tracker/data/auth/auth_repository.dart';
import 'package:health_fitness_tracker/data/notifications/notification_service.dart';
import 'package:health_fitness_tracker/data/profile/profile_repository.dart';
import 'package:health_fitness_tracker/domain/api_models.dart';
import 'package:health_fitness_tracker/features/shared/day_line.dart';
import 'package:health_fitness_tracker/features/shared/state_views.dart';

/// Targets summary (PRD-01 §3.3). Shows exactly what the API returned.
class TargetsSummaryScreen extends ConsumerWidget {
  const TargetsSummaryScreen({super.key, this.targets});

  /// From navigation; falls back to the stored profile targets.
  final Targets? targets;

  Future<void> _start(BuildContext context, WidgetRef ref) async {
    final uid = ref.read(authUidProvider).value;
    // Permission is asked after onboarding (PRD-02 §1.5); never blocks.
    if (uid != null) {
      await ref.read(notificationServiceProvider).register(uid);
    }
    if (context.mounted) context.go(Routes.dashboard);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = targets ?? ref.watch(profileProvider).value?.targetsView;
    final theme = Theme.of(context);
    final lines = VitalLines.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text(Strings.targetsTitle),
        automaticallyImplyLeading: false,
      ),
      body: t == null
          ? const LoadingView()
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                if (t.floorNote != null)
                  _Note(text: t.floorNote!, icon: Icons.shield_outlined),
                if (t.lowBmiNote != null)
                  _Note(text: t.lowBmiNote!, icon: Icons.favorite_outline),
                DayLine(
                  stops: [
                    RouteStop(
                      name: Strings.stopFuel,
                      color: lines.food,
                      progress: 0,
                      reached: false,
                      value: Text(
                        Strings.kcal(t.calorieTarget),
                        key: const Key('summary-calories'),
                        style: theme.textTheme.headlineSmall,
                      ),
                      note: Strings.bmrTdee(t.bmr, t.tdee),
                      extra: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final (label, grams) in [
                            (Strings.protein, t.macros.proteinG),
                            (Strings.carbs, t.macros.carbsG),
                            (Strings.fat, t.macros.fatG),
                          ])
                            Chip(label: Text('$label ${Strings.grams(grams)}')),
                        ],
                      ),
                    ),
                    RouteStop(
                      name: Strings.stopHydrate,
                      color: lines.water,
                      progress: 0,
                      reached: false,
                      value: Text(
                        Strings.ml(t.waterTargetMl),
                        style: theme.textTheme.headlineSmall,
                      ),
                      note: Strings.waterTargetLabel,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const DisclaimerText(),
                const SizedBox(height: 24),
                FilledButton(
                  key: const Key('summary-start'),
                  onPressed: () => _start(context, ref),
                  child: const Text(Strings.startTracking),
                ),
              ],
            ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.text, required this.icon});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: scheme.onTertiaryContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: scheme.onTertiaryContainer),
            ),
          ),
        ],
      ),
    );
  }
}
