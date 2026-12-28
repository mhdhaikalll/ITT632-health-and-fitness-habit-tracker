import type { ErrorRequestHandler, RequestHandler } from 'express';

import { ConfigError } from '../config.js';
import { ApiError, isApiError } from '../lib/errors.js';
import type { Logger } from '../lib/logger.js';

/** 404 fallthrough for unmatched routes. */
export const notFoundHandler: RequestHandler = (req, _res, next) => {
  next(ApiError.notFound('NOT_FOUND', `No route for ${req.method} ${req.path}.`));
};

/** Converts every thrown/forwarded error into the PRD-03 §2 envelope. */
export function createErrorHandler(logger: Logger): ErrorRequestHandler {
  return (err: unknown, req, res, _next) => {
    if (isApiError(err)) {
      // Client faults are expected traffic; log at info without bodies.
      logger.info(
        { requestId: req.id, code: err.code, status: err.status, path: req.path },
        'request failed',
      );
      res.status(err.status).json(err.toEnvelope());
      return;
    }

    // body-parser / express middleware errors carry a numeric `status`.
    const status = (err as { status?: number; type?: string } | null)?.status;
    if (typeof status === 'number' && status >= 400 && status < 500) {
      const isTooLarge = (err as { type?: string }).type === 'entity.too.large';
      const error = isTooLarge
        ? new ApiError('VALIDATION_ERROR', 'Request body is too large (limit 10 kb).')
        : ApiError.validation('Malformed request.');
      logger.info({ requestId: req.id, status, path: req.path }, 'client error');
      res.status(status).json(error.toEnvelope());
      return;
    }

    if (err instanceof ConfigError) {
      logger.error({ requestId: req.id, path: req.path }, 'configuration error');
      const error = new ApiError('INTERNAL', 'Server is misconfigured.', {
        expose: false,
      });
      res.status(error.status).json(error.toEnvelope());
      return;
    }

    logger.error({ requestId: req.id, err }, 'unhandled error');
    const internal = ApiError.internal();
    res.status(internal.status).json(internal.toEnvelope());
  };
}
