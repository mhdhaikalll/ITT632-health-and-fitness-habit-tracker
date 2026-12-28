import 'package:flutter_test/flutter_test.dart';

import 'package:health_fitness_tracker/core/date_key_service.dart';

void main() {
  group('DateKeyService.dateKeyForOffset', () {
    const klOffset = Duration(hours: 8);

    test('23:59 and 00:01 land on different dateKeys', () {
      final before = DateTime.utc(2026, 11, 29, 15, 59); // 23:59 KL
      final after = DateTime.utc(2026, 11, 29, 16, 1); // 00:01 KL next day
      expect(DateKeyService.dateKeyForOffset(before, klOffset), '2026-11-29');
      expect(DateKeyService.dateKeyForOffset(after, klOffset), '2026-11-30');
      expect(
        DateKeyService.dateKeyForOffset(before, klOffset),
        isNot(DateKeyService.dateKeyForOffset(after, klOffset)),
      );
    });

    test('UTC user around 16:00 UTC boundary differs from a KL user', () {
      final instant = DateTime.utc(2026, 11, 29, 16, 0);
      expect(
        DateKeyService.dateKeyForOffset(instant, Duration.zero),
        '2026-11-29',
      );
      expect(DateKeyService.dateKeyForOffset(instant, klOffset), '2026-11-30');
    });

    test('pads single-digit months and days', () {
      final instant = DateTime.utc(2026, 1, 4, 2, 0);
      expect(
        DateKeyService.dateKeyForOffset(instant, Duration.zero),
        '2026-01-04',
      );
    });

    test('negative offsets roll back a day', () {
      final instant = DateTime.utc(2026, 11, 30, 3, 0);
      expect(
        DateKeyService.dateKeyForOffset(instant, const Duration(hours: -5)),
        '2026-11-29',
      );
    });
  });

  group('DateKeyService.parse / isValid', () {
    test('parses to UTC midnight', () {
      expect(DateKeyService.parse('2026-11-29'), DateTime.utc(2026, 11, 29));
    });

    test('rejects malformed and impossible dates', () {
      expect(DateKeyService.isValid('2026-11-29'), isTrue);
      expect(DateKeyService.isValid('2026-1-9'), isFalse);
      expect(DateKeyService.isValid('2026-02-30'), isFalse);
      expect(DateKeyService.isValid('29-11-2026'), isFalse);
      expect(DateKeyService.isValid(''), isFalse);
    });

    test('throw on bad shape', () {
      expect(() => DateKeyService.parse('nope'), throwsFormatException);
    });
  });

  group('DateKeyService.weekId (ISO, Monday start)', () {
    test('Monday and the following Sunday share a week', () {
      // 2026-11-23 is a Monday.
      expect(
        DateKeyService.weekId('2026-11-23'),
        DateKeyService.weekId('2026-11-29'),
      );
    });

    test('consecutive Mondays differ by one week', () {
      expect(DateKeyService.weekId('2026-11-23'), '2026-W48');
      expect(DateKeyService.weekId('2026-11-30'), '2026-W49');
    });

    test('ISO week-year boundary (2027-01-01 is 2026-W53)', () {
      expect(DateKeyService.weekId('2027-01-01'), '2026-W53');
    });

    test('test vector week 2026-W47', () {
      // 2026-11-16 is a Monday in week 47.
      expect(DateKeyService.weekId('2026-11-16'), '2026-W47');
    });
  });

  group('DateKeyService.previousDay', () {
    test('crosses month boundary', () {
      expect(DateKeyService.previousDay('2026-12-01'), '2026-11-30');
    });

    test('crosses year boundary', () {
      expect(DateKeyService.previousDay('2027-01-01'), '2026-12-31');
    });

    test('handles leap day', () {
      expect(DateKeyService.previousDay('2028-03-01'), '2028-02-29');
    });
  });
}
