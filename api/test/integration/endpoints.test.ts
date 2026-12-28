import request from 'supertest';
import { beforeEach, describe, expect, it } from 'vitest';

import { DISCLAIMER } from '../../src/lib/errors.js';
import type { Profile } from '../../src/lib/store.js';
import { addDays } from '../../src/services/dates.js';
import {
  TEST_UID,
  authHeader,
  createTestContext,
  type TestContext,
} from '../support/harness.js';

const TODAY = '2026-11-29'; // harness clock: 12:00 Kuala Lumpur

const T1 = {
  sex: 'male',
  age: 25,
  heightCm: 175,
  weightKg: 70,
  activityLevel: 'moderate',
  goal: 'maintain',
} as const;
const T2 = { ...T1, goal: 'lose', weeklyRateKg: 0.5 } as const;
const T3 = {
  sex: 'female',
  age: 30,
  heightCm: 160,
  weightKg: 60,
  activityLevel: 'sedentary',
  goal: 'lose',
  weeklyRateKg: 0.5,
} as const;

function seedProfile(ctx: TestContext, extra: Partial<Profile> = {}): void {
  ctx.store.profiles.set(TEST_UID, {
    ...T2,
    timezone: 'Asia/Kuala_Lumpur',
    targets: {
      bmr: 1674,
      tdee: 2594,
      calorieTarget: 2044,
      floorApplied: false,
      macros: { proteinG: 153, carbsG: 204, fatG: 68 },
      waterTargetMl: 2450,
      updatedAt: new Date(),
    },
    location: { city: 'Petaling Jaya', country: 'MY', lat: 3.1073, lon: 101.6067 },
    ...extra,
  });
}

/** KL local time on a date → the UTC instant. */
const kl = (date: string, hhmm = '12:00') => new Date(`${date}T${hhmm}:00+08:00`);

function seedS1Day(ctx: TestContext): void {
  ctx.store.addLog(TEST_UID, {
    type: 'meal',
    dateKey: TODAY,
    loggedAt: kl(TODAY),
    value: { kcal: 2044 },
  });
  ctx.store.addLog(TEST_UID, {
    type: 'water',
    dateKey: TODAY,
    loggedAt: kl(TODAY),
    value: { ml: 1960 },
  });
  ctx.store.addLog(TEST_UID, {
    type: 'workout',
    dateKey: TODAY,
    loggedAt: kl(TODAY),
    value: { durationMin: 30 },
  });
  ctx.store.addLog(TEST_UID, {
    type: 'sleep',
    dateKey: TODAY,
    loggedAt: kl(TODAY),
    value: { hours: 8 },
  });
  for (let i = 1; i <= 6; i += 1) {
    const d = addDays(TODAY, -i);
    ctx.store.addLog(TEST_UID, {
      type: 'water',
      dateKey: d,
      loggedAt: kl(d),
      value: { ml: 250 },
    });
  }
}

let ctx: TestContext;
beforeEach(() => {
  ctx = createTestContext();
});

const post = (path: string, body?: object) => {
  const r = request(ctx.app).post(path).set(authHeader);
  return body ? r.send(body) : r;
};
const get = (path: string) => request(ctx.app).get(path).set(authHeader);

