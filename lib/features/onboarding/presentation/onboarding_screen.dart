import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:health_fitness_tracker/app/router.dart';
import 'package:health_fitness_tracker/core/constants.dart';
import 'package:health_fitness_tracker/core/strings.dart';
import 'package:health_fitness_tracker/features/shared/brand.dart';
import 'package:health_fitness_tracker/core/validators.dart';
import 'package:health_fitness_tracker/data/auth/auth_repository.dart';
import 'package:health_fitness_tracker/data/profile/profile_repository.dart';
import 'package:health_fitness_tracker/features/onboarding/application/onboarding_controller.dart';
import 'package:health_fitness_tracker/features/profile/presentation/profile_form.dart';
import 'package:health_fitness_tracker/features/shared/state_views.dart';

/// Onboarding in three steps (PRD-01 §3.2, APP-03/04).
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _forms = List.generate(3, (_) => GlobalKey<FormState>());
  late final ProfileFormData _data;
  final _city = TextEditingController(text: AppConstants.defaultCity);
  int _step = 0;
  bool _acknowledged = false;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(profileProvider).value;
    _data = profile == null
        ? ProfileFormData()
        : ProfileFormData.fromProfile(profile);
    if (profile != null && profile.cityInput.isNotEmpty) {
      _city.text = profile.cityInput;
    }
  }

  @override
  void dispose() {
    _data.dispose();
    _city.dispose();
    super.dispose();
  }

  void _next() {
    if (!(_forms[_step].currentState?.validate() ?? false)) return;
    setState(() => _step++);
  }

  Future<void> _submit() async {
    if (!(_forms[2].currentState?.validate() ?? false) || !_acknowledged) {
      return;
    }
    final router = ref.read(routerProvider);
    final targets = await ref
        .read(onboardingControllerProvider.notifier)
        .submit(inputs: _data.toInputs(), city: _city.text.trim());
    if (!mounted) return;
    final state = ref.read(onboardingControllerProvider);
    if (state.cityError != null) {
      setState(() => _step = 1);
      return;
    }
    if (targets != null) {
      if (state.locationSkipped) showMessage(context, Strings.locationSkipped);
      // Use the router, not context: the redirect may already be moving on.
      router.go(Routes.targetsSummary, extra: targets);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingControllerProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(Strings.onboardingStepTitle(_step)),
        actions: [
          TextButton(
            onPressed: state.submitting
                ? null
                : () => ref.read(authRepositoryProvider).signOut(),
            child: const Text(Strings.signOutAction),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
              child: StepRoute(step: _step),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                child: Form(
                  key: _forms[_step],
                  child: switch (_step) {
                    0 => BodyFields(data: _data, onChanged: _refresh),
                    1 => _lifestyle(state),
                    _ => _goal(state),
                  },
                ),
              ),
            ),
            if (state.error != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  state.error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  if (_step > 0)
                    OutlinedButton(
                      onPressed: state.submitting
                          ? null
                          : () => setState(() => _step--),
                      child: const Text(Strings.onboardingBack),
                    ),
                  const Spacer(),
                  if (_step < 2)
                    FilledButton(
                      key: const Key('onboarding-next'),
                      onPressed: _next,
                      child: const Text(Strings.onboardingContinue),
                    )
                  else
                    FilledButton(
                      key: const Key('onboarding-submit'),
                      onPressed: state.submitting || !_acknowledged
                          ? null
                          : _submit,
                      child: state.submitting
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text(Strings.onboardingFinish),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _refresh() => setState(() {});

  Widget _lifestyle(OnboardingState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          Strings.activityLevelLabel,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        ActivityField(data: _data, onChanged: _refresh),
        const SizedBox(height: 16),
        TextFormField(
          key: const Key('field-city'),
          controller: _city,
          decoration: InputDecoration(
            labelText: Strings.cityLabel,
            helperText: Strings.cityHelper,
            errorText: state.cityError,
          ),
          textInputAction: TextInputAction.done,
          validator: Validators.city,
        ),
      ],
    );
  }

  Widget _goal(OnboardingState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GoalFields(data: _data, onChanged: _refresh),
        const SizedBox(height: 24),
        const DisclaimerText(),
        CheckboxListTile(
          key: const Key('onboarding-ack'),
          value: _acknowledged,
          onChanged: (v) => setState(() => _acknowledged = v ?? false),
          title: Text(
            Strings.disclaimerAcknowledge,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        ),
      ],
    );
  }
}
