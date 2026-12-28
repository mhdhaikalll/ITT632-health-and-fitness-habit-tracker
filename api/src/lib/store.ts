/**
 * Persistence port for the API (P1 Firestore through the Admin SDK).
 *
 * Routes and the engine depend on this interface only; `firestoreStore.ts` is
 * the real binding and tests use an in-memory fake, so no test touches a real
 * provider. Paths follow PRD-02 §1.2 exactly.
 */

import type { Components, Intake, ScoreLabel } from '../services/score.js';
import type { StreakState } from '../services/streak.js';
import type { ActivityLevel, Goal, Macros, Sex } from '../services/targets.js';

export interface Location {
  city: string;
  country: string;
  lat: number;
  lon: number;
}

export interface StoredTargets {
  bmr: number;
  tdee: number;
  calorieTarget: number;
  floorApplied: boolean;
  macros: Macros;
  waterTargetMl: number;
  updatedAt: Date;
}

/** `users/{uid}` as read by the API. Every field may be missing. */
export interface Profile {
  displayName?: string;
  sex?: Sex;
  age?: number;
  heightCm?: number;
  weightKg?: number;
  activityLevel?: ActivityLevel;
  goal?: Goal;
  weeklyRateKg?: number;
  timezone?: string;
  cityInput?: string;
  reminderEnabled?: boolean;
  reminderTime?: string;
  fcmTokens?: string[];
  location?: Location;
  targets?: StoredTargets;
  streak?: StreakState;
  lastReminderDate?: string;
}

/** Server-owned profile fields; only the API writes these (AGENT.md §6.2). */
export type ServerProfilePatch = Partial<
  Pick<Profile, 'targets' | 'location' | 'streak' | 'lastReminderDate'>
>;

export type LogType = 'meal' | 'water' | 'workout' | 'sleep' | 'weight';

export interface LogDoc {
  id: string;
  type: LogType;
  dateKey: string;
  loggedAt: Date;
  value: Record<string, unknown>;
}

export interface WeatherStamp {
  tempC: number;
  condition: string;
  fetchedAt: Date;
}

export interface DailyDoc {
  date: string;
  intake: Intake;
  waterGoalMl: number;
  weather?: WeatherStamp;
  components: Components;
  score: number;
  label: ScoreLabel;
  streak: number;
  updatedAt: Date;
}

export interface GoalSuggestionDoc {
  goal: Goal;
  calorieTarget: number;
  waterTargetMl: number;
  rationale: string[];
  flags: string[];
}

export interface WeeklyDoc {
  suggestion?: GoalSuggestionDoc;
  [key: string]: unknown;
}

export interface Store {
  getProfile(uid: string): Promise<Profile | null>;
  updateProfile(uid: string, patch: ServerProfilePatch): Promise<void>;
  /** Logs with `from <= dateKey <= to` (one query; index dateKey,loggedAt). */
  getLogs(uid: string, from: string, to: string): Promise<LogDoc[]>;
  /** Logs of the given types in a date range (one query; index type,dateKey). */
  getLogsByType(
    uid: string,
    types: readonly LogType[],
    from: string,
    to: string,
  ): Promise<LogDoc[]>;
  getDaily(uid: string, date: string): Promise<DailyDoc | null>;
  /** Daily docs with ids in [from, to] (one query). */
  getDailyRange(uid: string, from: string, to: string): Promise<DailyDoc[]>;
  setDaily(uid: string, date: string, doc: DailyDoc): Promise<void>;
  mergeDailyWeather(uid: string, date: string, weather: WeatherStamp): Promise<void>;
  getWeekly(uid: string, week: string): Promise<WeeklyDoc | null>;
  /** Merge-writes `weekly/{week}` so the report and suggestion coexist. */
  mergeWeekly(uid: string, week: string, data: Record<string, unknown>): Promise<void>;
  /** Users with reminders on (the job filters further). */
  listReminderUsers(): Promise<{ uid: string; profile: Profile }[]>;
  removeFcmTokens(uid: string, tokens: readonly string[]): Promise<void>;
}