describe('POST /api/targets (API-04)', () => {
  it('T1 matches the vector, stores targets and carries the disclaimer (SAF-04)', async () => {
    const res = await post('/api/targets', T1);
    expect(res.status).toBe(200);
    expect(res.body).toMatchObject({
      bmr: 1674,
      tdee: 2594,
      calorieTarget: 2594,
      floorApplied: false,
      macros: { proteinG: 130, carbsG: 324, fatG: 86 },
      waterTargetMl: 2450,
      bmi: 22.9,
      disclaimer: DISCLAIMER,
    });
    expect(res.body.floorNote).toBeUndefined();
    expect(ctx.store.profiles.get(TEST_UID)?.targets?.calorieTarget).toBe(2594);
  });

  it('T2 lose 0.5', async () => {
    const res = await post('/api/targets', T2);
    expect(res.body).toMatchObject({
      calorieTarget: 2044,
      macros: { proteinG: 153, carbsG: 204, fatG: 68 },
    });
  });

  it('T3 applies the floor with a note (SAF-01)', async () => {
    const res = await post('/api/targets', T3);
    expect(res.body).toMatchObject({
      bmr: 1289,
      tdee: 1547,
      calorieTarget: 1200,
      floorApplied: true,
      macros: { proteinG: 90, carbsG: 120, fatG: 40 },
      waterTargetMl: 2100,
      floorNote: 'Your calorie target was raised to the minimum safe level.',
    });
  });

  it('SAF-02 rejects weekly rate 1.2 with 400 (not clamped)', async () => {
    const res = await post('/api/targets', { ...T2, weeklyRateKg: 1.2 });
    expect(res.status).toBe(400);
    expect(res.body.error.code).toBe('VALIDATION_ERROR');
    expect(ctx.store.profiles.get(TEST_UID)).toBeUndefined();
  });

  it('SAF-05 rejects age 16 and 81', async () => {
    expect((await post('/api/targets', { ...T1, age: 16 })).status).toBe(400);
    expect((await post('/api/targets', { ...T1, age: 81 })).status).toBe(400);
  });

  it('SAF-03 BMI < 18.5 with lose → maintain targets', async () => {
    const res = await post('/api/targets', { ...T2, weightKg: 50, heightCm: 175 });
    expect(res.status).toBe(200);
    expect(res.body).toMatchObject({
      goal: 'maintain',
      calorieTarget: 2284,
      flags: ['LOW_BMI'],
    });
    expect(res.body.lowBmiNote).toBeDefined();
  });

  it('rejects out-of-range fields and unknown enums', async () => {
    for (const bad of [
      { ...T1, heightCm: 119 },
      { ...T1, weightKg: 251 },
      { ...T1, sex: 'x' },
      { ...T1, activityLevel: 'couch' },
      { ...T1, age: 25.5 },
    ]) {
      expect((await post('/api/targets', bad)).status).toBe(400);
    }
  });

  it('D7: applies a stored suggestion with the floor re-checked', async () => {
    ctx.store.weekly.set(
      TEST_UID,
      new Map([
        [
          '2026-W47',
          {
            suggestion: {
              goal: 'lose',
              calorieTarget: 1944,
              waterTargetMl: 2000,
              rationale: [],
              flags: [],
            },
          },
        ],
      ]),
    );
    const res = await post('/api/targets', { ...T2, applySuggestionWeek: '2026-W47' });
    expect(res.body).toMatchObject({
      calorieTarget: 1944,
      waterTargetMl: 2000,
      macros: { proteinG: 146, carbsG: 194, fatG: 65 },
    });
    const missing = await post('/api/targets', {
      ...T2,
      applySuggestionWeek: '2026-W40',
    });
    expect(missing.status).toBe(404);
  });
});

describe('PUT /api/location (API-05)', () => {
  it('geocodes and stores the city', async () => {
    const res = await request(ctx.app)
      .put('/api/location')
      .set(authHeader)
      .send({ city: 'Petaling Jaya' });
    expect(res.status).toBe(200);
    expect(res.body).toEqual({
      city: 'Petaling Jaya',
      country: 'MY',
      lat: 3.1073,
      lon: 101.6067,
    });
    expect(ctx.store.profiles.get(TEST_UID)?.location?.city).toBe('Petaling Jaya');
  });

  it('404 CITY_NOT_FOUND for an unknown city', async () => {
    const res = await request(ctx.app)
      .put('/api/location')
      .set(authHeader)
      .send({ city: 'Atlantis' });
    expect(res.status).toBe(404);
    expect(res.body.error.code).toBe('CITY_NOT_FOUND');
  });

  it('503 when the provider is down; 400 for a 1-char city', async () => {
    ctx.weather.down = true;
    const down = await request(ctx.app)
      .put('/api/location')
      .set(authHeader)
      .send({ city: 'Kuala Lumpur' });
    expect(down.status).toBe(503);
    expect(down.body.error.code).toBe('PROVIDER_UNAVAILABLE');
    const short = await request(ctx.app)
      .put('/api/location')
      .set(authHeader)
      .send({ city: 'K' });
    expect(short.status).toBe(400);
  });
});

