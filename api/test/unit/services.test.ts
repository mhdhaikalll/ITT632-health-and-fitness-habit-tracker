import { describe, expect, it } from 'vitest';

import {
  ACTIVITIES,
  MET_TABLE,
  computeBurn,
  isActivity,
} from '../../src/services/burn.js';
import {
  DEFAULT_TIMEZONE,
  addDays,
  dateKeyFor,
  daysBetween,
  isAfterLocalHour,
  isValidDateKey,
  isValidTimeZone,
  isValidWeekId,
  isoWeekId,
  lastCompletedWeekId,
  resolveTimeZone,
  weekDateKeys,
} from '../../src/services/dates.js';
import {
  computeScore,
  intakeFromLogs,
  calorieComponent,
  labelFor,
  sleepComponent,
} from '../../src/services/score.js';
import { longestRun, streakAsOf, streakState } from '../../src/services/streak.js';
import { applyFloor, computeTargets, round50 } from '../../src/services/targets.js';
import {
  TIPS,
  describeWeather,
  hydrationBonusMl,
  waterGoalMl,
  workoutTip,
} from '../../src/services/weather.js';

describe('targets (PRD-03 §7)', () => {
  const base = {
    sex: 'male',
    age: 25,
    heightCm: 175,
    weightKg: 70,
    activityLevel: 'moderate',
  } as const;

  it('T1 male maintain', () => {
    expect(computeTargets({ ...base, goal: 'maintain' })).toEqual({
      bmr: 1674,
      tdee: 2594,
      calorieTarget: 2594,
      floorApplied: false,
      macros: { proteinG: 130, carbsG: 324, fatG: 86 },
      waterTargetMl: 2450,
      bmi: 22.9,
    });
  });

  it('T2 male lose 0.5', () => {
    const t = computeTargets({ ...base, goal: 'lose', weeklyRateKg: 0.5 });
    expect(t).toMatchObject({
      bmr: 1674,
      tdee: 2594,
      calorieTarget: 2044,
      floorApplied: false,
    });
    expect(t.macros).toEqual({ proteinG: 153, carbsG: 204, fatG: 68 });
    expect(t.waterTargetMl).toBe(2450);
  });

  it('T3 female sedentary lose → floor (SAF-01)', () => {
    const t = computeTargets({
      sex: 'female',
      age: 30,
      heightCm: 160,
      weightKg: 60,
      activityLevel: 'sedentary',
      goal: 'lose',
      weeklyRateKg: 0.5,
    });
    expect(t).toMatchObject({
      bmr: 1289,
      tdee: 1547,
      calorieTarget: 1200,
      floorApplied: true,
    });
    expect(t.macros).toEqual({ proteinG: 90, carbsG: 120, fatG: 40 });
    expect(t.waterTargetMl).toBe(2100);
  });

  it('defaults the rate to 0.5 and ignores it for maintain', () => {
    expect(computeTargets({ ...base, goal: 'lose' }).calorieTarget).toBe(2044);
    expect(
      computeTargets({ ...base, goal: 'maintain', weeklyRateKg: 1 }).calorieTarget,
    ).toBe(2594);
  });

  it('gain adds the surplus with gain macros', () => {
    const t = computeTargets({ ...base, goal: 'gain', weeklyRateKg: 0.5 });
    expect(t.calorieTarget).toBe(3144);
    expect(t.macros).toEqual({ proteinG: 197, carbsG: 393, fatG: 87 });
  });

  it('other sex uses −78 and the 1350 floor', () => {
    const t = computeTargets({ ...base, sex: 'other', goal: 'maintain' });
    expect(t.bmr).toBe(1591);
    expect(applyFloor(1000, 'other')).toEqual({
      calorieTarget: 1350,
      floorApplied: true,
    });
    expect(applyFloor(1499.6, 'male')).toEqual({
      calorieTarget: 1500,
      floorApplied: true,
    });
  });

  it('clamps water to 1500–4000 and rounds to 50', () => {
    expect(
      computeTargets({ ...base, weightKg: 30, goal: 'maintain' }).waterTargetMl,
    ).toBe(1500);
    expect(
      computeTargets({ ...base, weightKg: 250, goal: 'maintain' }).waterTargetMl,
    ).toBe(4000);
    expect(round50(2474)).toBe(2450);
    expect(round50(2475)).toBe(2500);
  });
});

describe('burn (PRD-03 §7)', () => {
  it('B1 jogging 30 min 70 kg → 245', () => {
    expect(computeBurn('jogging', 30, 70)).toEqual({
      activity: 'jogging',
      met: 7,
      durationMin: 30,
      kcalBurned: 245,
    });
  });

  it('B2 yoga 60 min 60 kg → 150', () => {
    expect(computeBurn('yoga', 60, 60).kcalBurned).toBe(150);
  });

  it('has a MET and citation for every activity', () => {
    for (const a of ACTIVITIES) {
      expect(MET_TABLE[a].met).toBeGreaterThan(0);
      expect(MET_TABLE[a].compendium.length).toBeGreaterThan(0);
    }
    expect(isActivity('jogging')).toBe(true);
    expect(isActivity('skydiving')).toBe(false);
  });
});

