import 'package:health_fitness_tracker/core/constants.dart';
import 'package:health_fitness_tracker/domain/food_item.dart';

/// Cleans raw Open Food Facts products into [FoodItem]s (PRD-02 §2.3).
///
/// Tolerant of both Search-a-licious hits and legacy `/cgi/search.pl`
/// products (D9): numbers may arrive as strings, `brands` as a list or a
/// comma-separated string.
abstract final class OffNormaliser {
  static const kjPerKcal = 4.184;
  static const maxKcalPer100g = 900.0;

  static double? _num(Object? v) {
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v.trim().replaceAll(',', '.'));
    return null;
  }

  static String? _brand(Object? raw) {
    String? first;
    if (raw is List && raw.isNotEmpty) first = '${raw.first}';
    if (raw is String) first = raw.split(',').first;
    // Open Food Facts tags may carry a language prefix: `xx:brand`, `en:brand`.
    final t = first?.trim().replaceFirst(RegExp(r'^[a-z]{2,3}:'), '').trim();
    return (t == null || t.isEmpty) ? null : t;
  }

  static double _round1(double v) => (v * 10).roundToDouble() / 10;

  /// One product → item, or null when it must be dropped.
  static FoodItem? normaliseProduct(Map<String, Object?> p) {
    final name = '${p['product_name'] ?? p['product_name_en'] ?? ''}'.trim();
    if (name.isEmpty) return null;
    final n = p['nutriments'] is Map
        ? (p['nutriments'] as Map).cast<String, Object?>()
        : const <String, Object?>{};

    var kcal = _num(n['energy-kcal_100g']);
    if (kcal == null) {
      final kj = _num(n['energy-kj_100g']) ?? _num(n['energy_100g']);
      if (kj != null) kcal = kj / kjPerKcal;
    }
    if (kcal == null) return null; // no energy → drop
    if (kcal < 0 || kcal > maxKcalPer100g) return null;

    double? macro(String key) {
      final v = _num(n[key]);
      return (v == null || v < 0) ? null : _round1(v);
    }

    final serving = _num(p['serving_quantity']);
    return FoodItem(
      name: name.length > 200 ? name.substring(0, 200) : name,
      brand: _brand(p['brands']),
      kcalPer100g: _round1(kcal),
      proteinPer100g: macro('proteins_100g'),
      carbsPer100g: macro('carbohydrates_100g'),
      fatPer100g: macro('fat_100g'),
      servingG: (serving != null && serving >= 1 && serving <= 5000)
          ? serving
          : null,
    );
  }

  /// Normalise, dedupe (name + brand + kcal, case-insensitive), cap at 25.
  static List<FoodItem> normalise(Iterable<Object?> products) {
    final seen = <String>{};
    final out = <FoodItem>[];
    for (final raw in products) {
      if (raw is! Map) continue;
      final item = normaliseProduct(raw.cast<String, Object?>());
      if (item == null) continue;
      final key =
          '${item.name.toLowerCase()}|${(item.brand ?? '').toLowerCase()}|${item.kcalPer100g}';
      if (!seen.add(key)) continue;
      out.add(item);
      if (out.length >= AppConstants.maxFoodItems) break;
    }
    return out;
  }

  /// Lowercase, trim, collapse spaces (PRD-02 §2.4).
  static String normaliseQuery(String raw) =>
      raw.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  /// Stable cache key: 64-bit FNV-1a of the normalised query, as hex.
  static String cacheKey(String normalisedQuery) {
    var hash = BigInt.parse('cbf29ce484222325', radix: 16);
    final prime = BigInt.parse('100000001b3', radix: 16);
    final mask = (BigInt.one << 64) - BigInt.one;
    for (final unit in normalisedQuery.codeUnits) {
      hash = ((hash ^ BigInt.from(unit)) * prime) & mask;
    }
    return 'q_${hash.toRadixString(16).padLeft(16, '0')}';
  }
}
