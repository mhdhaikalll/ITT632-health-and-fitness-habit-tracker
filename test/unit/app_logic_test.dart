import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:health_fitness_tracker/app/router.dart';
import 'package:health_fitness_tracker/core/date_key_service.dart';
import 'package:health_fitness_tracker/core/failures.dart';
import 'package:health_fitness_tracker/core/strings.dart';
import 'package:health_fitness_tracker/core/validators.dart';
import 'package:health_fitness_tracker/data/api/recompute_scheduler.dart';
import 'package:health_fitness_tracker/data/food/food_search_service.dart';
import 'package:health_fitness_tracker/data/food/off_client.dart';
import 'package:health_fitness_tracker/data/food/off_normaliser.dart';
import 'package:health_fitness_tracker/data/food/search_throttle.dart';
import 'package:health_fitness_tracker/domain/api_models.dart';
import 'package:health_fitness_tracker/domain/food_item.dart';
import 'package:health_fitness_tracker/domain/log_entry.dart';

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

class _MemoryCache implements FoodCache {
  final entries = <String, CachedSearch>{};
  int writes = 0;

  @override
  Future<CachedSearch?> read(String key) async => entries[key];

  @override
  Future<void> write(String key, String query, List<FoodItem> items) async {
    writes++;
    entries[key] = CachedSearch(items, DateTime.now());
  }
}

const _oats = FoodItem(
  name: 'Rolled oats',
  brand: 'Test',
  kcalPer100g: 380,
  proteinPer100g: 13,
  carbsPer100g: 60,
  fatPer100g: 7,
);

