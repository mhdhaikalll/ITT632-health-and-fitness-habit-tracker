import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:health_fitness_tracker/core/constants.dart';
import 'package:health_fitness_tracker/core/failures.dart';
import 'package:health_fitness_tracker/core/strings.dart';
import 'package:health_fitness_tracker/core/validators.dart';
import 'package:health_fitness_tracker/data/api/api_client.dart';
import 'package:health_fitness_tracker/domain/log_entry.dart';
import 'package:health_fitness_tracker/features/log/presentation/forms/simple_forms.dart';

/// Workout with a burn estimate from `POST /api/workout/burn` (APP-07,
/// PRD-01 §3.7). If the API is unreachable the log is saved with
/// `kcalBurned: 0` and a note; only minutes feed the score.
class WorkoutForm extends ConsumerStatefulWidget {
  const WorkoutForm({super.key, required this.date, this.editing});

  final String date;
  final LogEntry? editing;

  @override
  ConsumerState<WorkoutForm> createState() => _WorkoutFormState();
}

class _WorkoutFormState extends ConsumerState<WorkoutForm> {
  final _form = GlobalKey<FormState>();
  late String _activity = widget.editing?.activity ?? 'walking';
  late final _minutes = TextEditingController(
    text: widget.editing == null ? '30' : '${widget.editing!.durationMin}',
  );
  Timer? _debounce;
  int? _estimate;
  bool _estimating = false;
  bool _unavailable = false;
  bool _saving = false;
  int _requestSeq = 0;

  @override
  void initState() {
    super.initState();
    _minutes.addListener(_scheduleEstimate);
    _scheduleEstimate();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _minutes.dispose();
    super.dispose();
  }

  void _scheduleEstimate() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), _estimateNow);
  }

  Future<int?> _estimateNow() async {
    if (Validators.durationMin(_minutes.text) != null) {
      setState(() => _estimate = null);
      return null;
    }
    final seq = ++_requestSeq;
    setState(() => _estimating = true);
    try {
      final burn = await ref
          .read(vitalApiProvider)
          .burn(
            activity: _activity,
            durationMin: int.parse(_minutes.text.trim()),
          );
      if (!mounted || seq != _requestSeq) return burn.kcalBurned;
      setState(() {
        _estimate = burn.kcalBurned;
        _unavailable = false;
        _estimating = false;
      });
      return burn.kcalBurned;
    } on AppFailure {
      if (mounted && seq == _requestSeq) {
        setState(() {
          _estimate = null;
          _unavailable = true;
          _estimating = false;
        });
      }
      return null;
    }
  }

  Future<void> _save() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    _debounce?.cancel();
    final kcal = _estimate ?? await _estimateNow() ?? 0;
    if (!mounted) return;
    saveLog(
      context,
      ref,
      type: LogType.workout,
      date: widget.date,
      value: {
        'activity': _activity,
        'durationMin': int.parse(_minutes.text.trim()),
        'kcalBurned': kcal,
      },
      editing: widget.editing,
      message: kcal == 0 ? Strings.burnUnavailableSaved : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<String>(
            key: const Key('workout-activity'),
            initialValue: _activity,
            decoration: const InputDecoration(labelText: Strings.activityLabel),
            items: [
              for (final a in AppConstants.activities)
                DropdownMenuItem(value: a, child: Text(Strings.activity(a))),
            ],
            onChanged: (v) {
              if (v == null) return;
              setState(() => _activity = v);
              _scheduleEstimate();
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            key: const Key('workout-minutes'),
            controller: _minutes,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: Strings.durationLabel,
              suffixText: 'min',
            ),
            validator: Validators.durationMin,
          ),
          const SizedBox(height: 16),
          Semantics(
            liveRegion: true,
            child: Text(
              _estimating
                  ? Strings.estimating
                  : _estimate != null
                  ? Strings.burnEstimate(_estimate!)
                  : _unavailable
                  ? Strings.burnUnavailable
                  : '',
              key: const Key('workout-estimate'),
              style: theme.textTheme.titleMedium,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            key: const Key('workout-save'),
            onPressed: _saving ? null : _save,
            child: const Text(Strings.save),
          ),
        ],
      ),
    );
  }
}
