import 'package:health_fitness_tracker/core/constants.dart';
import 'package:health_fitness_tracker/core/strings.dart';

/// Form validators. Ranges mirror PRD-03 §3 and the Firestore rules so bad
/// input is rejected before a round trip. Each returns `null` when valid.
abstract final class Validators {
  static num? _num(String? v) =>
      v == null ? null : num.tryParse(v.trim().replaceAll(',', '.'));

  static String? _range(String? v, num min, num max, {bool integer = false}) {
    final n = _num(v);
    if (n == null) return Strings.valEnterNumber;
    if (integer && n != n.roundToDouble()) return Strings.valWholeNumber;
    if (n < min || n > max) return Strings.valRange(min, max);
    return null;
  }

  static String? age(String? v) =>
      _range(v, AppConstants.minAge, AppConstants.maxAge, integer: true);

  static String? heightCm(String? v) =>
      _range(v, AppConstants.minHeightCm, AppConstants.maxHeightCm);

  static String? weightKg(String? v) =>
      _range(v, AppConstants.minWeightKg, AppConstants.maxWeightKg);

  static String? city(String? v) {
    final t = v?.trim() ?? '';
    if (t.length < 2 || t.length > 80) return Strings.valCity;
    return null;
  }

  static String? waterMl(String? v) => _range(
    v,
    AppConstants.minWaterMl,
    AppConstants.maxWaterMl,
    integer: true,
  );

  static String? kcal(String? v) => _range(v, 0, AppConstants.maxMealKcal);

  /// Optional macro grams: blank is fine, otherwise 0–1000.
  static String? optionalGrams(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    return _range(v, 0, 1000);
  }

  static String? servingG(String? v) => _range(v, 1, 5000);

  static String? mealName(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty || t.length > 120) return Strings.valMealName;
    return null;
  }

  static String? durationMin(String? v) => _range(v, 1, 600, integer: true);

  static String? foodQuery(String? v) {
    if ((v?.trim().length ?? 0) < AppConstants.minFoodQueryLength) {
      return Strings.valFoodQuery;
    }
    return null;
  }

  static double? parseDouble(String? v) => _num(v)?.toDouble();
}
