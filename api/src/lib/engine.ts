/**
 * Orchestration: reads from the store and providers, calls the pure services,
 * writes results. No formulas live here (they are in `services/`).
 *
 * Firestore budget (PRD-03 §6, at most 3 queries per request; single-doc gets
 * are not queries): daily = logs(day) + activity(lookback); weekly = daily
 * range + logs(week) + activity(lookback); goals = daily range + logs(14 d).
 */

import {
  addDays,
  dateKeyFor,
  daysBetween,
  isAfterLocalHour,
  resolveTimeZone,
  weekDateKeys,
} from '../services/dates.js';
import { INSIGHT_CONFIG } from '../services/insightConfig.js';
import type { DaySummary } from '../services/insights.js';
import {
  computeScore,
  intakeFromLogs,
  type ScoreResult,
  type Intake,
} from '../services/score.js';
import {
  STREAK_LOG_TYPES,
  STREAK_LOOKBACK_DAYS,
  streakAsOf,
  streakState,
} from '../services/streak.js';
import type { TargetsInput } from '../services/targets.js';
import {
  ATTRIBUTION,
  describeWeather,
  waterGoalMl,
  type WeatherView,
} from '../services/weather.js';
import { ApiError } from './errors.js';
import { ProviderUnavailableError, type WeatherProvider } from './openWeatherClient.js';
import type {
  DailyDoc,
  LogDoc,
  Profile,
  StoredTargets,
  Store,
  WeatherStamp,
} from './store.js';

export interface EngineDeps {
  store: Store;
  weather: WeatherProvider;
  now: () => Date;
}

/** How far back the app may recompute (log timeline reaches 30 days). */
export const MAX_RECOMPUTE_AGE_DAYS = 365;

export async function requireProfile(store: Store, uid: string): Promise<Profile> {
  const profile = await store.getProfile(uid);
  if (!profile) throw ApiError.profileIncomplete('Complete your profile first.');
  return profile;
}

export function requireTargets(profile: Profile): StoredTargets {
  if (!profile.targets) throw ApiError.profileIncomplete('Set up your targets first.');
  return profile.targets;
}

/** Profile fields the targets/goals engines need, or 409. */
export function requireTargetsInput(profile: Profile): TargetsInput {
  const { sex, age, heightCm, weightKg, activityLevel, goal, weeklyRateKg } = profile;
  if (
    !sex ||
    age === undefined ||
    heightCm === undefined ||
    weightKg === undefined ||
    !activityLevel ||
    !goal
  ) {
    throw ApiError.profileIncomplete('Complete your profile first.');
  }
  return { sex, age, heightCm, weightKg, activityLevel, goal, weeklyRateKg };
}

export function todayFor(profile: Profile, now: Date): { tz: string; today: string } {
  const tz = resolveTimeZone(profile.timezone);
  return { tz, today: dateKeyFor(now, tz) };
}

/** Server-authoritative date check (D6): not in the future, not ancient. */
export function checkDate(date: string, today: string): void {
  const age = daysBetween(date, today);
  if (age < 0)
    throw ApiError.validation('Date is in the future.', [
      { path: 'date', message: 'future date' },
    ]);
  if (age > MAX_RECOMPUTE_AGE_DAYS) {
    throw ApiError.validation('Date is too far in the past.', [
      { path: 'date', message: 'too old' },
    ]);
  }
}

// ---------------------------------------------------------------------------
// Weather (P3)
// ---------------------------------------------------------------------------

export interface WeatherOutcome {
  /** Live or stored-today snapshot; null when nothing is available. */
  view: WeatherView | null;
  stamp: WeatherStamp | null;
  source: 'live' | 'stored' | 'none';
}

/**
 * Today's weather, best effort (WX-05): live → last stored for today → none.
 * Never throws because of the provider.
 */
export async function weatherForToday(
  deps: EngineDeps,
  profile: Profile,
  storedToday: WeatherStamp | undefined,
): Promise<WeatherOutcome> {
  if (profile.location) {
    try {
      const snap = await deps.weather.current(profile.location.lat, profile.location.lon);
      return {
        view: describeWeather(snap),
        stamp: { ...snap, fetchedAt: deps.now() },
        source: 'live',
      };
    } catch (err) {
      if (!(err instanceof ProviderUnavailableError)) throw err;
    }
  }
  if (storedToday) {
    return { view: describeWeather(storedToday), stamp: storedToday, source: 'stored' };
  }
  return { view: null, stamp: null, source: 'none' };
}

export async function weatherToday(
  deps: EngineDeps,
  uid: string,
): Promise<Record<string, unknown>> {
  const profile = await requireProfile(deps.store, uid);
  if (!profile.location) throw ApiError.profileIncomplete('Set your city first.');
  const { today } = todayFor(profile, deps.now());

  // Read the stored snapshot only when the live call fails (saves a read).
  let outcome = await weatherForToday(deps, profile, undefined);
  if (outcome.source === 'live' && outcome.stamp) {
    // Persistent evidence of the P3 integration (PRD-02 §3.2).
    await deps.store.mergeDailyWeather(uid, today, outcome.stamp);
  } else {
    const stored = (await deps.store.getDaily(uid, today))?.weather;
    if (stored)
      outcome = { view: describeWeather(stored), stamp: stored, source: 'stored' };
  }

  const base = { city: profile.location.city, attribution: ATTRIBUTION };
  if (!outcome.view) {
    return {
      ...base,
      available: false,
      hydrationBonusMl: 0,
      tempC: null,
      condition: null,
      tip: null,
    };
  }
  return {
    ...base,
    available: true,
    stale: outcome.source === 'stored',
    tempC: outcome.view.tempC,
    condition: outcome.view.condition,
    hydrationBonusMl: outcome.view.hydrationBonusMl,
    tip: outcome.view.tip,
  };
}