describe('GET /api/weather/today (API-06, WX-*)', () => {
  it('409 without a location', async () => {
    seedProfile(ctx, { location: undefined });
    const res = await get('/api/weather/today');
    expect(res.status).toBe(409);
    expect(res.body.error.code).toBe('PROFILE_INCOMPLETE');
  });

  it('returns weather, tip, bonus and attribution; stores the snapshot', async () => {
    seedProfile(ctx);
    ctx.weather.snapshot = { tempC: 33.4, condition: 'Clouds' };
    const res = await get('/api/weather/today');
    expect(res.status).toBe(200);
    expect(res.body).toMatchObject({
      city: 'Petaling Jaya',
      tempC: 33.4,
      condition: 'Clouds',
      hydrationBonusMl: 250,
      tip: 'Warm today. Take water with you.',
      attribution: 'Weather data by OpenWeather',
      available: true,
    });
    expect(ctx.store.daily.get(TEST_UID)?.get(TODAY)?.weather?.tempC).toBe(33.4);
  });

  it('provider down, nothing stored → 200 available:false, bonus 0 (never 5xx)', async () => {
    seedProfile(ctx);
    ctx.weather.down = true;
    const res = await get('/api/weather/today');
    expect(res.status).toBe(200);
    expect(res.body).toMatchObject({
      available: false,
      hydrationBonusMl: 0,
      attribution: 'Weather data by OpenWeather',
    });
  });

  it('provider down → falls back to the last stored weather for today', async () => {
    seedProfile(ctx);
    ctx.weather.snapshot = { tempC: 35, condition: 'Clear' };
    await get('/api/weather/today');
    ctx.weather.down = true;
    const res = await get('/api/weather/today');
    expect(res.body).toMatchObject({
      available: true,
      stale: true,
      tempC: 35,
      hydrationBonusMl: 500,
    });
  });
});

describe('daily score (API-07)', () => {
  it('S1 from real logs → 96 Excellent; writes daily and streak', async () => {
    seedProfile(ctx);
    seedS1Day(ctx);
    const res = await get('/api/score/daily');
    expect(res.status).toBe(200);
    expect(res.body).toMatchObject({
      date: TODAY,
      intake: { kcal: 2044, waterMl: 1960, activeMin: 30, sleepHours: 8 },
      waterGoalMl: 2450,
      components: { calories: 100, water: 80, exercise: 100, sleep: 100, streak: 100 },
      streak: 7,
      score: 96,
      label: 'Excellent',
    });
    expect(ctx.store.daily.get(TEST_UID)?.get(TODAY)?.score).toBe(96);
    expect(ctx.store.profiles.get(TEST_UID)?.streak).toEqual({
      current: 7,
      longest: 7,
      lastLogDate: TODAY,
    });
  });

  it('S4 heat bonus raises the goal to 2700 → 95', async () => {
    seedProfile(ctx);
    seedS1Day(ctx);
    ctx.weather.snapshot = { tempC: 34, condition: 'Clear' };
    const res = await post('/api/daily/recompute', { date: TODAY });
    expect(res.body).toMatchObject({
      waterGoalMl: 2700,
      hydrationBonusMl: 250,
      score: 95,
    });
    expect(res.body.components.water).toBe(72.59);
  });

  it('weather provider down → score still returns with bonus 0', async () => {
    seedProfile(ctx);
    seedS1Day(ctx);
    ctx.weather.down = true;
    const res = await post('/api/daily/recompute');
    expect(res.status).toBe(200);
    expect(res.body).toMatchObject({ hydrationBonusMl: 0, waterGoalMl: 2450, score: 96 });
  });

  it('a past date uses that day only and does not call the provider', async () => {
    seedProfile(ctx);
    seedS1Day(ctx);
    const res = await post('/api/daily/recompute', { date: '2026-11-28' });
    expect(res.body).toMatchObject({
      date: '2026-11-28',
      intake: { waterMl: 250, kcal: 0 },
      streak: 6,
    });
    expect(ctx.weather.currentCalls).toBe(0);
  });

  it('409 without targets; 400 for a future or malformed date', async () => {
    expect((await post('/api/daily/recompute')).status).toBe(409);
    seedProfile(ctx);
    expect((await post('/api/daily/recompute', { date: '2026-11-30' })).status).toBe(400);
    expect((await get('/api/score/daily?date=2026-13-01')).status).toBe(400);
  });

  it('uses the profile time zone for "today" (D6)', async () => {
    seedProfile(ctx, { timezone: 'America/New_York' });
    // 04:00Z on the 29th is still the 28th in New York.
    const res = await post('/api/daily/recompute');
    expect(res.body.date).toBe('2026-11-28');
  });

  it('uses at most 3 queries', async () => {
    seedProfile(ctx);
    seedS1Day(ctx);
    ctx.store.queries = 0;
    await post('/api/daily/recompute');
    expect(ctx.store.queries).toBeLessThanOrEqual(3);
  });
});

