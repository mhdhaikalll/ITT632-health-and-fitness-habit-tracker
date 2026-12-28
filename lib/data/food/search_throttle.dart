import 'package:health_fitness_tracker/core/constants.dart';

/// At most one Open Food Facts call per [interval] per device (PRD-02 §2.2,
/// OFF-04). Pure (the clock is injected), so it is unit-tested directly.
class SearchThrottle {
  SearchThrottle({
    this.interval = AppConstants.foodSearchThrottle,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final Duration interval;
  final DateTime Function() _clock;
  DateTime? _last;

  /// Time until the next provider call is allowed (zero when allowed now).
  Duration get remaining {
    final last = _last;
    if (last == null) return Duration.zero;
    final left = interval - _clock().difference(last);
    return left.isNegative ? Duration.zero : left;
  }

  bool get canCall => remaining == Duration.zero;

  /// Record a provider call. Call immediately before the request is sent.
  void markCalled() => _last = _clock();
}
