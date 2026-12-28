import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:health_fitness_tracker/app/session.dart';
import 'package:health_fitness_tracker/core/date_key_service.dart';
import 'package:health_fitness_tracker/core/failures.dart';
import 'package:health_fitness_tracker/data/api/api_client.dart';
import 'package:health_fitness_tracker/data/auth/auth_repository.dart';
import 'package:health_fitness_tracker/data/logs/log_repository.dart';
import 'package:health_fitness_tracker/data/profile/profile_repository.dart';
import 'package:health_fitness_tracker/domain/api_models.dart';

/// `weekly/{weekId}` live from Firestore (written by the API).
final weeklyDocProvider = StreamProvider.family<WeeklyReport?, String>((
  ref,
  week,
) {
  final uid = ref.watch(authUidProvider).value;
  if (uid == null) return Stream.value(null);
  return ref.watch(logRepositoryProvider).watchWeekly(uid, week);
});

class WeeklyState {
  const WeeklyState({
    required this.week,
    this.requested = const {},
    this.suggested = const {},
    this.error,
    this.busy = false,
  });

  final String week;

  /// Weeks for which `GET /api/insights/weekly` was already called.
  final Set<String> requested;

  /// Weeks for which `POST /api/goals/suggest` was already called.
  final Set<String> suggested;
  final String? error;
  final bool busy;

  WeeklyState copyWith({
    String? week,
    Set<String>? requested,
    Set<String>? suggested,
    String? error,
    bool clearError = false,
    bool? busy,
  }) => WeeklyState(
    week: week ?? this.week,
    requested: requested ?? this.requested,
    suggested: suggested ?? this.suggested,
    error: clearError ? null : (error ?? this.error),
    busy: busy ?? this.busy,
  );
}

/// Weekly report (APP-11, PRD-01 §3.10). When `weekly/{week}` is missing the
/// API is called once (it writes the doc, which the stream then shows).
class WeeklyController extends Notifier<WeeklyState> {
  @override
  WeeklyState build() {
    final today = ref.read(todayKeyProvider);
    return WeeklyState(week: DateKeyService.lastCompletedWeek(today));
  }

  String get _currentWeek => DateKeyService.weekId(ref.read(todayKeyProvider));

  bool get canGoNext => state.week.compareTo(_currentWeek) < 0;

  void previous() => _go(-7);

  void next() {
    if (canGoNext) _go(7);
  }

  void _go(int days) {
    final start = DateKeyService.weekStart(state.week);
    state = state.copyWith(
      week: DateKeyService.weekId(DateKeyService.addDays(start, days)),
      clearError: true,
    );
  }

  /// Fetches the report once per week per session (or again on [force]).
  Future<void> ensureReport({bool force = false}) async {
    final week = state.week;
    if (!force && state.requested.contains(week)) return;
    state = state.copyWith(
      requested: {...state.requested, week},
      clearError: true,
    );
    try {
      await ref.read(vitalApiProvider).weeklyInsights(week);
    } on AppFailure catch (f) {
      if (state.week == week) state = state.copyWith(error: f.message);
    }
  }

  /// Asks for next week's suggestion once per week per session.
  Future<void> ensureSuggestion() async {
    final week = state.week;
    if (state.suggested.contains(week)) return;
    state = state.copyWith(suggested: {...state.suggested, week});
    try {
      await ref.read(vitalApiProvider).suggestGoals(week);
    } on AppFailure {
      // The card simply stays hidden; the report itself is unaffected.
    }
  }

  /// Accept (D7): the API re-applies the stored suggestion with the floor.
  Future<String?> accept(GoalSuggestion s) async {
    final profile = ref.read(profileProvider).value;
    if (profile == null || !profile.hasTargetInputs) return null;
    state = state.copyWith(busy: true);
    try {
      await ref.read(targetsActionsProvider).saveAndCompute({
        ...TargetsActions.inputsOf(profile),
        'goal': s.goal,
        'suggestionDecisionWeek': state.week,
      }, applySuggestionWeek: state.week);
      return null;
    } on AppFailure catch (f) {
      return f.message;
    } finally {
      state = state.copyWith(busy: false);
    }
  }

  Future<void> keep() async {
    final uid = ref.read(authUidProvider).value;
    if (uid == null) return;
    await ref.read(profileRepositoryProvider).updateInputs(uid, {
      'suggestionDecisionWeek': state.week,
    });
  }
}

final weeklyControllerProvider =
    NotifierProvider<WeeklyController, WeeklyState>(WeeklyController.new);