describe('weather mapping (PRD-03 §7)', () => {
  it.each([
    [29.9, 0],
    [30, 250],
    [34, 250],
    [35, 500],
  ])('%s °C → bonus %s', (temp, bonus) => {
    expect(hydrationBonusMl(temp)).toBe(bonus);
  });

  it('caps the goal at 4000', () => {
    expect(waterGoalMl(3900, 500)).toBe(4000);
    expect(waterGoalMl(2450, 250)).toBe(2700);
  });

  it('chooses and combines tips', () => {
    expect(workoutTip(36, 'Clear')).toBe(TIPS.hot);
    expect(workoutTip(31, 'Clouds')).toBe(TIPS.warm);
    expect(workoutTip(25, 'Rain')).toBe(TIPS.rain);
    expect(workoutTip(25, 'Clear')).toBe(TIPS.good);
    expect(workoutTip(32, 'Thunderstorm')).toBe(`${TIPS.warm} ${TIPS.rain}`);
    expect(describeWeather({ tempC: 33.4, condition: 'Clouds' })).toEqual({
      tempC: 33.4,
      condition: 'Clouds',
      hydrationBonusMl: 250,
      tip: TIPS.warm,
    });
  });
});

describe('daily score (PRD-03 §7)', () => {
  const run = (
    kcal: number,
    waterMl: number,
    goal: number,
    activeMin: number,
    sleepHours: number,
    streak: number,
  ) =>
    computeScore({
      intake: { kcal, waterMl, activeMin, sleepHours },
      mealCount: kcal > 0 ? 1 : 0,
      calorieTarget: 2044,
      waterGoalMl: goal,
      streakDays: streak,
    });

  it('S1 → 96 Excellent', () => {
    expect(run(2044, 1960, 2450, 30, 8, 7)).toEqual({
      components: { calories: 100, water: 80, exercise: 100, sleep: 100, streak: 100 },
      score: 96,
      label: 'Excellent',
    });
  });

  it('S2 → 73 Good', () => {
    expect(run(2300, 1960, 2450, 15, 6, 3)).toEqual({
      components: {
        calories: 91.59,
        water: 80,
        exercise: 50,
        sleep: 85.71,
        streak: 42.86,
      },
      score: 73,
      label: 'Good',
    });
  });

  it('S3 → 0 Needs attention', () => {
    expect(run(0, 0, 2450, 0, 0, 0)).toEqual({
      components: { calories: 0, water: 0, exercise: 0, sleep: 0, streak: 0 },
      score: 0,
      label: 'Needs attention',
    });
  });

  it('S4 heat bonus → 95 Excellent', () => {
    const r = run(2044, 1960, 2700, 30, 8, 7);
    expect(r.components.water).toBe(72.59);
    expect(r.score).toBe(95);
    expect(r.label).toBe('Excellent');
  });

  it('calorie edges: ±10% → 100, ±40% → 0, no meals → 0', () => {
    expect(calorieComponent(2000 * 1.1, 2000, 1)).toBe(100);
    expect(calorieComponent(2000 * 0.9, 2000, 1)).toBe(100);
    expect(calorieComponent(2000 * 1.4, 2000, 1)).toBe(0);
    expect(calorieComponent(2000 * 0.6, 2000, 1)).toBe(0);
    expect(calorieComponent(2000, 2000, 0)).toBe(0);
    expect(calorieComponent(2000 * 1.25, 2000, 1)).toBeCloseTo(50, 6);
  });

  it('sleep edges', () => {
    expect(sleepComponent(9)).toBe(100);
    expect(sleepComponent(7)).toBe(100);
    expect(sleepComponent(10)).toBe(75);
    expect(sleepComponent(12)).toBe(25);
    expect(sleepComponent(13)).toBe(0);
    expect(sleepComponent(20)).toBe(0);
  });

  it('labels at boundaries', () => {
    expect(labelFor(85)).toBe('Excellent');
    expect(labelFor(84)).toBe('Good');
    expect(labelFor(70)).toBe('Good');
    expect(labelFor(69)).toBe('Fair');
    expect(labelFor(50)).toBe('Fair');
    expect(labelFor(49)).toBe('Needs attention');
  });

  it('aggregates logs; sums sleep capped at 24', () => {
    const { intake, mealCount } = intakeFromLogs([
      { type: 'meal', value: { kcal: 500.4 } },
      { type: 'meal', value: { kcal: 300 } },
      { type: 'water', value: { ml: 250 } },
      { type: 'water', value: { ml: 500 } },
      { type: 'workout', value: { durationMin: 20 } },
      { type: 'sleep', value: { hours: 20 } },
      { type: 'sleep', value: { hours: 6 } },
      { type: 'weight', value: { kg: 70 } },
      { type: 'meal', value: { kcal: 'bad' } },
    ]);
    expect(intake).toEqual({ kcal: 800, waterMl: 750, activeMin: 20, sleepHours: 24 });
    expect(mealCount).toBe(3);
  });
});

