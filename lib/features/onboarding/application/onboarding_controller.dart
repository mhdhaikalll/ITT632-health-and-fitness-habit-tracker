import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:health_fitness_tracker/app/session.dart';
import 'package:health_fitness_tracker/core/failures.dart';
import 'package:health_fitness_tracker/core/strings.dart';
import 'package:health_fitness_tracker/data/api/api_client.dart';
import 'package:health_fitness_tracker/data/auth/auth_repository.dart';
import 'package:health_fitness_tracker/data/profile/profile_repository.dart';
import 'package:health_fitness_tracker/domain/api_models.dart';

class OnboardingState {
  const OnboardingState({
    this.submitting = false,
    this.error,
    this.cityError,
    this.locationSkipped = false,
  });

  final bool submitting;
  final String? error;

  /// Set when the API could not find the city: the UI returns to step 2.
  final String? cityError;

  /// Geocoding was unavailable; onboarding finished without a location (D12).
  final bool locationSkipped;
}

/// Onboarding submit (PRD-01 §3.2, APP-03/04): save the profile, geocode the
/// city (P3 via the API), compute targets.
class OnboardingController extends Notifier<OnboardingState> {
  @override
  OnboardingState build() => const OnboardingState();

  /// Returns the targets on success, or null (state carries the reason).
  Future<Targets?> submit({
    required Map<String, Object?> inputs,
    required String city,
  }) async {
    if (state.submitting) return null;
    state = const OnboardingState(submitting: true);
    final uid = ref.read(authUidProvider).value;
    if (uid == null) {
      state = const OnboardingState(error: Strings.errUnknown);
      return null;
    }
    try {
      await ref.read(profileRepositoryProvider).updateInputs(uid, {
        'cityInput': city,
      });
      var skipped = false;
      try {
        await ref.read(vitalApiProvider).setLocation(city);
      } on ApiFailure catch (f) {
        if (f.isCityNotFound) {
          state = const OnboardingState(cityError: Strings.errCityNotFound);
          return null;
        }
        if (!f.isProviderUnavailable) rethrow;
        skipped = true; // finish now; the city can be set later (D12)
      }
      final targets = await ref
          .read(targetsActionsProvider)
          .saveAndCompute(inputs);
      state = OnboardingState(locationSkipped: skipped);
      return targets;
    } on AppFailure catch (f) {
      state = OnboardingState(error: f.message);
      return null;
    } on Exception {
      state = const OnboardingState(error: Strings.errUnknown);
      return null;
    }
  }
}

final onboardingControllerProvider =
    NotifierProvider<OnboardingController, OnboardingState>(
      OnboardingController.new,
    );
