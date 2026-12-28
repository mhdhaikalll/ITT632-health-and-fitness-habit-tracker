import { afterEach, describe, expect, it } from 'vitest';
import { z } from 'zod';
import express from 'express';
import request from 'supertest';

import { validate } from '../../src/middleware/validate.js';
import { createErrorHandler } from '../../src/middleware/errorEnvelope.js';
import { createLogger } from '../../src/lib/logger.js';
import { testEnv } from '../support/harness.js';

function appWith(schema: z.ZodType, source: 'body' | 'query') {
  const app = express();
  app.use(express.json());
  app[source === 'body' ? 'post' : 'get']('/x', validate(schema, source), (req, res) => {
    res.json({ ok: true, value: source === 'body' ? req.body : req.query });
  });
  app.use(createErrorHandler(createLogger(testEnv)));
  return app;
}

describe('validate middleware (API-03)', () => {
  afterEach(() => {
    // no shared state
  });

  it('passes parsed data through to the route', async () => {
    const schema = z.object({ age: z.coerce.number().int().min(18) });
    const res = await request(appWith(schema, 'body')).post('/x').send({ age: '25' });
    expect(res.status).toBe(200);
    expect(res.body.value).toEqual({ age: 25 });
  });

  it('rejects with 400 VALIDATION_ERROR and details', async () => {
    const schema = z.object({ age: z.number().int().min(18) });
    const res = await request(appWith(schema, 'body')).post('/x').send({ age: 16 });
    expect(res.status).toBe(400);
    expect(res.body.error.code).toBe('VALIDATION_ERROR');
    expect(res.body.error.details[0].path).toBe('age');
  });

  it('works on the query string', async () => {
    const schema = z.object({ date: z.string().regex(/^\d{4}-\d{2}-\d{2}$/) });
    const bad = await request(appWith(schema, 'query')).get('/x?date=nope');
    expect(bad.status).toBe(400);

    const good = await request(appWith(schema, 'query')).get('/x?date=2026-11-29');
    expect(good.status).toBe(200);
    expect(good.body.value).toEqual({ date: '2026-11-29' });
  });
});
