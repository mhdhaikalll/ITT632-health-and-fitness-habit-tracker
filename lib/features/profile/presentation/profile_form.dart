import 'package:flutter/material.dart';

import 'package:health_fitness_tracker/core/constants.dart';
import 'package:health_fitness_tracker/core/strings.dart';
import 'package:health_fitness_tracker/core/validators.dart';
import 'package:health_fitness_tracker/domain/profile.dart';

/// Mutable form model for the profile inputs (onboarding and edit profile).
class ProfileFormData {
  ProfileFormData({
    this.sex = 'female',
    String age = '',
    String heightCm = '',
    String weightKg = '',
    this.activityLevel = 'light',
    this.goal = 'maintain',
    this.weeklyRateKg = AppConstants.defaultWeeklyRateKg,
  }) : age = TextEditingController(text: age),
       heightCm = TextEditingController(text: heightCm),
       weightKg = TextEditingController(text: weightKg);

  factory ProfileFormData.fromProfile(Profile p) {
    String fmt(num? v) => v == null
        ? ''
        : (v == v.roundToDouble() ? v.toInt().toString() : v.toString());
    return ProfileFormData(
      sex: p.sex ?? 'female',
      age: fmt(p.age),
      heightCm: fmt(p.heightCm),
      weightKg: fmt(p.weightKg),
      activityLevel: p.activityLevel ?? 'light',
      goal: p.goal ?? 'maintain',
      weeklyRateKg: p.weeklyRateKg ?? AppConstants.defaultWeeklyRateKg,
    );
  }

  String sex;
  final TextEditingController age;
  final TextEditingController heightCm;
  final TextEditingController weightKg;
  String activityLevel;
  String goal;
  double weeklyRateKg;

  /// Client-writable profile fields, typed for Firestore and the API.
  Map<String, Object?> toInputs() => {
    'sex': sex,
    'age': int.parse(age.text.trim()),
    'heightCm': Validators.parseDouble(heightCm.text),
    'weightKg': Validators.parseDouble(weightKg.text),
    'activityLevel': activityLevel,
    'goal': goal,
    'weeklyRateKg': double.parse(weeklyRateKg.toStringAsFixed(1)),
  };

  void dispose() {
    age.dispose();
    heightCm.dispose();
    weightKg.dispose();
  }
}

/// Sex, age, height, weight (onboarding step 1).
class BodyFields extends StatelessWidget {
  const BodyFields({super.key, required this.data, required this.onChanged});

  final ProfileFormData data;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(Strings.sexLabel, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        SegmentedButton<String>(
          segments: [
            for (final s in const ['female', 'male', 'other'])
              ButtonSegment(value: s, label: Text(Strings.sex(s))),
          ],
          selected: {data.sex},
          onSelectionChanged: (v) {
            data.sex = v.first;
            onChanged();
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          key: const Key('field-age'),
          controller: data.age,
          decoration: const InputDecoration(labelText: Strings.ageLabel),
          keyboardType: TextInputType.number,
          validator: Validators.age,
        ),
        const SizedBox(height: 16),
        TextFormField(
          key: const Key('field-height'),
          controller: data.heightCm,
          decoration: const InputDecoration(
            labelText: Strings.heightLabel,
            suffixText: 'cm',
          ),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          validator: Validators.heightCm,
        ),
        const SizedBox(height: 16),
        TextFormField(
          key: const Key('field-weight'),
          controller: data.weightKg,
          decoration: const InputDecoration(
            labelText: Strings.weightLabel,
            suffixText: 'kg',
          ),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          validator: Validators.weightKg,
        ),
      ],
    );
  }
}

/// Activity level with one-line descriptions (onboarding step 2).
class ActivityField extends StatelessWidget {
  const ActivityField({super.key, required this.data, required this.onChanged});

  final ProfileFormData data;
  final VoidCallback onChanged;

  static const levels = [
    'sedentary',
    'light',
    'moderate',
    'active',
    'very_active',
  ];

  @override
  Widget build(BuildContext context) {
    return RadioGroup<String>(
      groupValue: data.activityLevel,
      onChanged: (v) {
        if (v == null) return;
        data.activityLevel = v;
        onChanged();
      },
      child: Column(
        children: [
          for (final level in levels)
            RadioListTile<String>(
              value: level,
              title: Text(Strings.activityLevel(level)),
              subtitle: Text(Strings.activityLevelHint(level)),
            ),
        ],
      ),
    );
  }
}

/// Goal and weekly rate (onboarding step 3).
class GoalFields extends StatelessWidget {
  const GoalFields({super.key, required this.data, required this.onChanged});

  final ProfileFormData data;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<String>(
          segments: [
            for (final g in const ['lose', 'maintain', 'gain'])
              ButtonSegment(value: g, label: Text(Strings.goal(g))),
          ],
          selected: {data.goal},
          onSelectionChanged: (v) {
            data.goal = v.first;
            onChanged();
          },
        ),
        if (data.goal != 'maintain') ...[
          const SizedBox(height: 16),
          Text(
            Strings.weeklyRate(data.weeklyRateKg),
            style: theme.textTheme.titleSmall,
          ),
          Slider(
            key: const Key('field-rate'),
            value: data.weeklyRateKg,
            min: AppConstants.minWeeklyRateKg,
            max: AppConstants.maxWeeklyRateKg,
            divisions: 9,
            label: Strings.weeklyRate(data.weeklyRateKg),
            onChanged: (v) {
              data.weeklyRateKg = double.parse(v.toStringAsFixed(1));
              onChanged();
            },
          ),
          if (data.weeklyRateKg > AppConstants.fastRateNoteKg)
            Text(
              Strings.fastRateNote,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.tertiary,
              ),
            ),
        ],
      ],
    );
  }
}
