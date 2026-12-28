import pino, { type Logger } from 'pino';

import type { Env } from '../config.js';

/**
 * pino HTTP logger. Never logs tokens, emails, keys or request bodies
 * (PRD-03 §6, AGENT.md §6.1).
 */
export function createLogger(env: Env): Logger {
  const isTest = env.NODE_ENV === 'test';
  return pino({
    level: isTest ? 'silent' : env.LOG_LEVEL,
    redact: {
      paths: [
        'req.headers.authorization',
        'req.headers["x-cron-secret"]',
        'req.headers.cookie',
        'res.headers["set-cookie"]',
      ],
      censor: '[redacted]',
    },
    base: { service: 'vitalhabit-api' },
  });
}

export type { Logger };
