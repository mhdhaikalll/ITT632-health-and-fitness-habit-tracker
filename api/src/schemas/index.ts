/**
 * zod schemas for every endpoint input (API-03, PRD-03 §3).
 * Ranges mirror the Firestore rules and the app's validators.
 */
import { z } from 'zod';

import { ACTIVITIES } from '../services/burn.js';
import { isValidDateKey, isValidWeekId } from '../services/dates.js';
import { MAX_WEEKLY_RATE_KG } from '../services/targets.js';

export const sexSchema = z.enum(['male', 'female', 'other']);
export const activityLevelSchema = z.enum([
  'sedentary',
  'light',
  'moderate',
  'active',
  'very_active',
]);
export const goalSchema = z.enum(['lose', 'maintain', 'gain']);

export const dateKeySchema = z
  .string()
  .refine(isValidDateKey, { message: 'Expected a real date as YYYY-MM-DD.' });

export const weekIdSchema = z
  .string()
  .refine(isValidWeekId, { message: 'Expected an ISO week as YYYY-Www.' });

export const profileInputSchema = z.object({
  sex: sexSchema,
  // SAF-05: adults 18–80 only.
  age: z.number().int().min(18).max(80),
  heightCm: z.number().min(120).max(230),
  weightKg: z.number().min(30).max(250),
  activityLevel: activityLevelSchema,
  goal: goalSchema,
  // SAF-02: above 1.0 is rejected (400), never clamped.
  weeklyRateKg: z.number().min(0.1).max(MAX_WEEKLY_RATE_KG).optional(),
});

export const targetsBodySchema = profileInputSchema.extend({
  /** D7: accept the stored suggestion for this week (`weekly/{week}.suggestion`). */
  applySuggestionWeek: weekIdSchema.optional(),
});
export type TargetsBody = z.infer<typeof targetsBodySchema>;

export const locationBodySchema = z.object({
  city: z.string().trim().min(2).max(80),
});

export const dateQuerySchema = z.object({ date: dateKeySchema.optional() });
/** Express 5 leaves `req.body` undefined for an empty body; treat it as `{}`. */
const optionalBody = <T extends z.ZodType>(schema: T) =>
  z.preprocess((v) => v ?? {}, schema);

export const dateBodySchema = optionalBody(z.object({ date: dateKeySchema.optional() }));

export const burnBodySchema = z.object({
  activity: z.enum(ACTIVITIES),
  durationMin: z.number().int().min(1).max(600),
  weightKg: z.number().min(30).max(250).optional(),
});

export const weekQuerySchema = z.object({ week: weekIdSchema.optional() });
export const weekBodySchema = optionalBody(z.object({ week: weekIdSchema.optional() }));
