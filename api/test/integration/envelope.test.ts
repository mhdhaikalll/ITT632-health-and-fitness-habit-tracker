import request from 'supertest';
import { describe, expect, it } from 'vitest';

import { authHeader, createTestApp } from '../support/harness.js';

describe('error envelope (API-03, PRD-03 §2)', () => {
  it('uses the { error: { code, message } } shape on 404', async () => {
    const app = createTestApp();
    const res = await request(app).get('/does-not-exist');

    expect(res.status).toBe(404);
    expect(res.body).toEqual({
      error: { code: 'NOT_FOUND', message: expect.any(String) },
    });
  });

  it('returns AUTH_INVALID in the envelope, not a raw message', async () => {
    const app = createTestApp();
    const res = await request(app).get('/api/score/daily');
    expect(res.body.error).toMatchObject({ code: 'AUTH_INVALID' });
    expect(JSON.stringify(res.body)).not.toContain('Error:');
  });

  it('rejects a JSON body over 10 kb with 413', async () => {
    const app = createTestApp();
    const big = { pad: 'x'.repeat(20_000) };
    const res = await request(app).post('/api/targets').set(authHeader).send(big);
    expect(res.status).toBe(413);
  });

  it('sets helmet security headers', async () => {
    const app = createTestApp();
    const res = await request(app).get('/health');
    expect(res.headers['x-content-type-options']).toBe('nosniff');
    expect(res.headers['x-powered-by']).toBeUndefined();
  });
});

describe('rate limiting (API-12)', () => {
  it('returns 429 RATE_LIMITED after the per-uid limit', async () => {
    const app = createTestApp({ rateLimit: { windowMs: 60_000, limit: 3 } });

    for (let i = 0; i < 3; i += 1) {
      const ok = await request(app).get('/api/score/daily').set(authHeader);
      expect(ok.status).not.toBe(429);
    }

    const limited = await request(app).get('/api/score/daily').set(authHeader);
    expect(limited.status).toBe(429);
    expect(limited.body.error.code).toBe('RATE_LIMITED');
  });

  it('does not rate-limit /health even when enabled', async () => {
    const app = createTestApp({ rateLimit: { windowMs: 60_000, limit: 1 } });
    for (let i = 0; i < 5; i += 1) {
      const res = await request(app).get('/health');
      expect(res.status).toBe(200);
    }
  });
});
