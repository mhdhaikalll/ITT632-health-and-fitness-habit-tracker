/**
 * Route handlers (PRD-03 §4). Thin: validate → engine/services → respond.
 * Keyed by `METHOD path` exactly as in [ROUTE_TABLE].
 */
import { createHash, timingSafeEqual } from 'node:crypto';

import type { Request, RequestHandler } from 'express';

import type { Env } from '../config.js';
import {
  recomputeDaily,
  requireProfile,
  requireTargets,
  requireTargetsInput,
  summariseWeek,
  todayFor,
  weatherToday,
  weekIsStarted,
  type EngineDeps,
} from '../lib/engine.js';
import { ApiError } from '../lib/errors.js';
import type { Messenger } from '../lib/fcm.js';
import type { Logger } from '../lib/logger.js';
import { ProviderUnavailableError } from '../lib/openWeatherClient.js';
import { validate } from '../middleware/validate.js';
import {
  burnBodySchema,
  dateBodySchema,
  dateQuerySchema,
  locationBodySchema,
  targetsBodySchema,
  weekBodySchema,
  weekQuerySchema,
  type TargetsBody,
} from '../schemas/index.js';
import { computeBurn, type Activity } from '../services/burn.js';
import {
  addDays,
  dateKeyFor,
  lastCompletedWeekId,
  localMinutesOfDay,
  resolveTimeZone,
  weekDateKeys,
} from '../services/dates.js';
import { suggestGoals } from '../services/goals.js';
import { buildWeeklyReport } from '../services/insights.js';
import { isReminderDue } from '../services/reminders.js';
import { STREAK_LOG_TYPES, STREAK_LOOKBACK_DAYS } from '../services/streak.js';
import {
  FLOOR_NOTE,
  LOW_BMI_NOTE,
  computeSafeTargets,
  computeTargets,
  targetsFromSuggestion,
} from '../services/targets.js';
import { withDisclaimer } from './health.js';

export interface HandlerDeps extends EngineDeps {
  env: Env;
  messenger: Messenger;
  logger: Logger;
}

export type HandlerMap = Record<string, RequestHandler[]>;

/** Set by the auth middleware; protected handlers only run after it. */
const uidOf = (req: Request): string => {
  if (!req.uid) throw ApiError.authInvalid();
  return req.uid;
};

function resolveWeek(
  requested: string | undefined,
  now: Date,
  tz: string,
  today: string,
): string {
  const week = requested ?? lastCompletedWeekId(now, tz);
  if (!weekIsStarted(week, today)) {
    throw ApiError.validation('That week has not started yet.', [
      { path: 'week', message: 'future week' },
    ]);
  }
  return week;
}

/** Constant-time secret check that does not leak length. */
export function secretMatches(
  provided: string | undefined,
  expected: string | undefined,
): boolean {
  if (!provided || !expected) return false;
  const a = createHash('sha256').update(provided).digest();
  const b = createHash('sha256').update(expected).digest();
  return timingSafeEqual(a, b);
}