describe('POST /api/workout/burn (API-08)', () => {
  it('B1 with explicit weight', async () => {
    const res = await post('/api/workout/burn', {
      activity: 'jogging',
      durationMin: 30,
      weightKg: 70,
    });
    expect(res.body).toEqual({
      activity: 'jogging',
      met: 7,
      durationMin: 30,
      kcalBurned: 245,
    });
  });

  it('B2 defaults the weight to the profile', async () => {
    seedProfile(ctx, { weightKg: 60 });
    const res = await post('/api/workout/burn', { activity: 'yoga', durationMin: 60 });
    expect(res.body.kcalBurned).toBe(150);
  });

  it('400 for unknown activity or bad duration; 409 without any weight', async () => {
    expect(
      (
        await post('/api/workout/burn', {
          activity: 'skydiving',
          durationMin: 30,
          weightKg: 70,
        })
      ).status,
    ).toBe(400);
    expect(
      (
        await post('/api/workout/burn', {
          activity: 'yoga',
          durationMin: 0,
          weightKg: 70,
        })
      ).status,
    ).toBe(400);
    expect(
      (
        await post('/api/workout/burn', {
          activity: 'yoga',
          durationMin: 601,
          weightKg: 70,
        })
      ).status,
    ).toBe(400);
    expect(
      (await post('/api/workout/burn', { activity: 'yoga', durationMin: 30 })).status,
    ).toBe(409);
  });
});

describe('weekly insights and goals (API-09, API-10)', () => {
  const WEEK = '2026-W47'; // 2026-11-16 … 2026-11-22, the last completed week

  function seedWeek(waterMl: number, kcal = 2044): void {
    for (let i = 0; i < 7; i += 1) {
      const d = addDays('2026-11-16', i);
      ctx.store.addLog(TEST_UID, {
        type: 'meal',
        dateKey: d,
        loggedAt: kl(d),
        value: { kcal },
      });
      ctx.store.addLog(TEST_UID, {
        type: 'water',
        dateKey: d,
        loggedAt: kl(d),
        value: { ml: waterMl },
      });
      ctx.store.addLog(TEST_UID, {
        type: 'workout',
        dateKey: d,
        loggedAt: kl(d),
        value: { durationMin: 30 },
      });
    }
  }

  it('defaults to the last completed week, writes weekly, has the disclaimer', async () => {
    seedProfile(ctx);
    seedWeek(2450);
    const res = await get('/api/insights/weekly');
    expect(res.status).toBe(200);
    expect(res.body).toMatchObject({ week: WEEK, daysLogged: 7, disclaimer: DISCLAIMER });
    expect(res.body.trend).toHaveLength(7);
    expect(res.body.insights).toEqual([]);
    expect(ctx.store.weekly.get(TEST_UID)?.get(WEEK)?.avgScore).toBe(res.body.avgScore);
  });

  it('flags low logging', async () => {
    seedProfile(ctx);
    const res = await get(`/api/insights/weekly?week=${WEEK}`);
    expect(res.body.insights.map((i: { id: string }) => i.id)).toEqual([
      'INS-LOW-LOGGING',
    ]);
    expect(res.body.avgScore).toBeNull();
  });

  it('flags late calories using the profile time zone', async () => {
    seedProfile(ctx);
    for (let i = 0; i < 4; i += 1) {
      const d = addDays('2026-11-16', i);
      ctx.store.addLog(TEST_UID, {
        type: 'meal',
        dateKey: d,
        loggedAt: kl(d, '21:30'),
        value: { kcal: 1000 },
      });
      ctx.store.addLog(TEST_UID, {
        type: 'meal',
        dateKey: d,
        loggedAt: kl(d, '12:00'),
        value: { kcal: 1044 },
      });
    }
    const res = await get(`/api/insights/weekly?week=${WEEK}`);
    expect(res.body.insights.map((i: { id: string }) => i.id)).toContain('INS-LATE-CAL');
  });

  it('400 for a future or malformed week; 409 without targets', async () => {
    expect((await get('/api/insights/weekly')).status).toBe(409);
    seedProfile(ctx);
    expect((await get('/api/insights/weekly?week=2026-W50')).status).toBe(400);
    expect((await get('/api/insights/weekly?week=2026-48')).status).toBe(400);
  });

  it('suggests goals, stores the suggestion and keeps the report', async () => {
    seedProfile(ctx);
    seedWeek(1200);
    for (const [d, kg] of [
      ['2026-11-10', 70],
      ['2026-11-15', 70],
      ['2026-11-20', 70],
    ] as const) {
      ctx.store.addLog(TEST_UID, {
        type: 'weight',
        dateKey: d,
        loggedAt: kl(d),
        value: { kg },
      });
    }
    await get(`/api/insights/weekly?week=${WEEK}`);
    ctx.store.queries = 0;
    const res = await post('/api/goals/suggest', { week: WEEK });
    expect(res.status).toBe(200);
    expect(res.body).toMatchObject({
      week: WEEK,
      goal: 'lose',
      calorieTarget: 1944,
      waterTargetMl: 1450,
      adherence: 1,
      weightSlopeKgPerWeek: 0,
      disclaimer: DISCLAIMER,
    });
    expect(ctx.store.queries).toBeLessThanOrEqual(3);
    const weekly = ctx.store.weekly.get(TEST_UID)?.get(WEEK);
    expect(weekly?.suggestion?.calorieTarget).toBe(1944);
    expect(weekly?.daysLogged).toBe(7);
  });

  it('SAF-03 through the endpoint: BMI < 18.5 never suggests a deficit', async () => {
    seedProfile(ctx, { weightKg: 50, heightCm: 175 });
    seedWeek(2450);
    const res = await post('/api/goals/suggest');
    expect(res.body).toMatchObject({ goal: 'maintain', flags: ['LOW_BMI'] });
    expect(res.body.calorieTarget).toBeGreaterThanOrEqual(2044);
  });
});

