import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';

import {
  cert,
  getApps,
  initializeApp,
  applicationDefault,
  type ServiceAccount,
} from 'firebase-admin/app';
import { getAuth, type Auth, type DecodedIdToken } from 'firebase-admin/auth';
import { getFirestore, type Firestore } from 'firebase-admin/firestore';
import { getMessaging, type Messaging } from 'firebase-admin/messaging';

import { ConfigError, requireSecret, type Env } from '../config.js';

/** The only surface routes and services need from Firebase Admin (P1). */
export interface AdminSdk {
  verifyIdToken(idToken: string): Promise<DecodedIdToken>;
  firestore(): Firestore;
  messaging(): Messaging;
  auth(): Auth;
}

let cached: AdminSdk | undefined;

/**
 * `FIREBASE_SERVICE_ACCOUNT` is either the key's JSON text (hosting platforms)
 * or the path of the downloaded key file (local development, resolved from the
 * working directory). Errors never include the value.
 */
export function loadServiceAccount(
  raw: string,
  readFile: (path: string) => string = (p) => readFileSync(p, 'utf8'),
): ServiceAccount {
  const value = requireSecret(raw, 'FIREBASE_SERVICE_ACCOUNT').trim();
  let text = value;
  if (!value.startsWith('{')) {
    try {
      text = readFile(resolve(value));
    } catch {
      throw new ConfigError(
        'FIREBASE_SERVICE_ACCOUNT is neither JSON nor a readable key file path.',
      );
    }
  }
  try {
    return JSON.parse(text) as ServiceAccount;
  } catch {
    throw new ConfigError('FIREBASE_SERVICE_ACCOUNT does not contain valid JSON.');
  }
}

/** Builds a real Admin SDK binding from credentials. Throws [ConfigError] clearly. */
export function createAdminSdk(env: Env): AdminSdk {
  if (cached) return cached;

  const app =
    getApps()[0] ??
    initializeApp({
      credential: env.FIREBASE_SERVICE_ACCOUNT
        ? cert(loadServiceAccount(env.FIREBASE_SERVICE_ACCOUNT))
        : applicationDefault(),
      projectId: process.env.GCLOUD_PROJECT,
    });

  const auth = getAuth(app);
  const db = getFirestore(app);
  // Optional fields left undefined must never make a server write throw.
  db.settings({ ignoreUndefinedProperties: true });

  cached = {
    verifyIdToken: (idToken) => auth.verifyIdToken(idToken, true),
    firestore: () => db,
    messaging: () => getMessaging(app),
    auth: () => auth,
  };
  return cached;
}

/** Test hook: replace the Admin binding with a fake (never call a provider). */
export function setAdminSdkOverride(sdk: AdminSdk | undefined): void {
  cached = sdk;
}

export function adminSdkConfigError(): ConfigError {
  return new ConfigError(
    'Firebase Admin credentials are not configured. Set FIREBASE_SERVICE_ACCOUNT ' +
      'or run with Application Default Credentials.',
  );
}
