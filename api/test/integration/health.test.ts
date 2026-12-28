import request from 'supertest';
import { describe, expect, it } from 'vitest';

import { createTestApp } from '../support/harness.js';

describe('GET /health (API-01)', () => {
  it('returns status, version and an ISO time', async () => {
    const app = createTestApp();
    const res = await request(app).get('/health');

    expect(res.status).toBe(200);
    expect(res.body).toMatchObject({ status: 'ok', version: expect.any(String) });
    expect(Number.isNaN(Date.parse(res.body.time as string))).toBe(false);
  });

  it('is public — works with no Authorization header', async () => {
    const app = createTestApp();
    const res = await request(app).get('/health').set('Authorization', '');
    expect(res.status).toBe(200);
  });

  it('does not require Firebase and echoes a request id', async () => {
    const app = createTestApp();
    const res = await request(app).get('/health');
    expect(res.headers['x-request-id']).toBeTruthy();
  });

  it('passes through the limiter without needing a uid', async () => {
    // Limiter is enabled here; /health must still answer (never crash on uidKey).
    const app = createTestApp({ rateLimit: { windowMs: 60_000, limit: 5 } });
    for (let i = 0; i < 8; i += 1) {
      const res = await request(app).get('/health');
      expect(res.status).toBe(200);
    }
  });
});
