/**
 * Every weekly-insight threshold in one place (PRD-03 §4.7).
 * Change a number here, never inline in insights.ts.
 */
export const INSIGHT_CONFIG = {
  /** Weekend mean water % must be at least this many points below weekdays. */
  waterWeekendGapPoints: 20,
  /** Local hour after which calories count as "late". */
  lateHour: 21,
  /** Share of a day's kcal logged late for the day to count. */
  lateCalShare: 0.3,
  /** Days needed to trigger the late-calories insight. */
  lateCalDays: 3,
  /** A day is "over" above this multiple of the calorie target. */
  calOverRatio: 1.1,
  calOverDays: 3,
  /** A day is "short sleep" under this many hours. */
  sleepLowHours: 7,
  sleepLowDays: 3,
  /** Weekly active minutes below this trigger the exercise insight. */
  exerciseWeeklyMin: 150,
  /** Fewer logged days than this → only the low-logging insight. */
  minLoggedDays: 4,
  /** Maximum insights returned. */
  maxInsights: 4,
} as const;
