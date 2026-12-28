import 'package:freezed_annotation/freezed_annotation.dart';

part 'food_item.freezed.dart';

/// Normalised food (PRD-02 §2.3). Values are per 100 g.
///
/// A macro is `null` when the source did not provide it: the UI shows it as 0
/// and labels the item "incomplete". Nulls are omitted from the cache so the
/// distinction survives a round trip through `foodCache`.
@freezed
abstract class FoodItem with _$FoodItem {
  const factory FoodItem({
    required String name,
    String? brand,
    required double kcalPer100g,
    double? proteinPer100g,
    double? carbsPer100g,
    double? fatPer100g,
    double? servingG,

    /// Local Malaysian dish (approximate values), not from Open Food Facts.
    @Default(false) bool local,
  }) = _FoodItem;

  const FoodItem._();

  bool get incomplete =>
      proteinPer100g == null || carbsPer100g == null || fatPer100g == null;

  /// Shape stored in `foodCache/{key}.items[]` (matches `validFoodItem`).
  Map<String, Object> toCacheMap() => {
    'name': name,
    if (brand != null && brand!.isNotEmpty) 'brand': brand!,
    'kcalPer100g': kcalPer100g,
    'proteinPer100g': ?proteinPer100g,
    'carbsPer100g': ?carbsPer100g,
    'fatPer100g': ?fatPer100g,
    'servingG': ?servingG,
  };

  static FoodItem? fromCacheMap(Object? raw) {
    if (raw is! Map) return null;
    final name = raw['name'];
    final kcal = raw['kcalPer100g'];
    if (name is! String || kcal is! num) return null;
    double? d(Object? v) => v is num ? v.toDouble() : null;
    return FoodItem(
      name: name,
      brand: raw['brand'] is String ? raw['brand'] as String : null,
      kcalPer100g: kcal.toDouble(),
      proteinPer100g: d(raw['proteinPer100g']),
      carbsPer100g: d(raw['carbsPer100g']),
      fatPer100g: d(raw['fatPer100g']),
      servingG: d(raw['servingG']),
    );
  }
}

/// Nutrition for one serving, as saved on a meal log.
class MealNutrition {
  const MealNutrition({
    required this.kcal,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
  });

  final int kcal;
  final double proteinG;
  final double carbsG;
  final double fatG;
}

double _round1(double v) => (v * 10).roundToDouble() / 10;

/// Scales per-100 g values to [grams] (PRD-01 §3.6 serving editor).
/// Unit conversion only, not a health formula.
MealNutrition scaleFood(FoodItem item, double grams) {
  final factor = grams <= 0 ? 0.0 : grams / 100;
  return MealNutrition(
    kcal: (item.kcalPer100g * factor).round(),
    proteinG: _round1((item.proteinPer100g ?? 0) * factor),
    carbsG: _round1((item.carbsPer100g ?? 0) * factor),
    fatG: _round1((item.fatPer100g ?? 0) * factor),
  );
}
