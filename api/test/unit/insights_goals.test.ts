import { describe, expect, it } from 'vitest';

import { weekDateKeys } from '../../src/services/dates.js';
import {
  adherence,
  suggestGoals,
  suggestWater,
  weightSlopeKgPerWeek,
  type WeightPoint,
} from '../../src/services/goals.js';
import {
  buildWeeklyReport,
  computeInsights,
  type DaySummary,
} from '../../src/services/insights.js';
import type { TargetsInput } from '../../src/services/targets.js';

const WEEK = '2026-W48';
const DATES = weekDateKeys(WEEK);

function day(i: number, over: Partial<DaySummary> = {}): DaySummary {
  return {
    date: DATES[i]!,
    logged: true,
    score: 80,
    calorieComponent: 100,
    kcal: 2000,
    kcalLate: 0,
    calorieTarget: 2044,
    waterMl: 2450,
    waterGoalMl: 2450,
    hasWaterLog: true,
    sleepHours: 8,
    hasSleepLog: true,
    activeMin: 30,
    ...over,
  };
}

const goodWeek = (): DaySummary[] => DATES.map((_, i) => day(i));
const ids = (days: DaySummary[]) => computeInsights(days).map((i) => i.id);

describe('weekly insights (PRD-03 §4.7)', () => {
  it('a good week has nothing to flag', () => {
    expect(computeInsights(goodWeek())).toEqual([]);
  });

  it('fewer than 4 logged days → only LOW_LOGGING', () => {
    const days = goodWeek().map((d, i) =>
      i < 4 ? { ...d, logged: false, score: null } : d,
    );
    expect(ids(days)).toEqual(['INS-LOW-LOGGING']);
  });

  it('weekend water gap ≥ 20 points', () => {
    const days = goodWeek();
    days[5] = { ...days[5]!, waterMl: 1225 }; // 50 %
    days[6] = { ...days[6]!, waterMl: 1960 }; // 80 % → mean 65, gap 35
    expect(ids(days)).toContain('INS-WATER-WEEKEND');
    days[5] = { ...days[5]!, waterMl: 2205 }; // 90 % → mean 85, gap 15
    expect(ids(days)).not.toContain('INS-WATER-WEEKEND');
  });

  it('late calories on ≥ 3 days', () => {
    const days = goodWeek().map((d, i) => (i < 3 ? { ...d, kcalLate: 600 } : d));
    expect(ids(days)).toContain('INS-LATE-CAL');
    days[2] = { ...days[2]!, kcalLate: 500 }; // 25 %
    expect(ids(days)).not.toContain('INS-LATE-CAL');
  });

  it('over target on ≥ 3 days and short sleep on ≥ 3 days', () => {
    const days = goodWeek().map((d, i) =>
      i < 3 ? { ...d, kcal: 2300, sleepHours: 6 } : d,
    );
    expect(ids(days)).toEqual(['INS-CAL-OVER', 'INS-SLEEP-LOW']);
  });

  it('days without a sleep log do not count as short sleep', () => {
    const days = goodWeek().map((d) => ({ ...d, sleepHours: 0, hasSleepLog: false }));
    expect(ids(days)).not.toContain('INS-SLEEP-LOW');
  });

  it('low exercise is info, ordered after warns, max 4', () => {
    const days = goodWeek().map((d, i) =>
      i < 3
        ? { ...d, kcal: 2300, kcalLate: 1000, sleepHours: 5, activeMin: 0 }
        : { ...d, activeMin: 0 },
    );
    days[5] = { ...days[5]!, waterMl: 0 };
    days[6] = { ...days[6]!, waterMl: 0 };
    const out = computeInsights(days);
    expect(out).toHaveLength(4);
    expect(out.map((i) => i.severity)).toEqual(['warn', 'warn', 'warn', 'warn']);
    expect(out.map((i) => i.id)).not.toContain('INS-EXERCISE-LOW');

    const onlyInfo = goodWeek().map((d) => ({ ...d, activeMin: 10 }));
    expect(computeInsights(onlyInfo)).toEqual([
      expect.objectContaining({ id: 'INS-EXERCISE-LOW', severity: 'info' }),
    ]);
  });

  it('builds the weekly report', () => {
    const days: DaySummary[] = goodWeek().map((d, i) => ({ ...d, score: 60 + i * 5 }));
    days[6] = { ...days[6]!, logged: false, score: null };
    const r = buildWeeklyReport(WEEK, days);
    expect(r.daysLogged).toBe(6);
    expect(r.avgScore).toBe(73); // (60+65+…+85)/6 = 72.5 → 73
    expect(r.bestDay).toEqual({ date: DATES[5], score: 85 });
    expect(r.worstDay).toEqual({ date: DATES[0], score: 60 });
    expect(r.trend).toHaveLength(7);
    expect(r.trend[6]).toEqual({ date: DATES[6], score: null });
  });

  it('an empty week has no averages', () => {
    const r = buildWeeklyReport(
      WEEK,
      goodWeek().map((d) => ({ ...d, logged: false, score: null })),
    );
    expect(r).toMatchObject({
      avgScore: null,
      daysLogged: 0,
      bestDay: null,
      worstDay: null,
    });
  });
});

const profile: TargetsInput = {
  sex: 'male',
  age: 25,
  heightCm: 175,
  weightKg: 70,
  activityLevel: 'moderate',
  goal: 'lose',
  weeklyRateKg: 0.5,
};

