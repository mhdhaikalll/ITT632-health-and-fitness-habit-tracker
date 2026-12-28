import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:health_fitness_tracker/domain/api_models.dart';

part 'profile.freezed.dart';
part 'profile.g.dart';

/// Everything in `users/{uid}` that the app needs (PRD-02 §1.2).
///
/// Server-owned fields (`targets`, `streak`, `location`) are kept as raw maps:
/// the app must not re-implement their formulas (AGENT.md §6.4), it only reads
/// them for display. Only the *presence* of [targets] is used for routing.
@freezed
abstract class Profile with _$Profile {
  const factory Profile({
    required String uid,
    @Default('') String displayName,
    String? sex,
    int? age,
    double? heightCm,
    double? weightKg,
    String? activityLevel,
    String? goal,
    double? weeklyRateKg,
    @Default('Asia/Kuala_Lumpur') String timezone,
    @Default('Kuala Lumpur') String cityInput,
    @Default(true) bool reminderEnabled,
    @Default('21:00') String reminderTime,
    @Default(<String>[]) List<String> fcmTokens,
    Map<String, dynamic>? location,
    Map<String, dynamic>? targets,
    Map<String, dynamic>? streak,
    String? lastReminderDate,

    /// Client-written: the weight the current targets were computed from
    /// (PRD-01 §3.8 "differs from the targets' baseline by more than 5%").
    double? targetsBaselineWeightKg,

    /// Client-written: the week whose goal suggestion was accepted or kept.
    String? suggestionDecisionWeek,
  }) = _Profile;

  const Profile._();

  factory Profile.fromJson(Map<String, dynamic> json) =>
      _$ProfileFromJson(json);

  bool get hasTargets => targets != null;

  /// Onboarded once the API has stored targets (PRD-02 §1.4). A missing
  /// location only hides the weather card (D12), it never blocks the app.
  bool get isOnboarded => hasTargets;

  bool get hasLocation => location != null;

  Targets? get targetsView => targets == null ? null : Targets.fromApi(targets);

  /// Profile inputs complete enough to call `POST /api/targets`.
  bool get hasTargetInputs =>
      sex != null &&
      age != null &&
      heightCm != null &&
      weightKg != null &&
      activityLevel != null &&
      goal != null;

  int get longestStreak {
    final longest = streak?['longest'];
    return longest is num ? longest.toInt() : 0;
  }

  int get streakDays {
    final current = streak?['current'];
    return current is num ? current.toInt() : 0;
  }

  /// The calorie target baseline the weight screen compares against.
  double? get baselineWeightKg => targetsBaselineWeightKg ?? weightKg;
}
