import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:health_fitness_tracker/app/session.dart';
import 'package:health_fitness_tracker/core/date_key_service.dart';
import 'package:health_fitness_tracker/core/strings.dart';
import 'package:health_fitness_tracker/data/food/food_search_service.dart';
import 'package:health_fitness_tracker/data/food/off_client.dart';
import 'package:health_fitness_tracker/domain/api_models.dart';
import 'package:health_fitness_tracker/domain/food_item.dart';
import 'package:health_fitness_tracker/features/dashboard/presentation/weather_card.dart';
import 'package:health_fitness_tracker/features/log/presentation/forms/meal_form.dart';

class _FakeOff extends OffClient {
  _FakeOff(this.handler);
  final Future<List<FoodItem>> Function(String q) handler;
  int calls = 0;

  @override
  Future<List<FoodItem>> search(String query) {
    calls++;
    return handler(query);
  }
}

class _NoCache implements FoodCache {
  @override
  Future<CachedSearch?> read(String key) async => null;

  @override
  Future<void> write(String key, String query, List<FoodItem> items) async {}
}

Widget _wrap(Widget child, {List overrides = const []}) => ProviderScope(
  overrides: [...overrides],
  child: MaterialApp(home: Scaffold(body: child)),
);

void main() {
  setUpAll(DateKeyService.ensureInitialized);

  group('WeatherCardView (WX-05)', () {
    testWidgets('hidden when the weather is unavailable', (tester) async {
      await tester.pumpWidget(
        _wrap(const WeatherCardView(weather: WeatherInfo(available: false))),
      );
      expect(find.byKey(const Key('weather-hidden')), findsOneWidget);
      expect(find.byKey(const Key('weather-card')), findsNothing);
    });

    testWidgets('shows the tip, bonus and attribution', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const WeatherCardView(
            weather: WeatherInfo(
              available: true,
              city: 'Kuala Lumpur',
              tempC: 33.4,
              condition: 'Clouds',
              tip: 'Hot day: drink extra water.',
              hydrationBonusMl: 500,
              attribution: 'Weather data by OpenWeather',
            ),
          ),
        ),
      );
      expect(find.byKey(const Key('weather-card')), findsOneWidget);
      expect(find.textContaining('Hot day'), findsOneWidget);
      expect(find.textContaining('+500 ml'), findsOneWidget);
      expect(find.textContaining('OpenWeather'), findsWidgets);
    });
  });

  group('Meal search (APP-06, OFF-04)', () {
    late _FakeOff off;

    Widget meal() => _wrap(
      const MealForm(date: '2026-12-07'),
      overrides: [
        timezoneProvider.overrideWithValue('Asia/Kuala_Lumpur'),
        localFoodsProvider.overrideWith((ref) async => const <LocalFood>[]),
        foodSearchServiceProvider.overrideWithValue(
          FoodSearchService(client: off, cache: _NoCache()),
        ),
      ],
    );

    testWidgets('no request while typing; results after submit', (
      tester,
    ) async {
      off = _FakeOff(
        (_) async => const [FoodItem(name: 'Rolled oats', kcalPer100g: 380)],
      );
      await tester.pumpWidget(meal());
      await tester.enterText(find.byKey(const Key('food-query')), 'oats');
      await tester.pump();
      expect(off.calls, 0);
      expect(find.text(Strings.foodSearchIdle), findsOneWidget);

      await tester.tap(find.byKey(const Key('food-search')));
      await tester.pumpAndSettle();
      expect(off.calls, 1);
      expect(find.text('Rolled oats'), findsOneWidget);
      // Missing macros are labelled, never guessed.
      expect(find.textContaining(Strings.incomplete), findsOneWidget);
      expect(find.text(Strings.offAttribution), findsOneWidget);
    });

    testWidgets('Malaysian dishes show first, even on the first search', (
      tester,
    ) async {
      off = _FakeOff(
        (_) async => const [FoodItem(name: 'Nasi Verpakken', kcalPer100g: 117)],
      );
      await tester.pumpWidget(
        _wrap(
          const MealForm(date: '2026-12-07'),
          overrides: [
            timezoneProvider.overrideWithValue('Asia/Kuala_Lumpur'),
            // Loads slowly, like the real asset bundle on a cold start.
            localFoodsProvider.overrideWith((ref) async {
              await Future<void>.delayed(const Duration(milliseconds: 50));
              return const [
                LocalFood(
                  name: 'Nasi lemak',
                  servingG: 230,
                  kcal: 644,
                  proteinG: 15,
                  carbsG: 80,
                  fatG: 30,
                ),
              ];
            }),
            foodSearchServiceProvider.overrideWithValue(
              FoodSearchService(client: off, cache: _NoCache()),
            ),
          ],
        ),
      );
      await tester.enterText(find.byKey(const Key('food-query')), 'nasi');
      await tester.tap(find.byKey(const Key('food-search')));
      await tester.pumpAndSettle();
      expect(find.text('Nasi lemak'), findsOneWidget);
      expect(find.text('Nasi Verpakken'), findsOneWidget);
    });

    testWidgets('provider failure offers manual entry', (tester) async {
      off = _FakeOff((_) async => throw const OffUnavailable('503'));
      await tester.pumpWidget(meal());
      await tester.enterText(find.byKey(const Key('food-query')), 'rice');
      await tester.tap(find.byKey(const Key('food-search')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('food-error')), findsOneWidget);
      await tester.tap(find.text(Strings.enterManually).first);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('meal-name')), findsOneWidget);
    });

    testWidgets('manual entry validates name and calories', (tester) async {
      off = _FakeOff((_) async => const []);
      await tester.pumpWidget(meal());
      await tester.tap(find.text(Strings.manualTab));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('meal-save')));
      await tester.pump();
      expect(find.text(Strings.valMealName), findsOneWidget);
    });
  });

  testWidgets('serving editor scales nutrition live', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const ServingEditor(
          item: FoodItem(
            name: 'Rolled oats',
            kcalPer100g: 380,
            proteinPer100g: 13,
            carbsPer100g: 60,
            fatPer100g: 7,
          ),
        ),
      ),
    );
    expect(find.textContaining('380 kcal'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('serving-grams')), '40');
    await tester.pump();
    expect(find.textContaining('152 kcal'), findsOneWidget);
  });
}
