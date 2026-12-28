import { z } from 'zod';

/**
 * Environment loader (PRD-03 §6).
 *
 * Parsing is lazy so a missing OpenWeather key or service account never throws
 * at import time — the app boots, `/health` works, and the failure surfaces
 * only on the route that needs that value (with a clear message).
 */
const envSchema = z.object({
  NODE_ENV: z.enum(['development', 'test', 'production']).default('development'),
  PORT: z.coerce.number().int().positive().default(8080),
  LOG_LEVEL: z
    .enum(['fatal', 'error', 'warn', 'info', 'debug', 'trace', 'silent'])
    .default('info'),
  FIREBASE_SERVICE_ACCOUNT: z.string().optional(),
  OPENWEATHER_API_KEY: z.string().optional(),
  CRON_SECRET: z.string().optional(),
});

export type Env = z.infer<typeof envSchema>;

export class ConfigError extends Error {
  constructor(message: string) {
    super(message);
    this.name = 'ConfigError';
  }
}

let cached: Env | undefined;

/** Parses and validates the environment once. Throws with every problem listed. */
export function loadConfig(env: NodeJS.ProcessEnv = process.env): Env {
  if (cached) return cached;
  const parsed = envSchema.safeParse(env);
  if (!parsed.success) {
    const details = parsed.error.issues
      .map((issue) => `${issue.path.join('.')}: ${issue.message}`)
      .join('; ');
    throw new ConfigError(`Invalid environment configuration — ${details}`);
  }
  cached = parsed.data;
  return parsed.data;
}

/** Test hook: forget the cached environment so a new one is read. */
export function resetConfigCache(): void {
  cached = undefined;
}

/** Returns a required secret or throws a clear, non-leaking error. */
export function requireSecret(value: string | undefined, name: string): string {
  if (!value || value.trim().length === 0) {
    throw new ConfigError(`${name} is not set. Add it to the API host environment.`);
  }
  return value;
}
