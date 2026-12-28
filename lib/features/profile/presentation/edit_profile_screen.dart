import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:health_fitness_tracker/app/session.dart';
import 'package:health_fitness_tracker/core/failures.dart';
import 'package:health_fitness_tracker/core/strings.dart';
import 'package:health_fitness_tracker/data/profile/profile_repository.dart';
import 'package:health_fitness_tracker/features/profile/presentation/profile_form.dart';
import 'package:health_fitness_tracker/features/shared/state_views.dart';

/// Edit profile; saving recalculates targets through the API (PRD-01 §3.11).
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _form = GlobalKey<FormState>();
  ProfileFormData? _data;
  bool _busy = false;

  @override
  void dispose() {
    _data?.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final data = _data;
    if (data == null || !(_form.currentState?.validate() ?? false)) return;
    setState(() => _busy = true);
    try {
      final t = await ref
          .read(targetsActionsProvider)
          .saveAndCompute(data.toInputs());
      if (!mounted) return;
      showMessage(
        context,
        t.floorNote ?? t.lowBmiNote ?? Strings.targetsUpdated,
      );
      await Navigator.of(context).maybePop();
    } on AppFailure catch (f) {
      if (mounted) showMessage(context, f.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider).value;
    if (profile != null) _data ??= ProfileFormData.fromProfile(profile);
    final data = _data;
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.editProfile)),
      body: data == null
          ? const LoadingView()
          : Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  BodyFields(data: data, onChanged: () => setState(() {})),
                  const SizedBox(height: 16),
                  Text(
                    Strings.activityLevelLabel,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  ActivityField(data: data, onChanged: () => setState(() {})),
                  const SizedBox(height: 16),
                  GoalFields(data: data, onChanged: () => setState(() {})),
                  const SizedBox(height: 16),
                  const DisclaimerText(),
                  const SizedBox(height: 16),
                  FilledButton(
                    key: const Key('edit-profile-save'),
                    onPressed: _busy ? null : _save,
                    child: const Text(Strings.saveAndRecalculate),
                  ),
                ],
              ),
            ),
    );
  }
}
