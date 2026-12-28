import 'package:freezed_annotation/freezed_annotation.dart';

part 'log_entry.freezed.dart';

/// `users/{uid}/logs/{logId}.type` (PRD-02 §1.2).
enum LogType {
  water,
  meal,
  workout,
  sleep,
  weight;

  static LogType? tryParse(Object? raw) {
    for (final t in values) {
      if (t.name == raw) return t;
    }
    return null;
  }
}

/// Meal types offered by the meal form.
enum MealType {
  breakfast,
  lunch,
  dinner,
  snack;

  /// Default by local time of day (PRD-01 §3.6).
  static MealType forHour(int hour) {
    if (hour >= 5 && hour < 11) return breakfast;
    if (hour >= 11 && hour < 16) return lunch;
    if (hour >= 17 && hour < 22) return dinner;
    return snack;
  }
}

/// One log document. [value] holds the per-type shape from PRD-02 §1.2.
@freezed
abstract class LogEntry with _$LogEntry {
  const factory LogEntry({
    required String id,
    required LogType type,
    required String dateKey,
    required DateTime loggedAt,

    /// Server time of creation; null while the write is still pending.
    DateTime? createdAt,
    required Map<String, Object?> value,

    /// True while the write has not reached the server (offline).
    @Default(false) bool pending,
  }) = _LogEntry;

  const LogEntry._();

  num _n(String key) {
    final v = value[key];
    return v is num ? v : 0;
  }

  int get waterMl => _n('ml').toInt();
  double get kcal => _n('kcal').toDouble();
  double get proteinG => _n('proteinG').toDouble();
  double get carbsG => _n('carbsG').toDouble();
  double get fatG => _n('fatG').toDouble();
  int get durationMin => _n('durationMin').toInt();
  int get kcalBurned => _n('kcalBurned').toInt();
  double get sleepHours => _n('hours').toDouble();
  double get weightKg => _n('kg').toDouble();
  String get mealName => (value['name'] as String?) ?? '';
  String get activity => (value['activity'] as String?) ?? 'other';
  MealType get mealType => MealType.values.firstWhere(
    (m) => m.name == value['mealType'],
    orElse: () => MealType.snack,
  );
}

/// Sums shown on the dashboard. Plain addition only: the score, goals and
/// targets formulas stay in the API (AGENT.md §6.4).
class DayTotals {
  const DayTotals({
    this.kcal = 0,
    this.proteinG = 0,
    this.carbsG = 0,
    this.fatG = 0,
    this.waterMl = 0,
    this.mealCount = 0,
    this.workoutMin = 0,
    this.kcalBurned = 0,
    this.sleepHours = 0,
  });

  factory DayTotals.of(Iterable<LogEntry> logs) {
    var kcal = 0.0, p = 0.0, c = 0.0, f = 0.0;
    var water = 0, meals = 0, workoutMin = 0, burned = 0;
    var sleep = 0.0;
    for (final log in logs) {
      switch (log.type) {
        case LogType.meal:
          meals++;
          kcal += log.kcal;
          p += log.proteinG;
          c += log.carbsG;
          f += log.fatG;
        case LogType.water:
          water += log.waterMl;
        case LogType.workout:
          workoutMin += log.durationMin;
          burned += log.kcalBurned;
        case LogType.sleep:
          sleep += log.sleepHours;
        case LogType.weight:
          break;
      }
    }
    return DayTotals(
      kcal: kcal,
      proteinG: p,
      carbsG: c,
      fatG: f,
      waterMl: water,
      mealCount: meals,
      workoutMin: workoutMin,
      kcalBurned: burned,
      sleepHours: sleep,
    );
  }

  final double kcal;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final int waterMl;
  final int mealCount;
  final int workoutMin;
  final int kcalBurned;
  final double sleepHours;
}
