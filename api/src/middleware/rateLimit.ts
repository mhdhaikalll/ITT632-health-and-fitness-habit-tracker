import rateLimit from 'express-rate-limit';
import type { RequestHandler } from 'express';

import { ApiError } from '../lib/errors.js';
import { uidKey } from './auth.js';

/**
 * 100 requests / 15 minutes per uid (API-12).
 *
 * Must be mounted **after** auth on protected routes only, so `/health` is
 * never metered and `uidKey` always has a uid.
 */
export function createRateLimiter(options?: {
  windowMs?: number;
  limit?: number;
}): RequestHandler {
  return rateLimit({
    windowMs: options?.windowMs ?? 15 * 60 * 1000,
    limit: options?.limit ?? 100,
    standardHeaders: 'draft-7',
    legacyHeaders: false,
    keyGenerator: (req) => uidKey(req),
    handler: (_req, res) => {
      const error = ApiError.rateLimited();
      res.status(error.status).json(error.toEnvelope());
    },
  }) as unknown as RequestHandler;
}
