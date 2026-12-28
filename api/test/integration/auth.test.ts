import request from 'supertest';
import { describe, expect, it } from 'vitest';

import { ROUTE_TABLE } from '../../src/routes/health.js';
import { authHeader, createTestApp } from '../support/harness.js';

const protectedRoutes = ROUTE_TABLE.filter((r) => r.auth === 'token');
const cronRoutes = ROUTE_TABLE.filter((r) => r.auth === 'cron');

/** Calls any method/path through supertest without a typed method union. */
function call(app: ReturnType<typeof createTestApp>, method: string, path: string) {
  const agent = request(app) as unknown as Record<string, (p: string) => request.Test>;
  return agent[method.toLowerCase()]!(path);
}

describe('route table', () => {
  it('only /health is public', () => {
    const publicRoutes = ROUTE_TABLE.filter((r) => r.auth === 'none');
    expect(publicRoutes).toEqual([{ method: 'get', path: '/health', auth: 'none' }]);
  });

  it('declares exactly one cron-protected route', () => {
    expect(cronRoutes.map((r) => r.path)).toEqual(['/api/jobs/daily-reminder']);
  });

  it('covers every PRD-03 §4 endpoint', () => {
    const paths = ROUTE_TABLE.map((r) => `${r.method.toUpperCase()} ${r.path}`);
    expect(paths).toEqual(
      expect.arrayContaining([
        'GET /health',
        'POST /api/targets',
        'PUT /api/location',
        'GET /api/weather/today',
        'GET /api/score/daily',
        'POST /api/daily/recompute',
        'POST /api/workout/burn',
        'GET /api/insights/weekly',
        'POST /api/goals/suggest',
        'POST /api/jobs/daily-reminder',
      ]),
    );
  });
});

describe.each(
  protectedRoutes.map((r) => [`${r.method.toUpperCase()} ${r.path}`, r] as const),
)('protected route %s (API-02)', (_label, route) => {
  const app = createTestApp();

  it('rejects a missing token with 401 AUTH_INVALID', async () => {
    const res = await call(app, route.method, route.path);
    expect(res.status).toBe(401);
    expect(res.body.error.code).toBe('AUTH_INVALID');
  });

  it('rejects a non-bearer scheme', async () => {
    const res = await call(app, route.method, route.path).set(
      'Authorization',
      'Basic abc',
    );
    expect(res.status).toBe(401);
  });

  it('rejects an invalid token', async () => {
    const res = await call(app, route.method, route.path).set(
      'Authorization',
      'Bearer definitely-not-valid',
    );
    expect(res.status).toBe(401);
    expect(res.body.error.code).toBe('AUTH_INVALID');
  });

  it('accepts a valid token past the auth guard', async () => {
    const res = await call(app, route.method, route.path).set(authHeader);
    // The placeholder handler answers 501, proving auth passed.
    expect(res.status).not.toBe(401);
  });
});

describe('cron route is not ID-token protected', () => {
  it('does not use the 401 auth path (it is secret-protected)', async () => {
    // Phase 4 wires x-cron-secret; in Phase 2 the placeholder answer proves it
    // is outside the token guard, which is why it is excluded above.
    const app = createTestApp();
    const res = await call(app, 'post', '/api/jobs/daily-reminder');
    expect(res.status).not.toBe(401);
  });
});