export function createHandlers(deps: HandlerDeps): HandlerMap {
  const { store, weather } = deps;

  return {
    // 4.2 Targets (API-04, SAF-01/02/03/05)
    'POST /api/targets': [
      validate(targetsBodySchema),
      async (req, res) => {
        const uid = uidOf(req);
        const body = req.body as TargetsBody;
        let targets = computeSafeTargets(body);

        if (body.applySuggestionWeek) {
          const suggestion = (await store.getWeekly(uid, body.applySuggestionWeek))
            ?.suggestion;
          if (!suggestion)
            throw ApiError.notFound('NOT_FOUND', 'No suggestion for that week.');
          targets = targetsFromSuggestion(
            targets,
            body.sex,
            suggestion.calorieTarget,
            suggestion.waterTargetMl,
          );
        }

        await store.updateProfile(uid, {
          targets: {
            bmr: targets.bmr,
            tdee: targets.tdee,
            calorieTarget: targets.calorieTarget,
            floorApplied: targets.floorApplied,
            macros: targets.macros,
            waterTargetMl: targets.waterTargetMl,
            updatedAt: deps.now(),
          },
        });

        res.json(
          withDisclaimer({
            ...targets,
            ...(targets.floorApplied ? { floorNote: FLOOR_NOTE } : {}),
            ...(targets.flags.includes('LOW_BMI') ? { lowBmiNote: LOW_BMI_NOTE } : {}),
          }),
        );
      },
    ],

    // 4.3 Location (API-05, P3 geocoding)
    'PUT /api/location': [
      validate(locationBodySchema),
      async (req, res) => {
        const uid = uidOf(req);
        const { city } = req.body as { city: string };
        let location;
        try {
          location = await weather.geocode(city);
        } catch (err) {
          if (err instanceof ProviderUnavailableError) {
            throw ApiError.providerUnavailable(
              'City lookup is unavailable. Try again shortly.',
            );
          }
          throw err;
        }
        if (!location)
          throw ApiError.notFound('CITY_NOT_FOUND', 'We could not find that city.');
        await store.updateProfile(uid, { location });
        res.json(location);
      },
    ],

    // 4.4 Weather (API-06, never 5xx because of the provider)
    'GET /api/weather/today': [
      async (req, res) => {
        res.json(withDisclaimer(await weatherToday(deps, uidOf(req))));
      },
    ],

    // 4.5 Score (API-07)
    'GET /api/score/daily': [
      validate(dateQuerySchema, 'query'),
      async (req, res) => {
        const { date } = req.query as { date?: string };
        res.json(withDisclaimer(await recomputeDaily(deps, uidOf(req), date)));
      },
    ],
    'POST /api/daily/recompute': [
      validate(dateBodySchema),
      async (req, res) => {
        const { date } = req.body as { date?: string };
        res.json(withDisclaimer(await recomputeDaily(deps, uidOf(req), date)));
      },
    ],

    // 4.6 Burn (API-08)
    'POST /api/workout/burn': [
      validate(burnBodySchema),
      async (req, res) => {
        const body = req.body as {
          activity: Activity;
          durationMin: number;
          weightKg?: number;
        };
        let weightKg = body.weightKg;
        if (weightKg === undefined) {
          weightKg = (await requireProfile(store, uidOf(req))).weightKg;
          if (weightKg === undefined)
            throw ApiError.profileIncomplete('Add your weight first.');
        }
        res.json(computeBurn(body.activity, body.durationMin, weightKg));
      },
    ],

    // 4.7 Weekly insights (API-09)
    'GET /api/insights/weekly': [
      validate(weekQuerySchema, 'query'),
      async (req, res) => {
        const uid = uidOf(req);
        const profile = await requireProfile(store, uid);
        const targets = requireTargets(profile);
        const now = deps.now();
        const { tz, today } = todayFor(profile, now);
        const week = resolveWeek((req.query as { week?: string }).week, now, tz, today);
        const dates = weekDateKeys(week);
        const first = dates[0]!;
        const last = dates[6]!;

        const [dailies, logs, activity] = await Promise.all([
          store.getDailyRange(uid, first, last),
          store.getLogs(uid, first, last),
          store.getLogsByType(
            uid,
            STREAK_LOG_TYPES,
            addDays(first, -STREAK_LOOKBACK_DAYS),
            last,
          ),
        ]);
        const days = summariseWeek({
          week,
          tz,
          targets,
          logs,
          dailies,
          activeDays: new Set(activity.map((l) => l.dateKey)),
        });
        const report = buildWeeklyReport(week, days);
        await store.mergeWeekly(uid, week, { ...report, updatedAt: now });
        res.json(withDisclaimer(report));
      },
    ],

    // 4.8 Goal suggestion (API-10, SAF-01/03)
    'POST /api/goals/suggest': [
      validate(weekBodySchema),
      async (req, res) => {
        const uid = uidOf(req);
        const profile = await requireProfile(store, uid);
        const targets = requireTargets(profile);
        const input = requireTargetsInput(profile);
        const now = deps.now();
        const { tz, today } = todayFor(profile, now);
        const week = resolveWeek((req.body as { week?: string }).week, now, tz, today);
        const dates = weekDateKeys(week);
        const last = dates[6]!;

        const [dailies, logs] = await Promise.all([
          store.getDailyRange(uid, dates[0]!, last),
          store.getLogs(uid, addDays(last, -13), last),
        ]);
        const days = summariseWeek({ week, tz, targets, logs, dailies });
        const weightLogs = logs
          .filter((l) => l.type === 'weight' && typeof l.value.kg === 'number')
          .map((l) => ({ date: l.dateKey, kg: l.value.kg as number }));

        const suggestion = suggestGoals({
          week,
          profile: input,
          currentCalorieTarget: targets.calorieTarget,
          // The "full" water target is always the formula's, so an accepted
          // step-down can recover next week.
          currentWaterTargetMl: computeTargets(input).waterTargetMl,
          weightLogs,
          days,
        });
        await store.mergeWeekly(uid, week, {
          suggestion: {
            goal: suggestion.goal,
            calorieTarget: suggestion.calorieTarget,
            waterTargetMl: suggestion.waterTargetMl,
            rationale: suggestion.rationale,
            flags: suggestion.flags,
          },
        });
        res.json(withDisclaimer(suggestion));
      },
    ],

    // 4.9 Daily reminder job (API-11, P1 FCM)
    'POST /api/jobs/daily-reminder': [
      async (req, res) => {
        if (!secretMatches(req.header('x-cron-secret'), deps.env.CRON_SECRET)) {
          throw ApiError.forbidden('Invalid cron secret.');
        }
        const now = deps.now();
        const users = await store.listReminderUsers();
        let sent = 0;
        for (const { uid, profile } of users) {
          const tokens = profile.fcmTokens ?? [];
          if (profile.reminderEnabled === false || tokens.length === 0) continue;
          const tz = resolveTimeZone(profile.timezone);
          if (!isReminderDue(localMinutesOfDay(now, tz), profile.reminderTime)) continue;
          const today = dateKeyFor(now, tz);
          if (profile.lastReminderDate === today) continue;
          const logged = await store.getLogsByType(uid, STREAK_LOG_TYPES, today, today);
          if (logged.length > 0) continue;

          try {
            const result = await deps.messenger.sendReminder(tokens);
            if (result.invalidTokens.length > 0)
              await store.removeFcmTokens(uid, result.invalidTokens);
            if (result.successCount > 0) {
              await store.updateProfile(uid, { lastReminderDate: today });
              sent += 1;
            }
          } catch (err) {
            // One user's failure must not stop the batch; no PII in the log.
            deps.logger.warn({ err: (err as Error).name }, 'reminder send failed');
          }
        }
        res.json({ checked: users.length, sent });
      },
    ],
  };
}
