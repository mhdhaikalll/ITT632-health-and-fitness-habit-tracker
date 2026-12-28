/// App-wide constants that are **not** health formulas.
///
/// Health formulas (targets, score, burn, insights, goals) live only in
/// `api/src/services/` (AGENT.md §6.4). The app displays what the API returns.
/// The values below are validation ranges from PRD-03 §3 and PRD-02 §1.2,
/// duplicated here only so forms can reject bad input before a round trip.
abstract final class AppConstants {
  static const appVersion = '1.0.0';

  static const defaultTimezone = 'Asia/Kuala_Lumpur';
  static const defaultCity = 'Kuala Lumpur';
  static const defaultReminderTime = '21:00';

  static const minAge = 18;
  static const maxAge = 80;
  static const minHeightCm = 120.0;
  static const maxHeightCm = 230.0;
  static const minWeightKg = 30.0;
  static const maxWeightKg = 250.0;

  static const minWeeklyRateKg = 0.1;
  static const maxWeeklyRateKg = 1.0;
  static const defaultWeeklyRateKg = 0.5;

  /// Above this the onboarding shows "faster changes are harder to sustain".
  static const fastRateNoteKg = 0.75;

  static const minPasswordLength = 8;

  // Logs (PRD-02 §1.2, PRD-01 §3.5–3.8)
  static const waterChipsMl = [150, 250, 330, 500];
  static const minWaterMl = 1;
  static const maxWaterMl = 5000;
  static const quickWaterMl = 250;
  static const maxMealKcal = 5000;
  static const maxSleepHours = 24.0;
  static const sleepStepHours = 0.5;
  static const weightStepKg = 0.1;
  static const weightRecalcThreshold = 0.05;
  static const timelineDays = 30;

  /// Activities offered by the workout form (PRD-03 §4.6).
  static const activities = [
    'walking',
    'jogging',
    'running',
    'cycling',
    'swimming',
    'strength',
    'yoga',
    'hiit',
    'badminton',
    'football',
    'other',
  ];

  // In-house API (PRD-01 §4)
  /// How long to wait for Firestore to acknowledge a profile write.
  static const profileWriteTimeout = Duration(seconds: 8);

  static const apiBaseUrl = String.fromEnvironment('API_BASE_URL');
  static const apiColdStartTimeout = Duration(seconds: 30);
  static const apiTimeout = Duration(seconds: 10);
  static const recomputeDebounce = Duration(milliseconds: 1500);

  // Open Food Facts (PRD-02 §2)
  /// Team contact for the mandatory OFF User-Agent, supplied at build time
  /// (`--dart-define=OFF_CONTACT=team@example.org`); never hard-coded.
  static const offContact = String.fromEnvironment(
    'OFF_CONTACT',
    defaultValue: 'contact-not-set',
  );
  static const offUserAgent = 'VitalHabit/1.0 ($offContact)';
  static const foodSearchThrottle = Duration(seconds: 6);
  static const foodCacheTtl = Duration(days: 30);
  static const foodTimeout = Duration(seconds: 8);
  static const minFoodQueryLength = 2;
  static const maxFoodItems = 25;

  /// Firestore collection holding normalised OFF results (PRD-02 §1.2).
  static const foodCacheCollection = 'foodCache';

  // Reminders (PRD-02 §1.5)
  static const reminderEarliest = (hour: 7, minute: 0);
  static const reminderLatest = (hour: 22, minute: 30);

  /// Zones offered in Settings (D6). Any IANA zone is accepted by the API.
  static const timezones = [
    'Asia/Kuala_Lumpur',
    'Asia/Singapore',
    'Asia/Jakarta',
    'Asia/Bangkok',
    'Asia/Manila',
    'Asia/Tokyo',
    'Asia/Dubai',
    'Europe/London',
    'Australia/Sydney',
    'America/New_York',
    'UTC',
  ];
}
