import 'package:freezed_annotation/freezed_annotation.dart';

part 'api_models.freezed.dart';

/// Read-only views of what the in-house API computes. The app never derives
/// these numbers itself (AGENT.md §6.4); it only parses and displays them.

int _int(Object? v, [int fallback = 0]) => v is num ? v.round() : fallback;
int? _intOrNull(Object? v) => v is num ? v.round() : null;
double _dbl(Object? v, [double fallback = 0]) =>
    v is num ? v.toDouble() : fallback;
double? _dblOrNull(Object? v) => v is num ? v.toDouble() : null;
String? _str(Object? v) => v is String ? v : null;
Map<String, Object?> _map(Object? v) =>
    v is Map ? v.cast<String, Object?>() : const {};
List<Object?> _list(Object? v) => v is List ? v : const [];

@freezed
abstract class Macros with _$Macros {
  const factory Macros({
    @Default(0) int proteinG,
    @Default(0) int carbsG,
    @Default(0) int fatG,
  }) = _Macros;

  factory Macros.fromApi(Object? raw) {
    final m = _map(raw);
    return Macros(
      proteinG: _int(m['proteinG']),
      carbsG: _int(m['carbsG']),
      fatG: _int(m['fatG']),
    );
  }
}

/// `POST /api/targets` response or `users/{uid}.targets`.
@freezed
abstract class Targets with _$Targets {
  const factory Targets({
    required int bmr,
    required int tdee,
    required int calorieTarget,
    @Default(false) bool floorApplied,
    required Macros macros,
    required int waterTargetMl,
    double? bmi,
    String? goal,
    String? floorNote,
    String? lowBmiNote,
    String? disclaimer,
  }) = _Targets;

  factory Targets.fromApi(Object? raw) {
    final m = _map(raw);
    return Targets(
      bmr: _int(m['bmr']),
      tdee: _int(m['tdee']),
      calorieTarget: _int(m['calorieTarget']),
      floorApplied: m['floorApplied'] == true,
      macros: Macros.fromApi(m['macros']),
      waterTargetMl: _int(m['waterTargetMl']),
      bmi: _dblOrNull(m['bmi']),
      goal: _str(m['goal']),
      floorNote: _str(m['floorNote']),
      lowBmiNote: _str(m['lowBmiNote']),
      disclaimer: _str(m['disclaimer']),
    );
  }
}

@freezed
abstract class ScoreComponents with _$ScoreComponents {
  const factory ScoreComponents({
    @Default(0) double calories,
    @Default(0) double water,
    @Default(0) double exercise,
    @Default(0) double sleep,
    @Default(0) double streak,
  }) = _ScoreComponents;

  factory ScoreComponents.fromApi(Object? raw) {
    final m = _map(raw);
    return ScoreComponents(
      calories: _dbl(m['calories']),
      water: _dbl(m['water']),
      exercise: _dbl(m['exercise']),
      sleep: _dbl(m['sleep']),
      streak: _dbl(m['streak']),
    );
  }
}

/// `users/{uid}/daily/{dateKey}` or the score endpoints' response.
@freezed
abstract class DailyScore with _$DailyScore {
  const factory DailyScore({
    required String date,
    @Default(0) int kcal,
    @Default(0) int waterMl,
    @Default(0) int activeMin,
    @Default(0) double sleepHours,
    required int waterGoalMl,
    required ScoreComponents components,
    required int score,
    required String label,
    @Default(0) int streak,
    DateTime? updatedAt,
    double? weatherTempC,
  }) = _DailyScore;

  /// Returns null when the document holds only a weather snapshot.
  static DailyScore? fromApi(Object? raw) {
    final m = _map(raw);
    if (m['score'] is! num) return null;
    final intake = _map(m['intake']);
    final updated = m['updatedAt'];
    return DailyScore(
      date: _str(m['date']) ?? '',
      kcal: _int(intake['kcal']),
      waterMl: _int(intake['waterMl']),
      activeMin: _int(intake['activeMin']),
      sleepHours: _dbl(intake['sleepHours']),
      waterGoalMl: _int(m['waterGoalMl']),
      components: ScoreComponents.fromApi(m['components']),
      score: _int(m['score']),
      label: _str(m['label']) ?? '',
      streak: _int(m['streak']),
      updatedAt: updated is DateTime ? updated : null,
      weatherTempC: _dblOrNull(_map(m['weather'])['tempC']),
    );
  }
}

/// `GET /api/weather/today`.
@freezed
abstract class WeatherInfo with _$WeatherInfo {
  const factory WeatherInfo({
    required bool available,
    @Default(false) bool stale,
    @Default('') String city,
    double? tempC,
    String? condition,
    String? tip,
    @Default(0) int hydrationBonusMl,
    @Default('') String attribution,
  }) = _WeatherInfo;

