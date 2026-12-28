/**
 * Next-week goal suggestion (PRD-03 §4.8). Pure.
 *
 * Rule order (logged in docs/DECISIONS.md D11):
 *  1. BMI < 18.5 with goal `lose` → recommend `maintain`, no deficit (SAF-03).
 *  2. No weight slope (fewer than 3 logs on 3 distinct days) → no change.
 *  3. Losing/gaining faster than 1 kg/week → ease off (+150 / −150), regardless
 *     of adherence, because it is a safety correction.
 *  4. Adherence < 0.6 → no change; ask for consistent logging.
 *  5. The remaining table rows (−100 / +100).
 * The calorie floor is applied last; nothing can bypass it (SAF-01).
 */

import { daysBetween } from './dates.js';
import type { DaySummary } from './insights.js';
import {
  CALORIE_FLOOR,
  bmi,
  computeTargets,
  round50,
  type Goal,
  type TargetsInput,
} from './targets.js';

export const ADHERENCE_COMPONENT_MIN = 80;
export const ADHERENCE_MIN = 0.6;
export const MIN_WEIGHT_DAYS = 3;
export const WEIGHT_WINDOW_DAYS = 14;
export const WATER_LOW_PCT = 70;
export const WATER_STEP_ML = 250;
export const LOW_BMI = 18.5;

export type GoalFlag =
  'LOW_BMI' | 'FLOOR_APPLIED' | 'FAST_CHANGE' | 'LOW_ADHERENCE' | 'NO_WEIGHT_TREND';

export interface WeightPoint {
  date: string;
  kg: number;
}

export interface GoalsInput {
  week: string;
  profile: TargetsInput;
  currentCalorieTarget: number;
  currentWaterTargetMl: number;
  weightLogs: readonly WeightPoint[];
  days: readonly DaySummary[];
}

export interface GoalSuggestion {
  week: string;
  goal: Goal;
  calorieTarget: number;
  waterTargetMl: number;
  adherence: number;
  weightSlopeKgPerWeek: number | null;
  flags: GoalFlag[];
  rationale: string[];
}

const round2 = (v: number): number => Math.round(v * 100) / 100;

export function adherence(days: readonly DaySummary[]): number {
  const good = days.filter(
    (d) => d.logged && d.calorieComponent >= ADHERENCE_COMPONENT_MIN,
  ).length;
  return good / 7;
}

/** Least-squares slope in kg/week; null with fewer than 3 distinct days. */
export function weightSlopeKgPerWeek(points: readonly WeightPoint[]): number | null {
  const distinctDays = new Set(points.map((p) => p.date));
  if (points.length < MIN_WEIGHT_DAYS || distinctDays.size < MIN_WEIGHT_DAYS) return null;

  const origin = [...distinctDays].sort()[0]!;
  const xs = points.map((p) => daysBetween(origin, p.date));
  const ys = points.map((p) => p.kg);
  const n = points.length;
  const mx = xs.reduce((a, b) => a + b, 0) / n;
  const my = ys.reduce((a, b) => a + b, 0) / n;
  let num = 0;
  let den = 0;
  for (let i = 0; i < n; i += 1) {
    num += (xs[i]! - mx) * (ys[i]! - my);
    den += (xs[i]! - mx) ** 2;
  }
  return den === 0 ? null : (num / den) * 7;
}

interface Adjustment {
  change: number;
  flags: GoalFlag[];
  rationale: string;
}

