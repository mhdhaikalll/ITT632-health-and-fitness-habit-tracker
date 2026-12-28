import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'package:health_fitness_tracker/core/constants.dart';

/// The single place that turns timestamps into `dateKey`s (AGENT.md §8).
///
/// `dateKey` is `YYYY-MM-DD` in the user's IANA time zone (PRD-02 §1.2, plan
/// D6). The API is authoritative and re-validates every date; the app uses
/// this to send the intended `dateKey` with each log and to label screens.
class DateKeyService {
  const DateKeyService._();

  static bool _tzReady = false;

  /// Loads the IANA database once. Safe to call repeatedly.
  static void ensureInitialized() {
    if (_tzReady) return;
    tzdata.initializeTimeZones();
    _tzReady = true;
  }

  static tz.Location _location(String timezone) {
    ensureInitialized();
    try {
      return tz.getLocation(timezone);
    } on Exception {
      return tz.getLocation(AppConstants.defaultTimezone);
    }
  }

  /// True when [timezone] is a known IANA zone.
  static bool isValidTimezone(String timezone) {
    ensureInitialized();
    try {
      tz.getLocation(timezone);
      return true;
    } on Exception {
      return false;
    }
  }

  /// `YYYY-MM-DD` of [instant] in the IANA [timezone].
  static String dateKeyFor(DateTime instant, String timezone) {
    final local = tz.TZDateTime.from(instant, _location(timezone));
    return _format(local.year, local.month, local.day);
  }

  /// Today's `dateKey` in [timezone].
  static String today(String timezone, {DateTime? now}) =>
      dateKeyFor(now ?? DateTime.now(), timezone);

  /// Local hour (0–23) of [instant] in [timezone].
  static int localHour(DateTime instant, String timezone) =>
      tz.TZDateTime.from(instant, _location(timezone)).hour;

  /// `HH:mm` of [instant] in [timezone].
  static String localTimeLabel(DateTime instant, String timezone) {
    final t = tz.TZDateTime.from(instant, _location(timezone));
    return '${t.hour.toString().padLeft(2, '0')}:'
        '${t.minute.toString().padLeft(2, '0')}';
  }

  /// An instant on [dateKey] in [timezone] at the current local wall-clock
  /// time (used when logging onto a past day from the timeline).
  static DateTime instantOn(String dateKey, String timezone, {DateTime? now}) {
    final loc = _location(timezone);
    final clock = tz.TZDateTime.from(now ?? DateTime.now(), loc);
    final d = parse(dateKey);
    return tz.TZDateTime(loc, d.year, d.month, d.day, clock.hour, clock.minute);
  }

  /// Returns `YYYY-MM-DD` for [instant] shifted by [offset].
  static String dateKeyForOffset(DateTime instant, Duration offset) {
    final shifted = instant.toUtc().add(offset);
    return _format(shifted.year, shifted.month, shifted.day);
  }

  /// Parses a `YYYY-MM-DD` dateKey into a UTC midnight [DateTime].
  static DateTime parse(String dateKey) {
    final parts = dateKey.split('-');
    if (parts.length != 3) {
      throw FormatException('Invalid dateKey: $dateKey');
    }
    return DateTime.utc(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  /// True when [candidate] matches `YYYY-MM-DD` and is a real calendar date.
  static bool isValid(String candidate) {
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(candidate)) {
      return false;
    }
    try {
      final parsed = parse(candidate);
      return _format(parsed.year, parsed.month, parsed.day) == candidate;
    } on FormatException {
      return false;
    }
  }

  /// Calendar arithmetic on date keys.
  static String addDays(String dateKey, int days) {
    final d = parse(dateKey).add(Duration(days: days));
    return _format(d.year, d.month, d.day);
  }

  /// Yesterday's dateKey for the day [dateKey] names.
  static String previousDay(String dateKey) => addDays(dateKey, -1);

  /// [count] date keys ending at [end], newest first.
  static List<String> lastDays(String end, int count) => [
    for (var i = 0; i < count; i++) addDays(end, -i),
  ];

  /// ISO week id `YYYY-Www` (Monday start) for the day containing [dateKey].
  static String weekId(String dateKey) {
    final date = parse(dateKey);
    // ISO: a week belongs to the year of its Thursday.
    final thursday = date.add(Duration(days: 4 - date.weekday));
    final jan1 = DateTime.utc(thursday.year, 1, 1);
    final week = 1 + thursday.difference(jan1).inDays ~/ 7;
    final yy = thursday.year.toString().padLeft(4, '0');
    return '$yy-W${week.toString().padLeft(2, '0')}';
  }

  /// Monday `dateKey` of [weekId].
  static String weekStart(String weekId) {
    final match = RegExp(r'^(\d{4})-W(\d{2})$').firstMatch(weekId);
    if (match == null) throw FormatException('Invalid weekId: $weekId');
    final year = int.parse(match.group(1)!);
    final week = int.parse(match.group(2)!);
    final jan4 = DateTime.utc(year, 1, 4);
    final mondayWeek1 = jan4.subtract(Duration(days: jan4.weekday - 1));
    final monday = mondayWeek1.add(Duration(days: (week - 1) * 7));
    return _format(monday.year, monday.month, monday.day);
  }

  /// The seven date keys (Monday → Sunday) of [weekId].
  static List<String> weekDays(String weekId) {
    final start = weekStart(weekId);
    return [for (var i = 0; i < 7; i++) addDays(start, i)];
  }

  /// The last fully completed ISO week as of [today].
  static String lastCompletedWeek(String today) => weekId(addDays(today, -7));

  static String _format(int year, int month, int day) {
    final y = year.toString().padLeft(4, '0');
    final m = month.toString().padLeft(2, '0');
    final d = day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
