import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:health_fitness_tracker/core/constants.dart';
import 'package:health_fitness_tracker/core/date_key_service.dart';
import 'package:health_fitness_tracker/core/failures.dart';
import 'package:health_fitness_tracker/data/api/api_client.dart';
import 'package:health_fitness_tracker/data/api/recompute_scheduler.dart';
import 'package:health_fitness_tracker/data/auth/auth_repository.dart';
import 'package:health_fitness_tracker/data/logs/log_repository.dart';
import 'package:health_fitness_tracker/data/profile/profile_repository.dart';
import 'package:health_fitness_tracker/domain/api_models.dart';
import 'package:health_fitness_tracker/domain/log_entry.dart';
import 'package:health_fitness_tracker/domain/profile.dart';

/// Session-wide providers shared by several features (PRD-01 §4).

/// Ticks every minute so "today" rolls over at local midnight.
final clockProvider = StreamProvider<DateTime>((ref) async* {
  yield DateTime.now();
  yield* Stream.periodic(const Duration(minutes: 1), (_) => DateTime.now());
});

/// The user's IANA zone (D6), default Kuala Lumpur.
final timezoneProvider = Provider<String>((ref) {
  final tz = ref.watch(profileProvider).value?.timezone;
  return (tz == null || tz.isEmpty) ? AppConstants.defaultTimezone : tz;
});

final todayKeyProvider = Provider<String>((ref) {
  final now = ref.watch(clockProvider).value ?? DateTime.now();
  return DateKeyService.today(ref.watch(timezoneProvider), now: now);
});

final dayLogsProvider = StreamProvider.family<List<LogEntry>, String>((
  ref,
  dateKey,
) {
  final uid = ref.watch(authUidProvider).value;
  if (uid == null) return Stream.value(const []);
  return ref.watch(logRepositoryProvider).watchDay(uid, dateKey);
});

final dailyScoreProvider = StreamProvider.family<DailyScore?, String>((
  ref,
  dateKey,
) {
  final uid = ref.watch(authUidProvider).value;
  if (uid == null) return Stream.value(null);
  return ref.watch(logRepositoryProvider).watchDaily(uid, dateKey);
});

/// `GET /api/weather/today`; null when the user has no location or the API
/// is not configured. Never throws to the UI: the card hides quietly.
final weatherProvider = FutureProvider<WeatherInfo?>((ref) async {
  final profile = ref.watch(profileProvider).value;
  final api = ref.watch(vitalApiProvider);
  if (profile == null || !profile.hasLocation || !api.isConfigured) {
    return null;
  }
  // Re-fetch when the location changes.
  ref.watch(profileProvider.select((p) => p.value?.location));
  try {
    return await api.weatherToday();
  } on AppFailure {
    return null;
  }
});

/// Writes logs and schedules the server recompute (plan D5).
class LogActions {
  LogActions(this._ref);

  final Ref _ref;

  String get _uid {
    final uid = _ref.read(authUidProvider).value;
    if (uid == null) throw const AuthFailure('');
    return uid;
  }

  LogRepository get _repo => _ref.read(logRepositoryProvider);
  RecomputeScheduler get _scheduler => _ref.read(recomputeSchedulerProvider);

  void _recompute(String date) => _scheduler.schedule(date);

  /// Adds a log for [dateKey] (default today) and schedules a recompute now
  /// and again once the write reaches the server (offline case).
  String add(LogType type, Map<String, Object?> value, {String? dateKey}) {
    final tz = _ref.read(timezoneProvider);
    final today = _ref.read(todayKeyProvider);
    final date = dateKey ?? today;
    final loggedAt = date == today
        ? DateTime.now()
        : DateKeyService.instantOn(date, tz);
    final id = _repo.add(
      _uid,
      type: type,
      dateKey: date,
      loggedAt: loggedAt,
      value: value,
      onSynced: () => _recompute(date),
    );
    _recompute(date);
    return id;
  }

  void update(LogEntry entry, Map<String, Object?> value) {
    _repo.update(
      _uid,
      entry,
      value: value,
      onSynced: () => _recompute(entry.dateKey),
    );
    _recompute(entry.dateKey);
  }

  void delete(LogEntry entry) {
    _repo.delete(_uid, entry.id, onSynced: () => _recompute(entry.dateKey));
    _recompute(entry.dateKey);
  }

  void restore(LogEntry entry) {
    _repo.restore(_uid, entry, onSynced: () => _recompute(entry.dateKey));
    _recompute(entry.dateKey);
  }
}

final logActionsProvider = Provider<LogActions>(LogActions.new);

/// Profile inputs → `POST /api/targets` (APP-04). Shared by onboarding,
/// profile edit, weight recalculation and suggestion Accept (D7).
class TargetsActions {
  TargetsActions(this._ref);

  final Ref _ref;

  static Map<String, Object?> inputsOf(Profile p) => {
    'sex': p.sex,
    'age': p.age,
    'heightCm': p.heightCm,
    'weightKg': p.weightKg,
    'activityLevel': p.activityLevel,
    'goal': p.goal,
    if (p.goal != 'maintain') 'weeklyRateKg': p.weeklyRateKg,
  };

  /// Saves [inputs] to the profile, then asks the API for targets.
  Future<Targets> saveAndCompute(
    Map<String, Object?> inputs, {
    String? applySuggestionWeek,
  }) async {
    final uid = _ref.read(authUidProvider).value;
    if (uid == null) throw const AuthFailure('');
    final profiles = _ref.read(profileRepositoryProvider);
    await profiles.updateInputs(uid, inputs);
    final body = <String, Object?>{
      for (final e in inputs.entries)
        if (_apiKeys.contains(e.key) && e.value != null) e.key: e.value,
      'applySuggestionWeek': ?applySuggestionWeek,
    };
    // The rate is ignored for maintain (PRD-03 §3); do not send it.
    if (body['goal'] == 'maintain') body.remove('weeklyRateKg');
    final targets = await _ref.read(vitalApiProvider).computeTargets(body);
    unawaited(
      profiles
          .updateInputs(uid, {'targetsBaselineWeightKg': inputs['weightKg']})
          .catchError((Object _) {}),
    );
    // Today's score depends on the targets.
    _ref.read(recomputeSchedulerProvider).schedule(_ref.read(todayKeyProvider));
    return targets;
  }

  static const _apiKeys = {
    'sex',
    'age',
    'heightCm',
    'weightKg',
    'activityLevel',
    'goal',
    'weeklyRateKg',
  };
}

final targetsActionsProvider = Provider<TargetsActions>(TargetsActions.new);
