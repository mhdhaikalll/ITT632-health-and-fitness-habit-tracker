/**
 * Standard error envelope (PRD-03 §2) and the failure taxonomy.
 *
 * Routes throw these; the error middleware turns them into the JSON envelope.
 * `details` is only populated for validation errors.
 */

export const DISCLAIMER = 'General wellness guidance only. Not medical advice.';

export type ErrorCode =
  | 'VALIDATION_ERROR'
  | 'AUTH_INVALID'
  | 'FORBIDDEN'
  | 'CITY_NOT_FOUND'
  | 'NOT_FOUND'
  | 'PROFILE_INCOMPLETE'
  | 'RATE_LIMITED'
  | 'PROVIDER_UNAVAILABLE'
  | 'INTERNAL';

const STATUS_BY_CODE: Record<ErrorCode, number> = {
  VALIDATION_ERROR: 400,
  AUTH_INVALID: 401,
  FORBIDDEN: 403,
  CITY_NOT_FOUND: 404,
  NOT_FOUND: 404,
  PROFILE_INCOMPLETE: 409,
  RATE_LIMITED: 429,
  INTERNAL: 500,
  // Not in PRD-03 §2's table: an upstream provider (OpenWeather geocoding) is
  // down. Logged in docs/DECISIONS.md (D12). Weather reads never use it.
  PROVIDER_UNAVAILABLE: 503,
};

export interface ErrorDetail {
  path: string;
  message: string;
}

export interface ErrorEnvelope {
  error: {
    code: ErrorCode;
    message: string;
    details?: ErrorDetail[];
  };
}

export class ApiError extends Error {
  readonly code: ErrorCode;
  readonly status: number;
  readonly details: ErrorDetail[] | undefined;
  /** Whether the message is safe to show a client. */
  readonly expose: boolean;

  constructor(
    code: ErrorCode,
    message: string,
    options: { details?: ErrorDetail[]; expose?: boolean } = {},
  ) {
    super(message);
    this.name = 'ApiError';
    this.code = code;
    this.status = STATUS_BY_CODE[code];
    this.details = options.details;
    this.expose = options.expose ?? code !== 'INTERNAL';
  }

  toEnvelope(): ErrorEnvelope {
    const error: ErrorEnvelope['error'] = {
      code: this.code,
      message: this.expose ? this.message : 'Something went wrong.',
    };
    if (this.details && this.details.length > 0) {
      error.details = this.details;
    }
    return { error };
  }

  static validation(message: string, details?: ErrorDetail[]): ApiError {
    return new ApiError('VALIDATION_ERROR', message, details ? { details } : {});
  }

  static authInvalid(message = 'A valid Firebase ID token is required.'): ApiError {
    return new ApiError('AUTH_INVALID', message);
  }

  static forbidden(message = 'Not allowed.'): ApiError {
    return new ApiError('FORBIDDEN', message);
  }

  static notFound(
    code: 'NOT_FOUND' | 'CITY_NOT_FOUND' = 'NOT_FOUND',
    message = 'Not found.',
  ): ApiError {
    return new ApiError(code, message);
  }

  static profileIncomplete(message: string): ApiError {
    return new ApiError('PROFILE_INCOMPLETE', message);
  }

  static rateLimited(): ApiError {
    return new ApiError('RATE_LIMITED', 'Too many requests. Try again shortly.');
  }

  static providerUnavailable(
    message = 'A data provider is unavailable. Try again shortly.',
  ): ApiError {
    return new ApiError('PROVIDER_UNAVAILABLE', message);
  }

  static internal(): ApiError {
    return new ApiError('INTERNAL', 'Something went wrong.');
  }
}

export function isApiError(value: unknown): value is ApiError {
  return value instanceof ApiError;
}