void main() {
  setUpAll(DateKeyService.ensureInitialized);

  group('DateKeyService with IANA zones (D6)', () {
    test('23:59 and 00:01 Kuala Lumpur are different days', () {
      expect(
        DateKeyService.dateKeyFor(
          DateTime.utc(2026, 11, 29, 15, 59),
          'Asia/Kuala_Lumpur',
        ),
        '2026-11-29',
      );
      expect(
        DateKeyService.dateKeyFor(
          DateTime.utc(2026, 11, 29, 16, 1),
          'Asia/Kuala_Lumpur',
        ),
        '2026-11-30',
      );
    });

    test('a non-KL zone, and an unknown zone falls back to KL', () {
      final instant = DateTime.utc(2026, 11, 30, 3);
      expect(
        DateKeyService.dateKeyFor(instant, 'America/New_York'),
        '2026-11-29',
      );
      expect(DateKeyService.dateKeyFor(instant, 'Not/AZone'), '2026-11-30');
      expect(DateKeyService.isValidTimezone('Not/AZone'), isFalse);
    });

    test('local hour and time label respect half-hour zones', () {
      final instant = DateTime.utc(2026, 11, 29, 15, 45);
      expect(DateKeyService.localHour(instant, 'Asia/Kuala_Lumpur'), 23);
      expect(DateKeyService.localTimeLabel(instant, 'Asia/Kolkata'), '21:15');
    });

    test('week helpers', () {
      expect(DateKeyService.weekStart('2026-W48'), '2026-11-23');
      expect(DateKeyService.weekDays('2026-W48').last, '2026-11-29');
      expect(DateKeyService.lastCompletedWeek('2026-11-30'), '2026-W48');
      expect(DateKeyService.lastDays('2026-12-01', 3), [
        '2026-12-01',
        '2026-11-30',
        '2026-11-29',
      ]);
    });
  });

  group('serving scaling (PRD-01 §3.6)', () {
    test('scales per-100 g values to the serving', () {
      final n = scaleFood(_oats, 40);
      expect(n.kcal, 152);
      expect(n.proteinG, 5.2);
      expect(n.carbsG, 24);
      expect(n.fatG, 2.8);
    });

    test('missing macros count as 0 and mark the item incomplete', () {
      const item = FoodItem(name: 'X', kcalPer100g: 200);
      expect(item.incomplete, isTrue);
      expect(scaleFood(item, 150).proteinG, 0);
      expect(scaleFood(item, 0).kcal, 0);
    });

    test('cache map omits missing macros and round-trips', () {
      const item = FoodItem(name: 'X', kcalPer100g: 200, proteinPer100g: 5);
      final map = item.toCacheMap();
      expect(map.containsKey('carbsPer100g'), isFalse);
      expect(FoodItem.fromCacheMap(map), item);
      expect(FoodItem.fromCacheMap({'name': 'bad'}), isNull);
    });
  });

  group('validators (PRD-03 §3 ranges)', () {
    test('age 18–80 whole numbers', () {
      expect(Validators.age('25'), isNull);
      expect(Validators.age('16'), isNotNull);
      expect(Validators.age('81'), isNotNull);
      expect(Validators.age('25.5'), Strings.valWholeNumber);
      expect(Validators.age('abc'), Strings.valEnterNumber);
    });

    test('height, weight, water, duration, city, query', () {
      expect(Validators.heightCm('175'), isNull);
      expect(Validators.heightCm('119'), isNotNull);
      expect(Validators.weightKg('70,5'), isNull);
      expect(Validators.weightKg('251'), isNotNull);
      expect(Validators.waterMl('5000'), isNull);
      expect(Validators.waterMl('5001'), isNotNull);
      expect(Validators.waterMl('0'), isNotNull);
      expect(Validators.durationMin('600'), isNull);
      expect(Validators.durationMin('601'), isNotNull);
      expect(Validators.city('K'), isNotNull);
      expect(Validators.city('Kuala Lumpur'), isNull);
      expect(Validators.foodQuery('o'), isNotNull);
      expect(Validators.optionalGrams(''), isNull);
    });
  });

  group('API failure mapping', () {
    test('envelope codes become plain messages', () {
      final f = apiFailureFrom(404, {
        'error': {'code': 'CITY_NOT_FOUND', 'message': 'raw'},
      });
      expect(f.isCityNotFound, isTrue);
      expect(f.message, Strings.errCityNotFound);
      expect(f.message, isNot(contains('raw')));
    });

    test('falls back to the status when there is no envelope', () {
      expect(apiFailureFrom(409, 'oops').isProfileIncomplete, isTrue);
      expect(apiFailureFrom(503, null).isProviderUnavailable, isTrue);
      expect(apiFailureFrom(500, null).isTransient, isTrue);
      expect(apiFailureFrom(400, null).isTransient, isFalse);
    });
  });

  group('Open Food Facts normaliser (PRD-02 §2.3)', () {
    test('prefers kcal, converts kJ, drops no-energy and out-of-range', () {
      final items = OffNormaliser.normalise([
        {
          'product_name': ' Oats ',
          'brands': 'Brand A, Brand B',
          'nutriments': {
            'energy-kcal_100g': 380,
            'proteins_100g': 13,
            'carbohydrates_100g': '60',
            'fat_100g': 7,
          },
        },
        {
          'product_name': 'Juice',
          'brands': ['Fresh'],
          'nutriments': {'energy-kj_100g': 184.1},
        },
        {
          'product_name': 'No energy',
          'nutriments': {'proteins_100g': 1},
        },
        {
          'product_name': 'Impossible',
          'nutriments': {'energy-kcal_100g': 950},
        },
        {
          'product_name': '',
          'nutriments': {'energy-kcal_100g': 100},
        },
        'not a map',
      ]);
      expect(items, hasLength(2));
      expect(items[0].name, 'Oats');
      expect(items[0].brand, 'Brand A');
      expect(items[0].carbsPer100g, 60);
      expect(items[0].incomplete, isFalse);
      expect(items[1].kcalPer100g, 44);
      expect(items[1].brand, 'Fresh');
      expect(items[1].incomplete, isTrue);
    });

    test('strips language prefixes from brand tags', () {
      final items = OffNormaliser.normalise([
        {
          'product_name': 'Oats',
          'brands': ['xx:Nordic'],
          'nutriments': {'energy-kcal_100g': 370},
        },
        {
          'product_name': 'Bread',
          'brands': 'en:meijer, Other',
          'nutriments': {'energy-kcal_100g': 263},
        },
      ]);
      expect(items[0].brand, 'Nordic');
      expect(items[1].brand, 'meijer');
    });

    test('dedupes name+brand+kcal and caps at 25', () {
      final dupes = List.generate(
        3,
        (_) => {
          'product_name': 'Milk',
          'brands': 'X',
          'nutriments': {'energy-kcal_100g': 60},
        },
      );
      expect(OffNormaliser.normalise(dupes), hasLength(1));
      final many = List.generate(
        40,
        (i) => {
          'product_name': 'Item $i',
          'nutriments': {'energy-kcal_100g': 100},
        },
      );
      expect(OffNormaliser.normalise(many), hasLength(25));
    });

    test('query normalisation and a stable cache key', () {
      expect(OffNormaliser.normaliseQuery('  Rolled   OATS '), 'rolled oats');
      final a = OffNormaliser.cacheKey('rolled oats');
      expect(a, OffNormaliser.cacheKey('rolled oats'));
      expect(a, isNot(OffNormaliser.cacheKey('oats')));
      expect(a, matches(RegExp(r'^q_[0-9a-f]{16}$')));
    });
  });

  group('search throttle (OFF-04)', () {
    test('one call per 6 s', () {
      var now = DateTime(2026);
      final t = SearchThrottle(clock: () => now);
      expect(t.canCall, isTrue);
      t.markCalled();
      now = now.add(const Duration(seconds: 2));
      expect(t.remaining, const Duration(seconds: 4));
      now = now.add(const Duration(seconds: 4));
      expect(t.canCall, isTrue);
    });
  });

  group('food search cache flow (PRD-02 §2.4)', () {
    test('second identical search is served from cache with no provider '
        'call', () async {
      final off = _FakeOff((_) async => [_oats]);
      final cache = _MemoryCache();
      final service = FoodSearchService(client: off, cache: cache);
      final first = await service.search('Oats');
      expect(first.source, FoodResultSource.provider);
      final second = await service.search('  oats ');
      expect(second.source, FoodResultSource.cache);
      expect(off.calls, 1);
      expect(cache.writes, 1);
    });

    test('provider down → stale cache, else a typed failure', () async {
      final off = _FakeOff((_) async => throw const OffUnavailable('503'));
      final cache = _MemoryCache()
        ..entries[OffNormaliser.cacheKey('oats')] = CachedSearch([
          _oats,
        ], DateTime.now().subtract(const Duration(days: 40)));
      final service = FoodSearchService(client: off, cache: cache);
      final stale = await service.search('oats');
      expect(stale.source, FoodResultSource.staleCache);
      expect(
        () => service.search('rice'),
        throwsA(isA<FoodSearchUnavailableFailure>()),
      );
    });

    test('rapid submits never exceed one provider call per 6 s', () {
      fakeAsync((async) {
        final off = _FakeOff((_) async => [_oats]);
        final service = FoodSearchService(
          client: off,
          cache: _MemoryCache(),
          clock: () => async.getClock(DateTime(2026)).now(),
        );
        final waits = <Duration>[];
        service.search('oats');
        async.flushMicrotasks();
        service.search('rice', onCooldown: waits.add);
        async.elapse(const Duration(seconds: 1));
        expect(off.calls, 1);
        expect(waits, isNotEmpty);
        async.elapse(const Duration(seconds: 6));
        expect(off.calls, 2);
      });
    });

    test('rejects queries under 2 characters before any call', () {
      final off = _FakeOff((_) async => []);
      final service = FoodSearchService(client: off, cache: _MemoryCache());
      expect(() => service.search(' a '), throwsA(isA<ValidationFailure>()));
      expect(off.calls, 0);
    });
  });

  group('recompute scheduler (D5)', () {
    test('debounces a burst into one call per date', () {
      fakeAsync((async) {
        final calls = <String>[];
        final s = RecomputeScheduler((d) async => calls.add(d));
        s.schedule('2026-11-29');
        s.schedule('2026-11-29');
        s.schedule('2026-11-28');
        async.elapse(const Duration(seconds: 2));
        expect(calls, unorderedEquals(['2026-11-29', '2026-11-28']));
      });
    });

    test('retries transient failures with back-off, not permanent ones', () {
      fakeAsync((async) {
        var attempts = 0;
        final s = RecomputeScheduler((d) async {
          attempts++;
          if (attempts < 3) {
            throw const ApiFailure(ApiCodes.network, 'offline');
          }
        });
        s.schedule('2026-11-29');
        async.elapse(const Duration(seconds: 2));
        expect(attempts, 1);
        async.elapse(const Duration(seconds: 15));
        expect(attempts, 2);
        async.elapse(const Duration(seconds: 30));
        expect(attempts, 3);
        async.elapse(const Duration(minutes: 10));
        expect(attempts, 3);

        var conflicts = 0;
        final p = RecomputeScheduler((d) async {
          conflicts++;
          throw const ApiFailure(ApiCodes.profileIncomplete, 'no targets');
        });
        p.schedule('2026-11-29');
        async.elapse(const Duration(minutes: 10));
        expect(conflicts, 1);
      });
    });

    test('retryNow fires pending retries immediately', () {
      fakeAsync((async) {
        var attempts = 0;
        final s = RecomputeScheduler((d) async {
          attempts++;
          if (attempts == 1) {
            throw const ApiFailure(ApiCodes.timeout, 'slow');
          }
        });
        s.schedule('2026-11-29');
        async.elapse(const Duration(seconds: 2));
        s.retryNow();
        async.elapse(Duration.zero);
        expect(attempts, 2);
      });
    });
  });

  group('router redirect rules (PRD-01 §2)', () {
    String? go(
      String loc, {
      String? uid = 'u',
      bool authLoaded = true,
      bool loaded = true,
      bool onboarded = true,
      String? configError,
    }) => redirectFor(
      location: loc,
      configError: configError,
      authLoaded: authLoaded,
      uid: uid,
      profileLoaded: loaded,
      onboarded: onboarded,
    );

    test('config error always shows the config screen', () {
      expect(go(Routes.dashboard, configError: 'x'), Routes.configError);
      expect(go(Routes.configError, configError: 'x'), isNull);
    });

    test('signed out → login; auth screens allowed', () {
      expect(go(Routes.dashboard, uid: null), Routes.login);
      expect(go(Routes.signUp, uid: null), isNull);
      expect(go(Routes.dashboard, authLoaded: false), Routes.splash);
    });

    test('no targets → onboarding; summary always reachable', () {
      expect(go(Routes.dashboard, onboarded: false), Routes.onboarding);
      expect(go(Routes.targetsSummary, onboarded: false), isNull);
      expect(go(Routes.log, loaded: false), Routes.splash);
    });

    test('onboarded users leave auth screens; deep link /log allowed', () {
      expect(go(Routes.login), Routes.dashboard);
      expect(go(Routes.onboarding), Routes.dashboard);
      expect(go(Routes.log), isNull);
    });
  });

  group('API model parsing', () {
    test('daily score and weekly report', () {
      final daily = DailyScore.fromApi({
        'date': '2026-11-29',
        'intake': {'kcal': 2044, 'waterMl': 1960, 'activeMin': 30},
        'waterGoalMl': 2450,
        'components': {'calories': 100, 'water': 80},
        'score': 96,
        'label': 'Excellent',
      })!;
      expect(daily.score, 96);
      expect(daily.components.water, 80);
      expect(DailyScore.fromApi({'weather': {}}), isNull);

      final weekly = WeeklyReport.fromApi({
        'week': '2026-W47',
        'avgScore': 73,
        'daysLogged': 6,
        'trend': [
          {'date': '2026-11-16', 'score': 60},
          {'date': '2026-11-17', 'score': null},
        ],
        'insights': [
          {'id': 'INS-SLEEP-LOW', 'severity': 'warn', 'message': 'm'},
        ],
        'suggestion': {
          'goal': 'lose',
          'calorieTarget': 1944,
          'waterTargetMl': 2450,
          'rationale': ['r'],
        },
      })!;
      expect(weekly.trend[1].score, isNull);
      expect(weekly.suggestion!.calorieTarget, 1944);
      expect(WeeklyReport.fromApi({'suggestion': {}}), isNull);
    });

    test('day totals add up meals and water only', () {
      final totals = DayTotals.of([
        LogEntry(
          id: '1',
          type: LogType.meal,
          dateKey: 'd',
          loggedAt: DateTime(2026),
          value: const {'kcal': 500, 'proteinG': 20},
        ),
        LogEntry(
          id: '2',
          type: LogType.water,
          dateKey: 'd',
          loggedAt: DateTime(2026),
          value: const {'ml': 250},
        ),
        LogEntry(
          id: '3',
          type: LogType.workout,
          dateKey: 'd',
          loggedAt: DateTime(2026),
          value: const {'durationMin': 30},
        ),
      ]);
      expect(totals.kcal, 500);
      expect(totals.waterMl, 250);
      expect(totals.mealCount, 1);
    });

    test('meal type defaults by hour', () {
      expect(MealType.forHour(7), MealType.breakfast);
      expect(MealType.forHour(13), MealType.lunch);
      expect(MealType.forHour(19), MealType.dinner);
      expect(MealType.forHour(23), MealType.snack);
    });
  });
}