describe('streak (PRD-00 §6.5)', () => {
  const set = (...d: string[]) => new Set(d);

  it('counts consecutive days ending today', () => {
    expect(streakAsOf(set('2026-11-27', '2026-11-28', '2026-11-29'), '2026-11-29')).toBe(
      3,
    );
  });

  it('continues when only yesterday has a log', () => {
    expect(streakAsOf(set('2026-11-27', '2026-11-28'), '2026-11-29')).toBe(2);
  });

  it('breaks on a gap', () => {
    expect(streakAsOf(set('2026-11-25', '2026-11-28', '2026-11-29'), '2026-11-29')).toBe(
      2,
    );
    expect(streakAsOf(set('2026-11-26'), '2026-11-29')).toBe(0);
  });

  it('tracks longest and last log date', () => {
    const days = set(
      '2026-11-01',
      '2026-11-02',
      '2026-11-03',
      '2026-11-04',
      '2026-11-28',
    );
    expect(longestRun(days)).toBe(4);
    expect(streakState(days, '2026-11-29', 2)).toEqual({
      current: 1,
      longest: 4,
      lastLogDate: '2026-11-28',
    });
    expect(streakState(set(), '2026-11-29', 9)).toEqual({
      current: 0,
      longest: 9,
      lastLogDate: null,
    });
  });
});

describe('dates (D6)', () => {
  it('23:59 and 00:01 local land on different date keys', () => {
    // 2026-11-29 23:59 KL = 15:59Z; 2026-11-30 00:01 KL = 16:01Z.
    expect(dateKeyFor(new Date('2026-11-29T15:59:00Z'), DEFAULT_TIMEZONE)).toBe(
      '2026-11-29',
    );
    expect(dateKeyFor(new Date('2026-11-29T16:01:00Z'), DEFAULT_TIMEZONE)).toBe(
      '2026-11-30',
    );
  });

  it('respects a non-KL zone', () => {
    const instant = new Date('2026-11-30T03:00:00Z');
    expect(dateKeyFor(instant, 'America/New_York')).toBe('2026-11-29');
    expect(dateKeyFor(instant, 'Asia/Kuala_Lumpur')).toBe('2026-11-30');
  });

  it('detects after-21:00 local', () => {
    expect(isAfterLocalHour(new Date('2026-11-29T13:00:00Z'), DEFAULT_TIMEZONE, 21)).toBe(
      true,
    );
    expect(isAfterLocalHour(new Date('2026-11-29T12:59:00Z'), DEFAULT_TIMEZONE, 21)).toBe(
      false,
    );
  });

  it('validates zones and date keys', () => {
    expect(isValidTimeZone('Asia/Kuala_Lumpur')).toBe(true);
    expect(isValidTimeZone('Not/AZone')).toBe(false);
    expect(isValidTimeZone(42)).toBe(false);
    expect(resolveTimeZone(undefined)).toBe(DEFAULT_TIMEZONE);
    expect(isValidDateKey('2026-02-28')).toBe(true);
    expect(isValidDateKey('2026-02-30')).toBe(false);
    expect(isValidDateKey('2026-2-1')).toBe(false);
    expect(isValidDateKey(5)).toBe(false);
  });

  it('does calendar arithmetic across month and year ends', () => {
    expect(addDays('2026-12-31', 1)).toBe('2027-01-01');
    expect(addDays('2024-03-01', -1)).toBe('2024-02-29');
    expect(daysBetween('2026-11-01', '2026-11-15')).toBe(14);
    expect(() => addDays('nope', 1)).toThrow(RangeError);
  });

  it('computes ISO weeks (Monday start)', () => {
    expect(isoWeekId('2026-11-29')).toBe('2026-W48'); // Sunday
    expect(isoWeekId('2026-11-23')).toBe('2026-W48'); // Monday
    expect(isoWeekId('2021-01-03')).toBe('2020-W53');
    expect(isoWeekId('2024-12-30')).toBe('2025-W01');
    expect(weekDateKeys('2026-W48')).toEqual([
      '2026-11-23',
      '2026-11-24',
      '2026-11-25',
      '2026-11-26',
      '2026-11-27',
      '2026-11-28',
      '2026-11-29',
    ]);
    expect(isValidWeekId('2020-W53')).toBe(true);
    expect(isValidWeekId('2026-W53')).toBe(true); // 2026 starts on a Thursday
    expect(isValidWeekId('2025-W53')).toBe(false);
    expect(isValidWeekId('2026-W00')).toBe(false);
    expect(isValidWeekId('2026W48')).toBe(false);
    expect(isValidWeekId(null)).toBe(false);
    expect(lastCompletedWeekId(new Date('2026-11-30T02:00:00Z'), DEFAULT_TIMEZONE)).toBe(
      '2026-W48',
    );
  });
});
