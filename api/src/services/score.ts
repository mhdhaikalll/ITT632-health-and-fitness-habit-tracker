/**
 * Daily health score 0–100 (PRD-00 §6.3). Pure.
 *
 * Components are computed unrounded; the response shows them to 2 decimals and
 * the score is the rounded weighted sum of the unrounded components.
 */

export const SCORE_WEIGHTS = {
  calories: 0.3,
  water: 0.2,
  exercise: 0.25,
  sleep: 0.15,
  streak: 0.1,
} as const;

export const CALORIE_FULL_BAND = 0.1;
export const CALORIE_ZERO_BAND = 0.4;
export const EXERCISE_GOAL_MIN = 30;
export const SLEEP_MIN_H = 7;
export const SLEEP_MAX_H = 9;
export const SLEEP_PENALTY_PER_HOUR = 25;
export const STREAK_GOAL_DAYS = 7;
export const MAX_SLEEP_HOURS = 24;

// Guards float noise so "exactly ±10%" scores 100 and "exactly ±40%" scores 0.
const EPS = 1e-9;

export type ScoreLabel = 'Excellent' | 'Good' | 'Fair' | 'Needs attention';

export interface Intake {
  kcal: number;
  waterMl: number;
  activeMin: number;
  sleepHours: number;
}

export interface ScoreInput {
  intake: Intake;
  /** Number of meal logs that day; no meals → calorie component 0. */
  mealCount: number;
  calorieTarget: number;
  waterGoalMl: number;
  streakDays: number;
}

export interface Components {
  calories: number;
  water: number;
  exercise: number;
  sleep: number;
  streak: number;
}

export interface ScoreResult {
  components: Components;
  score: number;
  label: ScoreLabel;
}

const clamp100 = (v: number): number => Math.max(0, Math.min(100, v));

export function calorieComponent(
  kcal: number,
  target: number,
  mealCount: number,
): number {
  if (mealCount <= 0 || target <= 0) return 0;
  const deviation = Math.abs(kcal - target) / target;
  if (deviation <= CALORIE_FULL_BAND + EPS) return 100;
  if (deviation >= CALORIE_ZERO_BAND - EPS) return 0;
  return (
    (100 * (CALORIE_ZERO_BAND - deviation)) / (CALORIE_ZERO_BAND - CALORIE_FULL_BAND)
  );
}

export function waterComponent(waterMl: number, goalMl: number): number {
  if (goalMl <= 0) return 0;
  return clamp100((waterMl / goalMl) * 100);
}

export function exerciseComponent(activeMin: number): number {
  return clamp100((activeMin / EXERCISE_GOAL_MIN) * 100);
}

export function sleepComponent(hours: number): number {
  if (hours >= SLEEP_MIN_H && hours <= SLEEP_MAX_H) return 100;
  if (hours < SLEEP_MIN_H) return clamp100((hours / SLEEP_MIN_H) * 100);
  return clamp100(100 - SLEEP_PENALTY_PER_HOUR * (hours - SLEEP_MAX_H));
}

export function streakComponent(days: number): number {
  return clamp100((days / STREAK_GOAL_DAYS) * 100);
}

export function labelFor(score: number): ScoreLabel {
  if (score >= 85) return 'Excellent';
  if (score >= 70) return 'Good';
  if (score >= 50) return 'Fair';
  return 'Needs attention';
}

const round2 = (v: number): number => Math.round(v * 100) / 100;

export function computeScore(input: ScoreInput): ScoreResult {
  const raw: Components = {
    calories: calorieComponent(input.intake.kcal, input.calorieTarget, input.mealCount),
    water: waterComponent(input.intake.waterMl, input.waterGoalMl),
    exercise: exerciseComponent(input.intake.activeMin),
    sleep: sleepComponent(input.intake.sleepHours),
    streak: streakComponent(input.streakDays),
  };
  const weighted =
    raw.calories * SCORE_WEIGHTS.calories +
    raw.water * SCORE_WEIGHTS.water +
    raw.exercise * SCORE_WEIGHTS.exercise +
    raw.sleep * SCORE_WEIGHTS.sleep +
    raw.streak * SCORE_WEIGHTS.streak;
  const score = Math.round(weighted + EPS);
  return {
    components: {
      calories: round2(raw.calories),
      water: round2(raw.water),
      exercise: round2(raw.exercise),
      sleep: round2(raw.sleep),
      streak: round2(raw.streak),
    },
    score,
    label: labelFor(score),
  };
}

/** Log value shapes as stored in Firestore (PRD-02 §1.2). */
export interface LogForIntake {
  type: string;
  value: Record<string, unknown>;
}

const num = (v: unknown): number => (typeof v === 'number' && Number.isFinite(v) ? v : 0);

/** Sums one day's logs. Several sleep logs on one date are summed, capped at 24 h. */
export function intakeFromLogs(logs: readonly LogForIntake[]): {
  intake: Intake;
  mealCount: number;
} {
  const intake: Intake = { kcal: 0, waterMl: 0, activeMin: 0, sleepHours: 0 };
  let mealCount = 0;
  for (const log of logs) {
    switch (log.type) {
      case 'meal':
        mealCount += 1;
        intake.kcal += num(log.value.kcal);
        break;
      case 'water':
        intake.waterMl += num(log.value.ml);
        break;
      case 'workout':
        intake.activeMin += num(log.value.durationMin);
        break;
      case 'sleep':
        intake.sleepHours += num(log.value.hours);
        break;
      default:
        break;
    }
  }
  intake.kcal = Math.round(intake.kcal);
  intake.sleepHours = Math.min(
    MAX_SLEEP_HOURS,
    Math.round(intake.sleepHours * 100) / 100,
  );
  return { intake, mealCount };
}
