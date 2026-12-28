import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:health_fitness_tracker/core/constants.dart';
import 'package:health_fitness_tracker/core/failures.dart';
import 'package:health_fitness_tracker/data/api/api_client.dart';

/// Calls `POST /api/daily/recompute` after log writes (plan D5, PRD-01 §3.4).
///
/// - debounced per date, so a burst of writes costs one call
/// - a failed call is retried with back-off (15 s → 30 s → … → 5 min); the
///   log repository also re-schedules when an offline write finally syncs,
///   which is the "retried on reconnect" path
class RecomputeScheduler {
  RecomputeScheduler(
    this._recompute, {
    Duration debounce = AppConstants.recomputeDebounce,
  }) : _debounce = debounce;

  final Future<void> Function(String date) _recompute;
  final Duration _debounce;
  final _timers = <String, Timer>{};
  final _attempts = <String, int>{};
  bool _disposed = false;

  static const _maxBackoff = Duration(minutes: 5);

  /// Dates with a pending or retrying recompute.
  Set<String> get pending => _timers.keys.toSet();

  void schedule(String date) => _arm(date, _debounce);

  void _arm(String date, Duration delay) {
    if (_disposed) return;
    _timers.remove(date)?.cancel();
    _timers[date] = Timer(delay, () => _run(date));
  }

  Future<void> _run(String date) async {
    _timers.remove(date);
    try {
      await _recompute(date);
      _attempts.remove(date);
    } on ApiFailure catch (f) {
      if (!f.isTransient) {
        _attempts.remove(date); // e.g. 409 before onboarding: do not loop
        return;
      }
      final n = (_attempts[date] ?? 0) + 1;
      _attempts[date] = n;
      final backoff = Duration(seconds: 15 * (1 << (n - 1).clamp(0, 5)));
      _arm(date, backoff > _maxBackoff ? _maxBackoff : backoff);
    }
  }

  /// Retries everything waiting on back-off now (app resumed).
  void retryNow() {
    for (final date in _attempts.keys.toList()) {
      _arm(date, Duration.zero);
    }
  }

  void dispose() {
    _disposed = true;
    for (final t in _timers.values) {
      t.cancel();
    }
    _timers.clear();
  }
}

final recomputeSchedulerProvider = Provider<RecomputeScheduler>((ref) {
  final api = ref.watch(vitalApiProvider);
  final scheduler = RecomputeScheduler((date) async {
    if (!api.isConfigured) return;
    await api.recompute(date);
  });
  ref.onDispose(scheduler.dispose);
  return scheduler;
});
