import type { Express } from 'express';
import type { DecodedIdToken } from 'firebase-admin/auth';

import { createApp } from '../../src/app.js';
import type { Env } from '../../src/config.js';
import type { AdminSdk } from '../../src/lib/firebaseAdmin.js';
import { createLogger } from '../../src/lib/logger.js';
import { FakeMessenger, FakeWeather, MemoryStore } from './fakes.js';

/** Token value that the fake Admin SDK accepts. */
export const VALID_TOKEN = 'test-valid-token';
export const TEST_UID = 'user-a';
export const OTHER_UID = 'user-b';

/**
 * Minimal Admin SDK fake. Only `verifyIdToken` is meaningful here; the other
 * accessors throw so an accidental provider/Firestore call in a test is loud.
 */
export function createFakeAdmin(): AdminSdk {
  const sdk: AdminSdk = {
    async verifyIdToken(idToken: string) {
      if (idToken !== VALID_TOKEN) {
        throw new Error('invalid token');
      }
      return {
        uid: TEST_UID,
        aud: 'test',
        auth_time: 0,
        exp: 0,
        iat: 0,
        iss: 'test',
        sub: TEST_UID,
        firebase: { sign_in_provider: 'password', identities: {} },
      } satisfies DecodedIdToken;
    },
    firestore() {
      throw new Error('firestore() called without a route that needs it');
    },
    messaging() {
      throw new Error('messaging() called without a job route');
    },
    auth() {
      throw new Error('auth() called without a route that needs it');
    },
  };
  return sdk;
}

export const testEnv: Env = {
  NODE_ENV: 'test',
  PORT: 0,
  LOG_LEVEL: 'silent',
  FIREBASE_SERVICE_ACCOUNT: undefined,
  OPENWEATHER_API_KEY: undefined,
  CRON_SECRET: 'test-cron-secret',
};

export interface TestContext {
  app: Express;
  store: MemoryStore;
  weather: FakeWeather;
  messenger: FakeMessenger;
  /** Mutable clock; tests set `ctx.clock.now`. */
  clock: { now: Date };
}

/** An app wired to fakes (no provider calls) with rate limiting disabled. */
export function createTestContext(
  overrides: { rateLimit?: { windowMs: number; limit: number } | false; now?: Date } = {},
): TestContext {
  const store = new MemoryStore();
  const weather = new FakeWeather();
  const messenger = new FakeMessenger();
  // 2026-11-29 12:00 in Kuala Lumpur.
  const clock = { now: overrides.now ?? new Date('2026-11-29T04:00:00Z') };
  const app = createApp({
    env: testEnv,
    admin: createFakeAdmin(),
    logger: createLogger(testEnv),
    rateLimit: overrides.rateLimit ?? false,
    store,
    weather,
    messenger,
    now: () => clock.now,
  });
  return { app, store, weather, messenger, clock };
}

export function createTestApp(
  overrides: { rateLimit?: { windowMs: number; limit: number } | false } = {},
): Express {
  return createTestContext(overrides).app;
}

export const authHeader = { Authorization: `Bearer ${VALID_TOKEN}` };
