/**
 * Weather → hydration bonus and workout tip (PRD-00 §6.2, PRD-02 §3.2).
 * Pure mapping only; the OpenWeather HTTP client lives in `lib/`.
 */

import { WATER_MAX_ML } from './targets.js';

export const HOT_TEMP_C = 35;
export const WARM_TEMP_C = 30;
export const HOT_BONUS_ML = 500;
export const WARM_BONUS_ML = 250;

export const TIPS = {
  hot: 'Very hot. Train early or late and drink more water.',
  warm: 'Warm today. Take water with you.',
  rain: 'Rain expected. Try an indoor workout.',
  good: 'Good conditions for outdoor activity.',
} as const;

export const WET_CONDITIONS = new Set(['Rain', 'Drizzle', 'Thunderstorm']);

export const ATTRIBUTION = 'Weather data by OpenWeather';

export function hydrationBonusMl(tempC: number): number {
  if (tempC >= HOT_TEMP_C) return HOT_BONUS_ML;
  if (tempC >= WARM_TEMP_C) return WARM_BONUS_ML;
  return 0;
}

/** Heat and rain can both apply; their tips are combined. */
export function workoutTip(tempC: number, condition: string): string {
  const tips: string[] = [];
  if (tempC >= HOT_TEMP_C) tips.push(TIPS.hot);
  else if (tempC >= WARM_TEMP_C) tips.push(TIPS.warm);
  if (WET_CONDITIONS.has(condition)) tips.push(TIPS.rain);
  return tips.length > 0 ? tips.join(' ') : TIPS.good;
}

/** `min(4000, base + bonus)`. */
export function waterGoalMl(baseWaterTargetMl: number, bonusMl: number): number {
  return Math.min(WATER_MAX_ML, baseWaterTargetMl + bonusMl);
}

export interface WeatherSnapshot {
  tempC: number;
  condition: string;
}

export interface WeatherView extends WeatherSnapshot {
  hydrationBonusMl: number;
  tip: string;
}

export function describeWeather(snapshot: WeatherSnapshot): WeatherView {
  return {
    tempC: snapshot.tempC,
    condition: snapshot.condition,
    hydrationBonusMl: hydrationBonusMl(snapshot.tempC),
    tip: workoutTip(snapshot.tempC, snapshot.condition),
  };
}