function calorieAdjustment(goal: Goal, adh: number, slope: number | null): Adjustment {
  if (slope === null) {
    return {
      change: 0,
      flags: ['NO_WEIGHT_TREND'],
      rationale: 'Log your weight on at least 3 different days so we can see a trend.',
    };
  }
  if (goal === 'lose' && slope < -1.0) {
    return {
      change: 150,
      flags: ['FAST_CHANGE'],
      rationale:
        'Weight is dropping faster than 1 kg a week, so the target is raised by 150 kcal.',
    };
  }
  if (goal === 'gain' && slope > 1.0) {
    return {
      change: -150,
      flags: ['FAST_CHANGE'],
      rationale:
        'Weight is rising faster than 1 kg a week, so the target is lowered by 150 kcal.',
    };
  }
  if (adh < ADHERENCE_MIN) {
    return {
      change: 0,
      flags: ['LOW_ADHERENCE'],
      rationale: 'Try to stay near your calorie target on more days before we change it.',
    };
  }
  if (goal === 'lose' && slope > -0.25) {
    return {
      change: -100,
      flags: [],
      rationale: 'Progress has slowed, so the target is lowered by 100 kcal.',
    };
  }
  if (goal === 'gain' && slope < 0.25) {
    return {
      change: 100,
      flags: [],
      rationale: 'Progress has slowed, so the target is raised by 100 kcal.',
    };
  }
  if (goal === 'maintain' && slope > 0.5) {
    return {
      change: -100,
      flags: [],
      rationale: 'Weight is creeping up, so the target is lowered by 100 kcal.',
    };
  }
  if (goal === 'maintain' && slope < -0.5) {
    return {
      change: 100,
      flags: [],
      rationale: 'Weight is drifting down, so the target is raised by 100 kcal.',
    };
  }
  return {
    change: 0,
    flags: [],
    rationale: 'You are on track. Keep your current calorie target.',
  };
}

export function suggestWater(
  days: readonly DaySummary[],
  waterTargetMl: number,
): { waterTargetMl: number; rationale: string } {
  const waterDays = days.filter((d) => d.hasWaterLog && d.waterGoalMl > 0);
  if (waterDays.length === 0) {
    return { waterTargetMl, rationale: 'Keep aiming for your full water target.' };
  }
  const avgPct =
    waterDays.reduce((s, d) => s + (d.waterMl / d.waterGoalMl) * 100, 0) /
    waterDays.length;
  if (avgPct >= WATER_LOW_PCT) {
    return { waterTargetMl, rationale: 'Good hydration. Keep your full water target.' };
  }
  const avgMl = waterDays.reduce((s, d) => s + d.waterMl, 0) / waterDays.length;
  const stepped = Math.min(waterTargetMl, round50(avgMl + WATER_STEP_ML));
  return {
    waterTargetMl: stepped,
    rationale: `Water averaged ${Math.round(avgPct)}% of goal. Aim for ${stepped} ml next week as a step up.`,
  };
}

export function suggestGoals(input: GoalsInput): GoalSuggestion {
  const { profile } = input;
  const adh = adherence(input.days);
  const slopeRaw = weightSlopeKgPerWeek(input.weightLogs);
  const slope = slopeRaw === null ? null : round2(slopeRaw);
  const water = suggestWater(input.days, input.currentWaterTargetMl);

  const base = {
    week: input.week,
    waterTargetMl: water.waterTargetMl,
    adherence: round2(adh),
    weightSlopeKgPerWeek: slope,
  };

  if (profile.goal === 'lose' && bmi(profile.weightKg, profile.heightCm) < LOW_BMI) {
    const maintenance = computeTargets({ ...profile, goal: 'maintain' });
    return {
      ...base,
      goal: 'maintain',
      calorieTarget: maintenance.calorieTarget,
      flags: ['LOW_BMI'],
      rationale: [
        'Your BMI is below 18.5, so we suggest maintaining your weight instead of losing.',
        water.rationale,
      ],
    };
  }

  const adj = calorieAdjustment(profile.goal, adh, slope);
  const floor = CALORIE_FLOOR[profile.sex];
  const proposed = Math.round(input.currentCalorieTarget + adj.change);
  const flags = [...adj.flags];
  const rationale = [adj.rationale];
  let calorieTarget = proposed;
  if (proposed < floor) {
    calorieTarget = floor;
    flags.push('FLOOR_APPLIED');
    rationale.push('The target was kept at the minimum safe level.');
  }
  rationale.push(water.rationale);

  return { ...base, goal: profile.goal, calorieTarget, flags, rationale };
}
