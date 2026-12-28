import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:health_fitness_tracker/app/session.dart';
import 'package:health_fitness_tracker/core/constants.dart';
import 'package:health_fitness_tracker/core/failures.dart';
import 'package:health_fitness_tracker/core/strings.dart';
import 'package:health_fitness_tracker/core/validators.dart';
import 'package:health_fitness_tracker/data/auth/auth_repository.dart';
import 'package:health_fitness_tracker/data/profile/profile_repository.dart';
import 'package:health_fitness_tracker/domain/log_entry.dart';
import 'package:health_fitness_tracker/features/shared/state_views.dart';

/// Saves (add or update) and closes the form, with Undo for new entries.
void saveLog(
  BuildContext context,
  WidgetRef ref, {
  required LogType type,
  required String date,
  required Map<String, Object?> value,
  LogEntry? editing,
  String? message,
}) {
  final actions = ref.read(logActionsProvider);
  final messenger = ScaffoldMessenger.of(context);
  if (editing != null) {
    actions.update(editing, value);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text(Strings.logUpdated)));
  } else {
    final id = actions.add(type, value, dateKey: date);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          persist: false,
          content: Text(message ?? Strings.logSaved),
          action: SnackBarAction(
            label: Strings.undo,
            onPressed: () => actions.delete(
              LogEntry(
                id: id,
                type: type,
                dateKey: date,
                loggedAt: DateTime.now(),
                value: value,
              ),
            ),
          ),
        ),
      );
  }
  unawaited(Navigator.of(context).maybePop());
}

/// Water: chips save immediately with Undo; custom 1–5000 ml (PRD-01 §3.5).
class WaterForm extends ConsumerStatefulWidget {
  const WaterForm({super.key, required this.date, this.editing});

  final String date;
  final LogEntry? editing;

  @override
  ConsumerState<WaterForm> createState() => _WaterFormState();
}

class _WaterFormState extends ConsumerState<WaterForm> {
  final _form = GlobalKey<FormState>();
  late final _ml = TextEditingController(
    text: widget.editing == null ? '' : '${widget.editing!.waterMl}',
  );

  @override
  void dispose() {
    _ml.dispose();
    super.dispose();
  }

  void _save(int ml) => saveLog(
    context,
    ref,
    type: LogType.water,
    date: widget.date,
    value: {'ml': ml},
    editing: widget.editing,
    message: Strings.waterAdded(ml),
  );

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (widget.editing == null) ...[
            Text(
              Strings.quickAdd,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final ml in AppConstants.waterChipsMl)
                  ActionChip(
                    key: Key('water-chip-$ml'),
                    label: Text(Strings.ml(ml)),
                    avatar: const Icon(Icons.water_drop_outlined, size: 18),
                    onPressed: () => _save(ml),
                  ),
              ],
            ),
            const SizedBox(height: 24),
          ],
          TextFormField(
            key: const Key('water-custom'),
            controller: _ml,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: Strings.customAmount,
              suffixText: 'ml',
            ),
            validator: Validators.waterMl,
          ),
          const SizedBox(height: 16),
          FilledButton(
            key: const Key('water-save'),
            onPressed: () {
              if (_form.currentState?.validate() ?? false) {
                _save(int.parse(_ml.text.trim()));
              }
            },
            child: const Text(Strings.save),
          ),
        ],
      ),
    );
  }
}

/// Sleep in 0.5 h steps, on the wake-up date (PRD-01 §3.8).
class SleepForm extends ConsumerStatefulWidget {
  const SleepForm({super.key, required this.date, this.editing});

  final String date;
  final LogEntry? editing;

  @override
  ConsumerState<SleepForm> createState() => _SleepFormState();
}

class _SleepFormState extends ConsumerState<SleepForm> {
  late double _hours = widget.editing?.sleepHours ?? 8;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          Strings.hours(_hours),
          style: Theme.of(context).textTheme.headlineMedium,
          textAlign: TextAlign.center,
        ),
        Slider(
          key: const Key('sleep-slider'),
          value: _hours,
          min: 0,
          max: AppConstants.maxSleepHours,
          divisions: (AppConstants.maxSleepHours / AppConstants.sleepStepHours)
              .round(),
          label: Strings.hours(_hours),
          onChanged: (v) => setState(() => _hours = v),
        ),
        Text(
          Strings.sleepWakeNote,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 16),
        FilledButton(
          key: const Key('sleep-save'),
          onPressed: () => saveLog(
            context,
            ref,
            type: LogType.sleep,
            date: widget.date,
            value: {'hours': _hours},
            editing: widget.editing,
          ),
          child: const Text(Strings.save),
        ),
      ],
    );
  }
}

/// Weight in 0.1 kg; also updates the profile; offers a targets recalc when
/// it moved more than 5% from the targets' baseline (PRD-01 §3.8).
class WeightForm extends ConsumerStatefulWidget {
  const WeightForm({super.key, required this.date, this.editing});

  final String date;
  final LogEntry? editing;

  @override
  ConsumerState<WeightForm> createState() => _WeightFormState();
}

class _WeightFormState extends ConsumerState<WeightForm> {
  final _form = GlobalKey<FormState>();
  late final _kg = TextEditingController(
    text: widget.editing != null
        ? widget.editing!.weightKg.toStringAsFixed(1)
        : (ref.read(profileProvider).value?.weightKg?.toStringAsFixed(1) ?? ''),
  );
  bool _busy = false;

  @override
  void dispose() {
    _kg.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    final kg = (Validators.parseDouble(_kg.text)! * 10).roundToDouble() / 10;
    final uid = ref.read(authUidProvider).value;
    final profile = ref.read(profileProvider).value;
    final baseline = profile?.baselineWeightKg;
    final isToday = widget.date == ref.read(todayKeyProvider);

    final actions = ref.read(logActionsProvider);
    if (widget.editing != null) {
      actions.update(widget.editing!, {'kg': kg});
    } else {
      actions.add(LogType.weight, {'kg': kg}, dateKey: widget.date);
    }
    // Only today's weight is the "current" weight on the profile.
    if (uid != null && isToday) {
      await ref
          .read(profileRepositoryProvider)
          .updateInputs(uid, {'weightKg': kg})
          .catchError((Object _) {});
    }
    if (!mounted) return;

    final moved =
        baseline != null &&
        baseline > 0 &&
        (kg - baseline).abs() / baseline > AppConstants.weightRecalcThreshold;
    if (isToday && moved && profile != null && profile.hasTargetInputs) {
      final recalc = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: const Text(Strings.recalcTitle),
          content: const Text(Strings.recalcBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text(Strings.notNow),
            ),
            FilledButton(
              key: const Key('weight-recalc'),
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text(Strings.recalculate),
            ),
          ],
        ),
      );
      if (recalc == true && mounted) {
        setState(() => _busy = true);
        try {
          final inputs = {...TargetsActions.inputsOf(profile), 'weightKg': kg};
          await ref.read(targetsActionsProvider).saveAndCompute(inputs);
          if (mounted) showMessage(context, Strings.targetsUpdated);
        } on AppFailure catch (f) {
          if (mounted) showMessage(context, f.message);
        }
      }
    } else {
      showMessage(context, Strings.logSaved);
    }
    if (mounted) await Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            key: const Key('weight-field'),
            controller: _kg,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: Strings.weightLabel,
              suffixText: 'kg',
            ),
            validator: Validators.weightKg,
          ),
          const SizedBox(height: 16),
          FilledButton(
            key: const Key('weight-save'),
            onPressed: _busy ? null : _save,
            child: const Text(Strings.save),
          ),
        ],
      ),
    );
  }
}
