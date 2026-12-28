import type { RequestHandler } from 'express';
import type { ZodType } from 'zod';

import { ApiError } from '../lib/errors.js';
import { toErrorDetails } from './auth.js';

type Source = 'body' | 'query' | 'params';

/**
 * Validates one request segment with zod and **replaces** it with the parsed
 * value, so routes read typed data (API-03, AGENT.md §8).
 */
export function validate(schema: ZodType, source: Source = 'body'): RequestHandler {
  return (req, _res, next) => {
    const result = schema.safeParse(req[source]);
    if (!result.success) {
      next(
        ApiError.validation(
          'Request validation failed.',
          toErrorDetails(result.error.issues),
        ),
      );
      return;
    }
    // req.query / req.params are read-only getters under Express 5.
    Object.defineProperty(req, source, {
      value: result.data,
      writable: true,
      configurable: true,
      enumerable: true,
    });
    next();
  };
}
