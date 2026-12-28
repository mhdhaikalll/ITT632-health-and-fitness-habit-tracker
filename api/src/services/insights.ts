/**
 * Weekly report and rule-based insights (PRD-03 §4.7). Pure.
 * Thresholds live in insightConfig.ts.
 */

import { isWeekend } from './dates.js';
import { INSIGHT_CONFIG as C } from './insightConfig.js';

export type Severity = 'warn' | 'info';

export type InsightId =
  | 'INS-WATER-WEEKEND'
  | 'INS-LATE-CAL'
  | 'INS-CAL-OVER'
  | 'INS-SLEEP-LOW'
  | 'INS-EXERCISE-LOW'
  | 'INS-LOW-LOGGING';

export interface Insight {
  id: InsightId;
  severity: Severity;
  message: string;
}

/** One day of the week, already aggregated from logs and the daily doc. */
export interface DaySummary {
  date: string;
  /** At least one log of any type. Only logged days count. */
  logged: boolean;
  score: number | null;
  calorieComponent: number;
  kcal: number;
  /** kcal from meals logged at or after `lateHour` local. */
  kcalLate: number;
  calorieTarget: number;
  waterMl: number;
  waterGoalMl: number;
  hasWaterLog: boolean;
  sleepHours: number;
  hasSleepLog: boolean;
  activeMin: number;
}

export const MESSAGES: Record<InsightId, string> = {
  'INS-WATER-WEEKEND':
    'You drank noticeably less water at the weekend. Try keeping a bottle nearby on Saturday and Sunday.',
  'INS-LATE-CAL':
    'A large share of your calories came after 9 pm on several days. An earlier dinner may help.',
  'INS-CAL-OVER': 'You were above your calorie target on several days this week.',
  'INS-SLEEP-LOW':
    'You slept under 7 hours on several nights. A regular bedtime may help.',
  'INS-EXERCISE-LOW':
    'You were active for less than 150 minutes this week. Short walks add up.',
  'INS-LOW-LOGGING': 'Log on at least 4 days to get a fuller weekly picture.',
};

const SEVERITY: Record<InsightId, Severity> = {
  'INS-WATER-WEEKEND': 'warn',
  'INS-LATE-CAL': 'warn',
  'INS-CAL-OVER': 'warn',
  'INS-SLEEP-LOW': 'warn',
  'INS-EXERCISE-LOW': 'info',
  'INS-LOW-LOGGING': 'info',
};

const make = (id: InsightId): Insight => ({
  id,
  severity: SEVERITY[id],
  message: MESSAGES[id],
});

const mean = (xs: readonly number[]): number =>
  xs.length === 0 ? NaN : xs.reduce((a, b) => a + b, 0) / xs.length;

const waterPct = (d: DaySummary): number =>
  d.waterGoalMl > 0 ? (d.waterMl / d.waterGoalMl) * 100 : 0;

export function computeInsights(days: readonly DaySummary[]): Insight[] {
  const logged = days.filter((d) => d.logged);
  if (logged.length < C.minLoggedDays) return [make('INS-LOW-LOGGING')];

  const found: Insight[] = [];

  const weekend = logged.filter((d) => isWeekend(d.date)).map(waterPct);
  const weekday = logged.filter((d) => !isWeekend(d.date)).map(waterPct);
  if (weekend.length > 0 && weekday.length > 0) {
    if (mean(weekday) - mean(weekend) >= C.waterWeekendGapPoints) {
      found.push(make('INS-WATER-WEEKEND'));
    }
  }

  const lateDays = logged.filter(
    (d) => d.kcal > 0 && d.kcalLate / d.kcal >= C.lateCalShare,
  );
  if (lateDays.length >= C.lateCalDays) found.push(make('INS-LATE-CAL'));

  const overDays = logged.filter(
    (d) => d.calorieTarget > 0 && d.kcal > d.calorieTarget * C.calOverRatio,
  );
  if (overDays.length >= C.calOverDays) found.push(make('INS-CAL-OVER'));

  const shortSleep = logged.filter(
    (d) => d.hasSleepLog && d.sleepHours < C.sleepLowHours,
  );
  if (shortSleep.length >= C.sleepLowDays) found.push(make('INS-SLEEP-LOW'));

  const activeMin = logged.reduce((sum, d) => sum + d.activeMin, 0);
  if (activeMin < C.exerciseWeeklyMin) found.push(make('INS-EXERCISE-LOW'));

  // warn before info; stable within a severity; at most `maxInsights`.
  return [
    ...found.filter((i) => i.severity === 'warn'),
    ...found.filter((i) => i.severity === 'info'),
  ].slice(0, C.maxInsights);
}

export interface DayScore {
  date: string;
  score: number | null;
}

export interface WeeklyReport {
  week: string;
  avgScore: number | null;
  daysLogged: number;
  bestDay: DayScore | null;
  worstDay: DayScore | null;
  trend: DayScore[];
  insights: Insight[];
}

export function buildWeeklyReport(
  week: string,
  days: readonly DaySummary[],
): WeeklyReport {
  const trend = days.map((d) => ({ date: d.date, score: d.logged ? d.score : null }));
  const scored = trend.filter(
    (d): d is { date: string; score: number } => d.score !== null,
  );
  const avg = scored.length > 0 ? Math.round(mean(scored.map((d) => d.score))) : null;

  let best: DayScore | null = null;
  let worst: DayScore | null = null;
  for (const d of scored) {
    if (!best || d.score > (best.score ?? -1)) best = d;
    if (!worst || d.score < (worst.score ?? 101)) worst = d;
  }

  return {
    week,
    avgScore: avg,
    daysLogged: days.filter((d) => d.logged).length,
    bestDay: best,
    worstDay: worst,
    trend,
    insights: computeInsights(days),
  };
}
