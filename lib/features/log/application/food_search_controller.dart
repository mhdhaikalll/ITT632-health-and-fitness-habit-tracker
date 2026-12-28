import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:health_fitness_tracker/core/failures.dart';
import 'package:health_fitness_tracker/core/strings.dart';
import 'package:health_fitness_tracker/data/food/food_search_service.dart';
import 'package:health_fitness_tracker/data/food/off_normaliser.dart';
import 'package:health_fitness_tracker/domain/food_item.dart';

enum FoodSearchPhase { idle, cooldown, loading, results, error }

class FoodSearchState {
  const FoodSearchState({
    this.phase = FoodSearchPhase.idle,
    this.items = const [],
    this.localMatches = const [],
    this.source,
    this.cooldownSeconds = 0,
    this.error,
  });

  final FoodSearchPhase phase;
  final List<FoodItem> items;

  /// Malaysian dishes from the bundled list, shown first (PRD-01 §3.6).
  final List<FoodItem> localMatches;
  final FoodResultSource? source;
  final int cooldownSeconds;
  final String? error;

  bool get busy =>
      phase == FoodSearchPhase.loading || phase == FoodSearchPhase.cooldown;
}

/// Meal search (APP-06, OFF-01…05). Runs **on submit only**; a provider
/// call waiting on the 6 s throttle shows a cooldown; cached results are
/// instant.
class FoodSearchController extends Notifier<FoodSearchState> {
  Timer? _ticker;

  @override
  FoodSearchState build() {
    ref.onDispose(() => _ticker?.cancel());
    return const FoodSearchState();
  }

  Future<void> submit(String raw) async {
    if (state.busy) return;
    final query = OffNormaliser.normaliseQuery(raw);
    if (query.length < 2) {
      state = const FoodSearchState(
        phase: FoodSearchPhase.error,
        error: Strings.valFoodQuery,
      );
      return;
    }
    // Wait for the bundled list: reading `.value` before the first load
    // finished silently dropped every Malaysian dish on the first search.
    final bundled = await ref.read(localFoodsProvider.future);
    final local = bundled
        .where((f) => f.matches(query))
        .map((f) => f.toFoodItem())
        .toList();
    state = FoodSearchState(
      phase: FoodSearchPhase.loading,
      localMatches: local,
    );
    try {
      final result = await ref
          .read(foodSearchServiceProvider)
          .search(query, onCooldown: (wait) => _startCooldown(wait, local));
      _ticker?.cancel();
      state = FoodSearchState(
        phase: FoodSearchPhase.results,
        items: result.items,
        localMatches: local,
        source: result.source,
      );
    } on AppFailure catch (f) {
      _ticker?.cancel();
      state = FoodSearchState(
        phase: FoodSearchPhase.error,
        localMatches: local,
        error: f.message.isEmpty ? Strings.valFoodQuery : f.message,
      );
    }
  }

  void _startCooldown(Duration wait, List<FoodItem> local) {
    var left = (wait.inMilliseconds / 1000).ceil();
    state = FoodSearchState(
      phase: FoodSearchPhase.cooldown,
      localMatches: local,
      cooldownSeconds: left,
    );
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (t) {
      left--;
      if (left <= 0 || state.phase != FoodSearchPhase.cooldown) {
        t.cancel();
        if (state.phase == FoodSearchPhase.cooldown) {
          state = FoodSearchState(
            phase: FoodSearchPhase.loading,
            localMatches: local,
          );
        }
        return;
      }
      state = FoodSearchState(
        phase: FoodSearchPhase.cooldown,
        localMatches: local,
        cooldownSeconds: left,
      );
    });
  }
}

final foodSearchControllerProvider =
    NotifierProvider.autoDispose<FoodSearchController, FoodSearchState>(
      FoodSearchController.new,
    );
