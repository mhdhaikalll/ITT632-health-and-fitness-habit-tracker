/**
 * Streak (PRD-00 §6.5). A day counts if it has at least one meal or water log.
 * Streak = consecutive counted days ending on `asOf`, or on the day before when
 * `asOf` has no log yet. Pure.
 */

import { addDays } from './dates.js';

/** Activity types that make a day count towards the streak. */
export const STREAK_LOG_TYPES = ['meal', 'water'] as const;

/** Window of history the API reads to compute a streak (one Firestore query). */
export const STREAK_LOOKBACK_DAYS = 120;

export function streakAsOf(activeDays: ReadonlySet<string>, asOf: string): number {
  let cursor = activeDays.has(asOf) ? asOf : addDays(asOf, -1);
  let count = 0;
  while (activeDays.has(cursor)) {
    count += 1;
    cursor = addDays(cursor, -1);
  }
  return count;
}

/** Longest run of consecutive days in the set. */
export function longestRun(activeDays: ReadonlySet<string>): number {
  let best = 0;
  for (const day of activeDays) {
    if (activeDays.has(addDays(day, -1))) continue; // not a run start
    let len = 0;
    let cursor = day;
    while (activeDays.has(cursor)) {
      len += 1;
      cursor = addDays(cursor, 1);
    }
    best = Math.max(best, len);
  }
  return best;
}

export interface StreakState {
  current: number;
  longest: number;
  lastLogDate: string | null;
}

/** Profile streak as of `today`, never lowering a previously stored longest. */
export function streakState(
  activeDays: ReadonlySet<string>,
  today: string,
  previousLongest = 0,
): StreakState {
  const current = streakAsOf(activeDays, today);
  const sorted = [...activeDays].filter((d) => d <= today).sort();
  return {
    current,
    longest: Math.max(previousLongest, current, longestRun(activeDays)),
    lastLogDate: sorted.at(-1) ?? null,
  };
}