describe('POST /api/jobs/daily-reminder (API-11)', () => {
  const SECRET = { 'x-cron-secret': 'test-cron-secret' };
  const job = () => request(ctx.app).post('/api/jobs/daily-reminder').set(SECRET);

  beforeEach(() => {
    ctx.clock.now = kl(TODAY, '21:05');
    seedProfile(ctx, {
      reminderEnabled: true,
      reminderTime: '21:00',
      fcmTokens: ['tok-a'],
    });
  });

  it('403 without or with a wrong secret', async () => {
    expect((await request(ctx.app).post('/api/jobs/daily-reminder')).status).toBe(403);
    const wrong = await request(ctx.app)
      .post('/api/jobs/daily-reminder')
      .set('x-cron-secret', 'nope');
    expect(wrong.status).toBe(403);
    expect(wrong.body.error.code).toBe('FORBIDDEN');
  });

  it('sends one reminder to a user with no log, never twice a day', async () => {
    expect((await job()).body).toEqual({ checked: 1, sent: 1 });
    expect(ctx.messenger.sent).toEqual([['tok-a']]);
    expect(ctx.store.profiles.get(TEST_UID)?.lastReminderDate).toBe(TODAY);
    ctx.clock.now = kl(TODAY, '21:10');
    expect((await job()).body).toEqual({ checked: 1, sent: 0 });
  });

  it('skips a user who logged water today', async () => {
    ctx.store.addLog(TEST_UID, {
      type: 'water',
      dateKey: TODAY,
      loggedAt: kl(TODAY),
      value: { ml: 250 },
    });
    expect((await job()).body.sent).toBe(0);
  });

  it('only fires in the 15-minute window and never in quiet hours', async () => {
    ctx.clock.now = kl(TODAY, '21:15');
    expect((await job()).body.sent).toBe(0);
    seedProfile(ctx, {
      reminderEnabled: true,
      reminderTime: '23:30',
      fcmTokens: ['tok-a'],
    });
    ctx.clock.now = kl(TODAY, '23:35');
    expect((await job()).body.sent).toBe(0);
  });

  it('removes unregistered tokens', async () => {
    seedProfile(ctx, {
      reminderEnabled: true,
      reminderTime: '21:00',
      fcmTokens: ['tok-a', 'tok-dead'],
    });
    ctx.messenger.invalid = ['tok-dead'];
    await job();
    expect(ctx.store.profiles.get(TEST_UID)?.fcmTokens).toEqual(['tok-a']);
  });
});

describe('user isolation', () => {
  it('a token for user A only ever reads user A', async () => {
    ctx.store.profiles.set('user-b', { ...T1, targets: { calorieTarget: 1 } as never });
    const res = await post('/api/daily/recompute');
    expect(res.status).toBe(409); // A has no profile; B's data is never used
  });
});
