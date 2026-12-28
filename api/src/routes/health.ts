import { Router, type RequestHandler } from 'express';

import { DISCLAIMER } from '../lib/errors.js';

/**
 * How each route is protected. This table is the single source of truth and is
 * asserted by the integration tests ("401 on every protected route").
 *
 * - `token`  → requires a Firebase ID token (API-02)
 * - `cron`   → requires `x-cron-secret` only (jobs; no Firebase token)
 * - `none`   → public (`GET /health` only, API-01)
 */
export type AuthMode = 'token' | 'cron' | 'none';

export interface RouteInfo {
  method: 'get' | 'post' | 'put';
  path: string;
  auth: AuthMode;
}

export const ROUTE_TABLE: readonly RouteInfo[] = [
  { method: 'get', path: '/health', auth: 'none' },

  // PRD-03 §4.2–4.8. Handlers are placeholders in Phase 2; the auth guard and
  // 401 contract are already in force and covered by the param test.
  { method: 'post', path: '/api/targets', auth: 'token' },
  { method: 'put', path: '/api/location', auth: 'token' },
  { method: 'get', path: '/api/weather/today', auth: 'token' },
  { method: 'get', path: '/api/score/daily', auth: 'token' },
  { method: 'post', path: '/api/daily/recompute', auth: 'token' },
  { method: 'post', path: '/api/workout/burn', auth: 'token' },
  { method: 'get', path: '/api/insights/weekly', auth: 'token' },
  { method: 'post', path: '/api/goals/suggest', auth: 'token' },

  // API-11: the one deliberate exception — protected by x-cron-secret, not a
  // Firebase ID token, so it must be excluded from the generic 401 test.
  { method: 'post', path: '/api/jobs/daily-reminder', auth: 'cron' },
];

export const APP_VERSION = '1.0.0';

export function createHealthRouter(): Router {
  const router = Router();
  router.get('/health', (_req, res) => {
    // Public and provider-free: no Firebase, no Firestore, no OpenWeather.
    res.status(200).json({
      status: 'ok',
      version: APP_VERSION,
      time: new Date().toISOString(),
    });
  });
  return router;
}

/** Advice responses always carry the disclaimer (SAF-04). */
export function withDisclaimer<T extends object>(payload: T): T & { disclaimer: string } {
  return { ...payload, disclaimer: DISCLAIMER };
}

/** Placeholder handler used while later phases are not built. */
export function notImplemented(): RequestHandler {
  return (_req, res) => {
    res.status(501).json({
      error: { code: 'INTERNAL', message: 'Not implemented yet.' },
    });
  };
}