// ---------------------------------------------------------------------------
// Daily score + streak
// ---------------------------------------------------------------------------

export interface DailyResponse extends ScoreResult {
  date: string;
  intake: Intake;
  waterGoalMl: number;
  hydrationBonusMl: number;
  streak: number;
}

const activitySet = (logs: readonly LogDoc[]): Set<string> =>
  new Set(logs.map((l) => l.dateKey));

/** Computes, writes `daily/{date}` and the profile streak, returns the result (API-07). */
export async function recomputeDaily(
  deps: EngineDeps,
  uid: string,
  dateIn?: string,
): Promise<DailyResponse> {
  const profile = await requireProfile(deps.store, uid);
  const targets = requireTargets(profile);
  const { today } = todayFor(profile, deps.now());
  const date = dateIn ?? today;
  checkDate(date, today);

  const [logs, activityLogs, existing] = await Promise.all([
    deps.store.getLogs(uid, date, date),
    deps.store.getLogsByType(
      uid,
      STREAK_LOG_TYPES,
      addDays(date, -STREAK_LOOKBACK_DAYS),
      today,
    ),
    deps.store.getDaily(uid, date),
  ]);

  let weather: WeatherStamp | undefined = existing?.weather;
  if (date === today) {
    const outcome = await weatherForToday(deps, profile, existing?.weather);
    weather = outcome.stamp ?? undefined;
  }
  const bonus = weather ? describeWeather(weather).hydrationBonusMl : 0;
  const goalMl = waterGoalMl(targets.waterTargetMl, bonus);

  const active = activitySet(activityLogs);
  const streak = streakAsOf(active, date);
  const { intake, mealCount } = intakeFromLogs(logs);
  const result = computeScore({
    intake,
    mealCount,
    calorieTarget: targets.calorieTarget,
    waterGoalMl: goalMl,
    streakDays: streak,
  });

  const doc: DailyDoc = {
    date,
    intake,
    waterGoalMl: goalMl,
    ...(weather ? { weather } : {}),
    components: result.components,
    score: result.score,
    label: result.label,
    streak,
    updatedAt: deps.now(),
  };
  await Promise.all([
    deps.store.setDaily(uid, date, doc),
    deps.store.updateProfile(uid, {
      streak: streakState(active, today, profile.streak?.longest ?? 0),
    }),
  ]);

  return {
    date,
    intake,
    waterGoalMl: goalMl,
    hydrationBonusMl: bonus,
    ...result,
    streak,
  };
}

// ---------------------------------------------------------------------------
// Week aggregation (insights + goals)
// ---------------------------------------------------------------------------

export function weekIsStarted(week: string, today: string): boolean {
  return weekDateKeys(week)[0]! <= today;
}

/**
 * Builds the seven day summaries from logs (always fresh) and daily docs (for
 * each day's weather-adjusted water goal). Missing days are computed on the
 * fly; nothing is written per day. `activeDays` enables per-day scores.
 */
export function summariseWeek(input: {
  week: string;
  tz: string;
  targets: StoredTargets;
  logs: readonly LogDoc[];
  dailies: readonly DailyDoc[];
  activeDays?: ReadonlySet<string>;
}): DaySummary[] {
  const byDate = new Map(input.dailies.map((d) => [d.date, d]));
  return weekDateKeys(input.week).map((date) => {
    const dayLogs = input.logs.filter((l) => l.dateKey === date);
    const { intake, mealCount } = intakeFromLogs(dayLogs);
    const goalMl = byDate.get(date)?.waterGoalMl ?? input.targets.waterTargetMl;
    const score = computeScore({
      intake,
      mealCount,
      calorieTarget: input.targets.calorieTarget,
      waterGoalMl: goalMl,
      streakDays: input.activeDays ? streakAsOf(input.activeDays, date) : 0,
    });
    const kcalLate = dayLogs
      .filter(
        (l) =>
          l.type === 'meal' &&
          isAfterLocalHour(l.loggedAt, input.tz, INSIGHT_CONFIG.lateHour),
      )
      .reduce((s, l) => s + (typeof l.value.kcal === 'number' ? l.value.kcal : 0), 0);
    const logged = dayLogs.length > 0;
    return {
      date,
      logged,
      score: logged && input.activeDays ? score.score : null,
      calorieComponent: score.components.calories,
      kcal: intake.kcal,
      kcalLate,
      calorieTarget: input.targets.calorieTarget,
      waterMl: intake.waterMl,
      waterGoalMl: goalMl,
      hasWaterLog: dayLogs.some((l) => l.type === 'water'),
      sleepHours: intake.sleepHours,
      hasSleepLog: dayLogs.some((l) => l.type === 'sleep'),
      activeMin: intake.activeMin,
    };
  });
}
