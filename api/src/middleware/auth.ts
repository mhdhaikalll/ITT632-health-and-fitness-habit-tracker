import type { RequestHandler } from 'express';

import { ApiError, type ErrorDetail } from '../lib/errors.js';
import type { AdminSdk } from '../lib/firebaseAdmin.js';

/**
 * Verifies the Firebase ID token and sets `req.uid` from the token only
 * (PRD-03 §2, API-02). The uid is never read from the body or query.
 */
export function createAuthMiddleware(admin: AdminSdk): RequestHandler {
  return async (req, _res, next) => {
    const header = req.header('authorization') ?? '';
    const [scheme, token] = header.split(' ');
    if (!token || scheme?.toLowerCase() !== 'bearer') {
      next(ApiError.authInvalid('Missing bearer token.'));
      return;
    }

    try {
      const decoded = await admin.verifyIdToken(token);
      if (!decoded.uid) {
        next(ApiError.authInvalid());
        return;
      }
      req.uid = decoded.uid;
      next();
    } catch {
      // Never leak verifier internals (expired/revoked/malformed all 401).
      next(ApiError.authInvalid('Invalid or expired token.'));
    }
  };
}

/**
 * A per-uid rate-limit key. Mounted only after auth on protected routes, so
 * `/health` (no uid) is never metered and can never hit a missing uid.
 */
export function uidKey(req: { uid?: string }): string {
  if (!req.uid) {
    throw new Error('uidKey called before authentication; mount after auth.');
  }
  return req.uid;
}

/** Maps zod issues onto the envelope's `details` shape. */
export function toErrorDetails(
  issues: readonly { path: (string | number | symbol)[]; message: string }[],
): ErrorDetail[] {
  return issues.map((issue) => ({
    path: issue.path.map(String).join('.'),
    message: issue.message,
  }));
}
