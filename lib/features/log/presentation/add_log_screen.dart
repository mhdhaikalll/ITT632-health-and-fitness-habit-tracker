import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:health_fitness_tracker/app/session.dart';
import 'package:health_fitness_tracker/core/strings.dart';
import 'package:health_fitness_tracker/domain/log_entry.dart';
import 'package:health_fitness_tracker/features/log/presentation/forms/meal_form.dart';
import 'package:health_fitness_tracker/features/shared/day_line.dart';
import 'package:health_fitness_tracker/features/log/presentation/forms/simple_forms.dart';
import 'package:health_fitness_tracker/features/log/presentation/forms/workout_form.dart';

/// Add or edit one log (PRD-01 §3.5–3.8). [editing] switches to edit mode.
class AddLogScreen extends ConsumerWidget {
  const AddLogScreen({
    super.key,
    required this.type,
    this.dateKey,
    this.editing,
  });

  final LogType type;
  final String? dateKey;
  final LogEntry? editing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayKeyProvider);
    final date = editing?.dateKey ?? dateKey ?? today;
    final title = editing == null
        ? Strings.addLogTitle(type.name)
        : Strings.editLogTitle(type.name);
    final form = switch (type) {
      LogType.water => WaterForm(date: date, editing: editing),
      LogType.meal => MealForm(date: date, editing: editing),
      LogType.workout => WorkoutForm(date: date, editing: editing),
      LogType.sleep => SleepForm(date: date, editing: editing),
      LogType.weight => WeightForm(date: date, editing: editing),
    };
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            LogTypeBadge(type: type, size: 36),
            const SizedBox(width: 12),
            Flexible(child: Text(title)),
          ],
        ),
        bottom: date == today
            ? null
            : PreferredSize(
                preferredSize: const Size.fromHeight(24),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(Strings.forDate(date)),
                ),
              ),
      ),
      body: SafeArea(child: form),
    );
  }
}
