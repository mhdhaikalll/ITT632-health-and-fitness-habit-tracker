import { describe, expect, it } from 'vitest';

import {
  ConfigError,
  loadConfig,
  requireSecret,
  resetConfigCache,
} from '../../src/config.js';
import { ApiError, DISCLAIMER, isApiError } from '../../src/lib/errors.js';

describe('loadConfig', () => {
  it('applies defaults for an empty environment', () => {
    resetConfigCache();
    const env = loadConfig({});
    expect(env.PORT).toBe(8080);
    expect(env.NODE_ENV).toBe('development');
    expect(env.LOG_LEVEL).toBe('info');
  });

  it('coerces PORT and accepts a valid LOG_LEVEL', () => {
    resetConfigCache();
    const env = loadConfig({ PORT: '3000', LOG_LEVEL: 'debug' });
    expect(env.PORT).toBe(3000);
    expect(env.LOG_LEVEL).toBe('debug');
  });

  it('fails with a clear message on an invalid PORT', () => {
    resetConfigCache();
    expect(() => loadConfig({ PORT: 'abc' })).toThrow(ConfigError);
  });

  it('caches the parsed config until reset', () => {
    resetConfigCache();
    const a = loadConfig({ PORT: '3001' });
    const b = loadConfig({ PORT: '9999' });
    expect(a).toBe(b);
    resetConfigCache();
  });
});

describe('requireSecret', () => {
  it('throws a named error when unset', () => {
    expect(() => requireSecret(undefined, 'OPENWEATHER_API_KEY')).toThrow(
      /OPENWEATHER_API_KEY is not set/,
    );
    expect(() => requireSecret('   ', 'CRON_SECRET')).toThrow(ConfigError);
  });

  it('returns the value when present', () => {
    expect(requireSecret('abc', 'X')).toBe('abc');
  });
});

describe('ApiError envelope', () => {
  it.each([
    ['VALIDATION_ERROR', 400],
    ['AUTH_INVALID', 401],
    ['FORBIDDEN', 403],
    ['CITY_NOT_FOUND', 404],
    ['NOT_FOUND', 404],
    ['PROFILE_INCOMPLETE', 409],
    ['RATE_LIMITED', 429],
    ['INTERNAL', 500],
  ] as const)('maps %s to HTTP %i', (code, status) => {
    expect(new ApiError(code, 'msg').status).toBe(status);
  });

  it('hides INTERNAL messages from clients', () => {
    const envelope = ApiError.internal().toEnvelope();
    expect(envelope.error.message).toBe('Something went wrong.');
    expect(envelope.error.code).toBe('INTERNAL');
  });

  it('includes details only when present', () => {
    const withDetails = ApiError.validation('bad', [{ path: 'a', message: 'x' }]);
    expect(withDetails.toEnvelope().error.details).toEqual([{ path: 'a', message: 'x' }]);
    expect(ApiError.validation('bad').toEnvelope().error.details).toBeUndefined();
  });

  it('isApiError narrows correctly', () => {
    expect(isApiError(ApiError.internal())).toBe(true);
    expect(isApiError(new Error('nope'))).toBe(false);
  });

  it('exposes the PRD disclaimer text verbatim', () => {
    expect(DISCLAIMER).toBe('General wellness guidance only. Not medical advice.');
  });
});
