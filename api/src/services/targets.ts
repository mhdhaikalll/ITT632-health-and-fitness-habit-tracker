/**
 * Targets engine (PRD-00 §6.1, PRD-03 §4.2). Pure; the single source of the
 * BMR / TDEE / calorie / macro / water formulas.
 *
 * Order: BMR → TDEE → raw target → apply floor → round → macros from the
 * **rounded** target. BMR/TDEE are rounded for display only.
 */

export type Sex = 'male' | 'female' | 'other';
export type ActivityLevel = 'sedentary' | 'light' | 'moderate' | 'active' | 'very_active';
export type Goal = 'lose' | 'maintain' | 'gain';

export interface TargetsInput {
  sex: Sex;
  age: number;
  heightCm: number;
  weightKg: number;
  activityLevel: ActivityLevel;
  goal: Goal;
  /** kg/week; default 0.5, max 1.0; ignored for `maintain`. */
  weeklyRateKg?: number | undefined;
}

export interface Macros {
  proteinG: number;
  carbsG: number;
  fatG: number;
}

export interface Targets {
  bmr: number;
  tdee: number;
  calorieTarget: number;
  floorApplied: boolean;
  macros: Macros;
  waterTargetMl: number;
  bmi: number;
}

export const SEX_CONSTANT: Record<Sex, number> = { male: 5, female: -161, other: -78 };

export const ACTIVITY_FACTOR: Record<ActivityLevel, number> = {
  sedentary: 1.2,
  light: 1.375,
  moderate: 1.55,
  active: 1.725,
  very_active: 1.9,
};

export const CALORIE_FLOOR: Record<Sex, number> = {
  female: 1200,
  male: 1500,
  other: 1350,
};

export const DEFAULT_WEEKLY_RATE_KG = 0.5;
export const MAX_WEEKLY_RATE_KG = 1.0;
export const KCAL_PER_KG = 7700;

/** Fractions of calories from protein / carbs / fat. */
export const MACRO_SPLIT: Record<Goal, { protein: number; carbs: number; fat: number }> =
  {
    lose: { protein: 0.3, carbs: 0.4, fat: 0.3 },
    maintain: { protein: 0.2, carbs: 0.5, fat: 0.3 },
    gain: { protein: 0.25, carbs: 0.5, fat: 0.25 },
  };

export const WATER_ML_PER_KG = 35;
export const WATER_MIN_ML = 1500;
export const WATER_MAX_ML = 4000;

export const FLOOR_NOTE = 'Your calorie target was raised to the minimum safe level.';

/** Rounds to the nearest 50 (used for every water amount). */
export function round50(value: number): number {
  return Math.round(value / 50) * 50;
}

export function bmr(
  input: Pick<TargetsInput, 'sex' | 'age' | 'heightCm' | 'weightKg'>,
): number {
  return (
    10 * input.weightKg + 6.25 * input.heightCm - 5 * input.age + SEX_CONSTANT[input.sex]
  );
}

export function bmi(weightKg: number, heightCm: number): number {
  const m = heightCm / 100;
  return weightKg / (m * m);
}

/** Daily kcal change for a goal (negative for lose). */
export function dailyAdjustment(goal: Goal, weeklyRateKg?: number): number {
  if (goal === 'maintain') return 0;
  const rate = weeklyRateKg ?? DEFAULT_WEEKLY_RATE_KG;
  const delta = (rate * KCAL_PER_KG) / 7;
  return goal === 'lose' ? -delta : delta;
}

/** Applies the floor to a raw target and rounds it (SAF-01). */
export function applyFloor(
  rawTarget: number,
  sex: Sex,
): { calorieTarget: number; floorApplied: boolean } {
  const floor = CALORIE_FLOOR[sex];
  if (rawTarget < floor) return { calorieTarget: floor, floorApplied: true };
  return { calorieTarget: Math.round(rawTarget), floorApplied: false };
}

export function macrosFor(calorieTarget: number, goal: Goal): Macros {
  const split = MACRO_SPLIT[goal];
  return {
    proteinG: Math.round((calorieTarget * split.protein) / 4),
    carbsG: Math.round((calorieTarget * split.carbs) / 4),
    fatG: Math.round((calorieTarget * split.fat) / 9),
  };
}

export function baseWaterTarget(weightKg: number): number {
  return Math.min(
    WATER_MAX_ML,
    Math.max(WATER_MIN_ML, round50(weightKg * WATER_ML_PER_KG)),
  );
}

export function computeTargets(input: TargetsInput): Targets {
  const rawBmr = bmr(input);
  const rawTdee = rawBmr * ACTIVITY_FACTOR[input.activityLevel];
  const rawTarget = rawTdee + dailyAdjustment(input.goal, input.weeklyRateKg);
  const { calorieTarget, floorApplied } = applyFloor(rawTarget, input.sex);

  return {
    bmr: Math.round(rawBmr),
    tdee: Math.round(rawTdee),
    calorieTarget,
    floorApplied,
    macros: macrosFor(calorieTarget, input.goal),
    waterTargetMl: baseWaterTarget(input.weightKg),
    bmi: Math.round(bmi(input.weightKg, input.heightCm) * 10) / 10,
  };
}

export const LOW_BMI_THRESHOLD = 18.5;
export const LOW_BMI_NOTE =
  'Your BMI is below 18.5, so targets are set to maintain your weight instead of losing.';

export interface SafeTargets extends Targets {
  /** The goal actually used (SAF-03 may turn `lose` into `maintain`). */
  goal: Goal;
  flags: ('LOW_BMI' | 'FLOOR_APPLIED')[];
}

/**
 * Targets with every safety guard applied (PRD-00 §6.6): BMI < 18.5 never gets
 * a deficit (SAF-03) and the floor always holds (SAF-01). Routes call this,
 * never `computeTargets` directly.
 */
export function computeSafeTargets(input: TargetsInput): SafeTargets {
  const lowBmi =
    input.goal === 'lose' && bmi(input.weightKg, input.heightCm) < LOW_BMI_THRESHOLD;
  const goal: Goal = lowBmi ? 'maintain' : input.goal;
  const targets = computeTargets({ ...input, goal });
  const flags: SafeTargets['flags'] = [];
  if (lowBmi) flags.push('LOW_BMI');
  if (targets.floorApplied) flags.push('FLOOR_APPLIED');
  return { ...targets, goal, flags };
}

/** Re-targets an accepted suggestion (D7): floor re-applied, macros from the result. */
export function targetsFromSuggestion(
  computed: SafeTargets,
  sex: Sex,
  suggestedCalories: number,
  suggestedWaterMl: number,
): SafeTargets {
  const { calorieTarget, floorApplied } = applyFloor(suggestedCalories, sex);
  const flags: SafeTargets['flags'] = computed.flags.filter((f) => f !== 'FLOOR_APPLIED');
  if (floorApplied) flags.push('FLOOR_APPLIED');
  return {
    ...computed,
    calorieTarget,
    floorApplied,
    macros: macrosFor(calorieTarget, computed.goal),
    waterTargetMl: Math.min(
      WATER_MAX_ML,
      Math.max(WATER_MIN_ML, round50(suggestedWaterMl)),
    ),
    flags,
  };
}
