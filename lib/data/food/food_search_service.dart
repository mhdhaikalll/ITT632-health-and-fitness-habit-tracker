import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:health_fitness_tracker/core/constants.dart';
import 'package:health_fitness_tracker/core/failures.dart';
import 'package:health_fitness_tracker/data/food/off_client.dart';
import 'package:health_fitness_tracker/data/food/off_normaliser.dart';
import 'package:health_fitness_tracker/data/food/search_throttle.dart';
import 'package:health_fitness_tracker/data/profile/profile_repository.dart';
import 'package:health_fitness_tracker/domain/food_item.dart';

/// A cached search: normalised items and when they were fetched.
class CachedSearch {
  const CachedSearch(this.items, this.cachedAt);
  final List<FoodItem> items;
  final DateTime cachedAt;
}

/// `foodCache/{key}` (shared, no personal data; PRD-02 §1.2).
abstract interface class FoodCache {
  Future<CachedSearch?> read(String key);
  Future<void> write(String key, String query, List<FoodItem> items);
}

class FirestoreFoodCache implements FoodCache {
  FirestoreFoodCache(this._db);
  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _doc(String key) =>
      _db.collection(AppConstants.foodCacheCollection).doc(key);

  @override
  Future<CachedSearch?> read(String key) async {
    try {
      final snap = await _doc(key).get();
      final d = snap.data();
      final at = d?['cachedAt'];
      if (d == null || at is! Timestamp || d['items'] is! List) return null;
      final items = (d['items'] as List)
          .map(FoodItem.fromCacheMap)
          .nonNulls
          .toList();
      return CachedSearch(items, at.toDate());
    } on FirebaseException {
      return null; // offline with nothing cached locally
    }
  }

  @override
  Future<void> write(String key, String query, List<FoodItem> items) async {
    try {
      await _doc(key).set({
        'query': query.length > 200 ? query.substring(0, 200) : query,
        'items': items
            .take(AppConstants.maxFoodItems)
            .map((i) => i.toCacheMap())
            .toList(),
        'cachedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException {
      // A cache write failing must never fail the search.
    }
  }
}

enum FoodResultSource { cache, provider, staleCache }

class FoodSearchResult {
  const FoodSearchResult(this.items, this.source);
  final List<FoodItem> items;
  final FoodResultSource source;
}

/// Cache-first search with throttle and fallbacks (PRD-02 §2.4, OFF-03/04/05).
class FoodSearchService {
  FoodSearchService({
    required OffClient client,
    required FoodCache cache,
    SearchThrottle? throttle,
    DateTime Function()? clock,
  }) : _client = client,
       _cache = cache,
       throttle = throttle ?? SearchThrottle(clock: clock),
       _clock = clock ?? DateTime.now;

  final OffClient _client;
  final FoodCache _cache;
  final SearchThrottle throttle;
  final DateTime Function() _clock;

  /// Searches; [onCooldown] is told how long a queued provider call waits.
  Future<FoodSearchResult> search(
    String raw, {
    void Function(Duration wait)? onCooldown,
  }) async {
    final query = OffNormaliser.normaliseQuery(raw);
    if (query.length < AppConstants.minFoodQueryLength) {
      throw const ValidationFailure('');
    }
    final key = OffNormaliser.cacheKey(query);
    final cached = await _cache.read(key);
    if (cached != null &&
        _clock().difference(cached.cachedAt) < AppConstants.foodCacheTtl) {
      return FoodSearchResult(cached.items, FoodResultSource.cache);
    }

    // Queue behind the throttle instead of dropping the submit.
    // Re-check after waking so two queued submits can never both go out.
    while (throttle.remaining > Duration.zero) {
      final wait = throttle.remaining;
      onCooldown?.call(wait);
      await Future<void>.delayed(wait);
    }
    throttle.markCalled();
    try {
      final items = await _client.search(query);
      await _cache.write(key, query, items);
      return FoodSearchResult(items, FoodResultSource.provider);
    } on OffUnavailable {
      if (cached != null) {
        return FoodSearchResult(cached.items, FoodResultSource.staleCache);
      }
      throw const FoodSearchUnavailableFailure();
    }
  }
}

/// A Malaysian dish from `assets/local_foods.json` (PRD-02 §2.5).
class LocalFood {
  const LocalFood({
    required this.name,
    required this.servingG,
    required this.kcal,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    this.aliases = const [],
  });

  final String name;
  final double servingG;
  final double kcal;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final List<String> aliases;

  /// Per-100 g view so the same serving editor scales it.
  FoodItem toFoodItem() {
    final f = 100 / servingG;
    double r(double v) => (v * f * 10).roundToDouble() / 10;
    return FoodItem(
      name: name,
      kcalPer100g: r(kcal),
      proteinPer100g: r(proteinG),
      carbsPer100g: r(carbsG),
      fatPer100g: r(fatG),
      servingG: servingG,
      local: true,
    );
  }

  bool matches(String normalisedQuery) {
    if (normalisedQuery.isEmpty) return false;
    final hay = [name, ...aliases].map((s) => s.toLowerCase());
    return hay.any((h) => h.contains(normalisedQuery));
  }

  static List<LocalFood> parseAll(String jsonText) {
    final data = jsonDecode(jsonText);
    final foods = data is Map ? data['foods'] : null;
    if (foods is! List) return const [];
    return [
      for (final f in foods.whereType<Map>())
        LocalFood(
          name: '${f['name']}',
          servingG: (f['servingG'] as num).toDouble(),
          kcal: (f['kcal'] as num).toDouble(),
          proteinG: (f['proteinG'] as num).toDouble(),
          carbsG: (f['carbsG'] as num).toDouble(),
          fatG: (f['fatG'] as num).toDouble(),
          aliases: (f['aliases'] as List? ?? const [])
              .map((a) => '$a')
              .toList(),
        ),
    ];
  }
}

final localFoodsProvider = FutureProvider<List<LocalFood>>((ref) async {
  try {
    return LocalFood.parseAll(
      await rootBundle.loadString('assets/local_foods.json'),
    );
  } on Exception {
    return const [];
  }
});

final offClientProvider = Provider<OffClient>((ref) => OffClient());

final foodCacheProvider = Provider<FoodCache>(
  (ref) => FirestoreFoodCache(ref.watch(firestoreProvider)),
);

final foodSearchServiceProvider = Provider<FoodSearchService>(
  (ref) => FoodSearchService(
    client: ref.watch(offClientProvider),
    cache: ref.watch(foodCacheProvider),
  ),
);