const weights = (...kgs: number[]): WeightPoint[] =>
  kgs.map((kg, i) => ({ date: `2026-11-${String(16 + i * 2).padStart(2, '0')}`, kg }));

describe('goal suggestion (PRD-03 §4.8)', () => {
  it('adherence counts days with calorie component ≥ 80 over 7', () => {
    const days = goodWeek().map((d, i) => (i < 3 ? { ...d, calorieComponent: 79 } : d));
    expect(adherence(days)).toBeCloseTo(4 / 7);
  });

  it('slope is null with fewer than 3 distinct days', () => {
    expect(weightSlopeKgPerWeek(weights(70, 69.8))).toBeNull();
    expect(
      weightSlopeKgPerWeek([
        { date: '2026-11-20', kg: 70 },
        { date: '2026-11-20', kg: 70.2 },
        { date: '2026-11-22', kg: 69.9 },
      ]),
    ).toBeNull();
  });

  it('slope is kg/week by least squares', () => {
    // −0.2 kg every 2 days → −0.7 kg/week
    expect(weightSlopeKgPerWeek(weights(70, 69.8, 69.6, 69.4))).toBeCloseTo(-0.7, 6);
  });

  const suggest = (over: Partial<Parameters<typeof suggestGoals>[0]> = {}) =>
    suggestGoals({
      week: WEEK,
      profile,
      currentCalorieTarget: 2044,
      currentWaterTargetMl: 2450,
      weightLogs: weights(70, 69.98, 69.96, 69.94),
      days: goodWeek(),
      ...over,
    });

  it('lose + adherent + stalled → −100', () => {
    const s = suggest();
    expect(s.calorieTarget).toBe(1944);
    expect(s.goal).toBe('lose');
    expect(s.adherence).toBe(1);
    expect(s.flags).toEqual([]);
  });

  it('lose + progressing normally → no change', () => {
    expect(suggest({ weightLogs: weights(70, 69.8, 69.6, 69.4) }).calorieTarget).toBe(
      2044,
    );
  });

  it('lose too fast → +150 even with low adherence', () => {
    const days = goodWeek().map((d) => ({ ...d, calorieComponent: 0 }));
    const s = suggest({ days, weightLogs: weights(70, 69.6, 69.2, 68.8) });
    expect(s.calorieTarget).toBe(2194);
    expect(s.flags).toContain('FAST_CHANGE');
  });

  it('gain rows', () => {
    const gain = { ...profile, goal: 'gain' as const };
    expect(suggest({ profile: gain, currentCalorieTarget: 3144 }).calorieTarget).toBe(
      3244,
    );
    expect(
      suggest({
        profile: gain,
        currentCalorieTarget: 3144,
        weightLogs: weights(70, 70.4, 70.8, 71.2),
      }).calorieTarget,
    ).toBe(2994);
  });

  it('maintain rows', () => {
    const m = { ...profile, goal: 'maintain' as const };
    expect(
      suggest({ profile: m, weightLogs: weights(70, 70.2, 70.4, 70.6) }).calorieTarget,
    ).toBe(1944);
    expect(
      suggest({ profile: m, weightLogs: weights(70, 69.8, 69.6, 69.4) }).calorieTarget,
    ).toBe(2144);
    expect(suggest({ profile: m }).calorieTarget).toBe(2044);
  });

  it('low adherence or no slope → 0 with a logging rationale', () => {
    const low = suggest({
      days: goodWeek().map((d, i) => (i < 4 ? { ...d, calorieComponent: 50 } : d)),
    });
    expect(low.calorieTarget).toBe(2044);
    expect(low.flags).toEqual(['LOW_ADHERENCE']);
    const none = suggest({ weightLogs: [] });
    expect(none.calorieTarget).toBe(2044);
    expect(none.weightSlopeKgPerWeek).toBeNull();
    expect(none.flags).toEqual(['NO_WEIGHT_TREND']);
  });

  it('never goes below the floor (SAF-01)', () => {
    const female: TargetsInput = { ...profile, sex: 'female' };
    const s = suggest({ profile: female, currentCalorieTarget: 1200 });
    expect(s.calorieTarget).toBe(1200);
    expect(s.flags).toContain('FLOOR_APPLIED');
  });

  it('SAF-03 BMI < 18.5 and lose → maintain, no deficit', () => {
    const thin: TargetsInput = { ...profile, weightKg: 50, heightCm: 175 };
    const s = suggest({ profile: thin, currentCalorieTarget: 1700 });
    expect(s.goal).toBe('maintain');
    expect(s.flags).toEqual(['LOW_BMI']);
    // Maintenance TDEE for 50 kg, 175 cm, 25 y male, moderate: 1474 × 1.55 = 2284.
    expect(s.calorieTarget).toBe(2284);
  });

  it('water steps up when under 70 %, otherwise keeps the full target', () => {
    const days = goodWeek().map((d) => ({ ...d, waterMl: 1200 }));
    expect(suggestWater(days, 2450).waterTargetMl).toBe(1450);
    expect(suggestWater(goodWeek(), 2450).waterTargetMl).toBe(2450);
    const none = goodWeek().map((d) => ({ ...d, hasWaterLog: false }));
    expect(suggestWater(none, 2450).waterTargetMl).toBe(2450);
    const nearly = goodWeek().map((d) => ({ ...d, waterMl: 1700 })); // 69 %
    expect(suggestWater(nearly, 2450).waterTargetMl).toBe(1950);
  });
});