  factory WeatherInfo.fromApi(Object? raw) {
    final m = _map(raw);
    return WeatherInfo(
      available: m['available'] == true,
      stale: m['stale'] == true,
      city: _str(m['city']) ?? '',
      tempC: _dblOrNull(m['tempC']),
      condition: _str(m['condition']),
      tip: _str(m['tip']),
      hydrationBonusMl: _int(m['hydrationBonusMl']),
      attribution: _str(m['attribution']) ?? '',
    );
  }
}

@freezed
abstract class DayScore with _$DayScore {
  const factory DayScore({required String date, int? score}) = _DayScore;

  static DayScore? fromApi(Object? raw) {
    final m = _map(raw);
    final date = _str(m['date']);
    if (date == null) return null;
    return DayScore(date: date, score: _intOrNull(m['score']));
  }
}

@freezed
abstract class Insight with _$Insight {
  const factory Insight({
    required String id,
    required String severity,
    required String message,
  }) = _Insight;

  factory Insight.fromApi(Object? raw) {
    final m = _map(raw);
    return Insight(
      id: _str(m['id']) ?? '',
      severity: _str(m['severity']) ?? 'info',
      message: _str(m['message']) ?? '',
    );
  }
}

@freezed
abstract class GoalSuggestion with _$GoalSuggestion {
  const factory GoalSuggestion({
    required String goal,
    required int calorieTarget,
    required int waterTargetMl,
    double? adherence,
    double? weightSlopeKgPerWeek,
    @Default(<String>[]) List<String> flags,
    @Default(<String>[]) List<String> rationale,
  }) = _GoalSuggestion;

  static GoalSuggestion? fromApi(Object? raw) {
    final m = _map(raw);
    if (m['calorieTarget'] is! num) return null;
    return GoalSuggestion(
      goal: _str(m['goal']) ?? 'maintain',
      calorieTarget: _int(m['calorieTarget']),
      waterTargetMl: _int(m['waterTargetMl']),
      adherence: _dblOrNull(m['adherence']),
      weightSlopeKgPerWeek: _dblOrNull(m['weightSlopeKgPerWeek']),
      flags: _list(m['flags']).whereType<String>().toList(),
      rationale: _list(m['rationale']).whereType<String>().toList(),
    );
  }
}

/// `weekly/{weekId}` or `GET /api/insights/weekly`.
@freezed
abstract class WeeklyReport with _$WeeklyReport {
  const factory WeeklyReport({
    required String week,
    int? avgScore,
    @Default(0) int daysLogged,
    DayScore? bestDay,
    DayScore? worstDay,
    @Default(<DayScore>[]) List<DayScore> trend,
    @Default(<Insight>[]) List<Insight> insights,
    GoalSuggestion? suggestion,
  }) = _WeeklyReport;

  /// Null when the document has no report yet (e.g. only a suggestion).
  static WeeklyReport? fromApi(Object? raw, {String? week}) {
    final m = _map(raw);
    if (m['trend'] is! List) return null;
    return WeeklyReport(
      week: _str(m['week']) ?? week ?? '',
      avgScore: _intOrNull(m['avgScore']),
      daysLogged: _int(m['daysLogged']),
      bestDay: DayScore.fromApi(m['bestDay']),
      worstDay: DayScore.fromApi(m['worstDay']),
      trend: _list(m['trend']).map(DayScore.fromApi).nonNulls.toList(),
      insights: _list(m['insights']).map(Insight.fromApi).toList(),
      suggestion: GoalSuggestion.fromApi(m['suggestion']),
    );
  }
}

@freezed
abstract class BurnEstimate with _$BurnEstimate {
  const factory BurnEstimate({
    required String activity,
    required double met,
    required int durationMin,
    required int kcalBurned,
  }) = _BurnEstimate;

  factory BurnEstimate.fromApi(Object? raw) {
    final m = _map(raw);
    return BurnEstimate(
      activity: _str(m['activity']) ?? 'other',
      met: _dbl(m['met']),
      durationMin: _int(m['durationMin']),
      kcalBurned: _int(m['kcalBurned']),
    );
  }
}

@freezed
abstract class GeoLocation with _$GeoLocation {
  const factory GeoLocation({
    required String city,
    @Default('') String country,
    required double lat,
    required double lon,
  }) = _GeoLocation;

  factory GeoLocation.fromApi(Object? raw) {
    final m = _map(raw);
    return GeoLocation(
      city: _str(m['city']) ?? '',
      country: _str(m['country']) ?? '',
      lat: _dbl(m['lat']),
      lon: _dbl(m['lon']),
    );
  }
}
