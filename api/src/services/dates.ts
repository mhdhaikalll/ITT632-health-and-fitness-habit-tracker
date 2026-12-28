/**
 * Date and time-zone helpers (PRD-02 §1.2, plan D6).
 *
 * Every `dateKey` (`YYYY-MM-DD`) and `weekId` (ISO `YYYY-Www`, Monday start) on
 * the server is derived here, always in the user's IANA time zone. Pure and
 * I/O-free: callers pass the instant explicitly.
 */

export const DEFAULT_TIMEZONE = 'Asia/Kuala_Lumpur';

const DATE_KEY_RE = /^(\d{4})-(\d{2})-(\d{2})$/;
const WEEK_ID_RE = /^(\d{4})-W(\d{2})$/;
const DAY_MS = 86_400_000;

const formatterCache = new Map<string, Intl.DateTimeFormat>();

function formatter(timeZone: string): Intl.DateTimeFormat {
  let f = formatterCache.get(timeZone);
  if (!f) {
    f = new Intl.DateTimeFormat('en-CA', {
      timeZone,
      year: 'numeric',
      month: '2-digit',
      day: '2-digit',
      hour: '2-digit',
      minute: '2-digit',
      hourCycle: 'h23',
    });
    formatterCache.set(timeZone, f);
  }
  return f;
}

/** True when `tz` is an IANA zone this runtime understands. */
export function isValidTimeZone(tz: unknown): tz is string {
  if (typeof tz !== 'string' || tz.length === 0) return false;
  try {
    formatter(tz);
    return true;
  } catch {
    return false;
  }
}

/** The user's zone, falling back to the default for missing/invalid values. */
export function resolveTimeZone(tz: unknown): string {
  return isValidTimeZone(tz) ? tz : DEFAULT_TIMEZONE;
}

interface LocalParts {
  year: number;
  month: number;
  day: number;
  hour: number;
  minute: number;
}

function localParts(instant: Date, timeZone: string): LocalParts {
  const parts = formatter(timeZone).formatToParts(instant);
  const get = (type: Intl.DateTimeFormatPartTypes): number =>
    Number(parts.find((p) => p.type === type)?.value ?? NaN);
  return {
    year: get('year'),
    month: get('month'),
    day: get('day'),
    hour: get('hour'),
    minute: get('minute'),
  };
}

const pad2 = (n: number): string => String(n).padStart(2, '0');

/** The local calendar date of `instant` in `timeZone`. */
export function dateKeyFor(instant: Date, timeZone: string): string {
  const p = localParts(instant, timeZone);
  return `${p.year}-${pad2(p.month)}-${pad2(p.day)}`;
}

/** Minutes since local midnight of `instant` in `timeZone` (0–1439). */
export function localMinutesOfDay(instant: Date, timeZone: string): number {
  const p = localParts(instant, timeZone);
  return p.hour * 60 + p.minute;
}

/** "After 21:00 local" for the late-calories insight (INS-LATE-CAL). */
export function isAfterLocalHour(instant: Date, timeZone: string, hour: number): boolean {
  return localMinutesOfDay(instant, timeZone) >= hour * 60;
}

/** Strict `YYYY-MM-DD` check that also rejects impossible dates (2026-02-30). */
export function isValidDateKey(value: unknown): value is string {
  if (typeof value !== 'string') return false;
  const m = DATE_KEY_RE.exec(value);
  if (!m) return false;
  const [y, mo, d] = [Number(m[1]), Number(m[2]), Number(m[3])];
  const date = new Date(Date.UTC(y, mo - 1, d));
  return (
    date.getUTCFullYear() === y &&
    date.getUTCMonth() === mo - 1 &&
    date.getUTCDate() === d
  );
}

function toUtcDate(dateKey: string): Date {
  if (!isValidDateKey(dateKey)) throw new RangeError(`Invalid dateKey: ${dateKey}`);
  const [y, m, d] = dateKey.split('-').map(Number) as [number, number, number];
  return new Date(Date.UTC(y, m - 1, d));
}

function fromUtcDate(date: Date): string {
  return `${date.getUTCFullYear()}-${pad2(date.getUTCMonth() + 1)}-${pad2(date.getUTCDate())}`;
}

/** Calendar arithmetic on date keys (time-zone independent). */
export function addDays(dateKey: string, days: number): string {
  const date = toUtcDate(dateKey);
  date.setUTCDate(date.getUTCDate() + days);
  return fromUtcDate(date);
}

/** Whole days from `a` to `b` (positive when b is later). */
export function daysBetween(a: string, b: string): number {
  return Math.round((toUtcDate(b).getTime() - toUtcDate(a).getTime()) / DAY_MS);
}

/** ISO day of week: Monday 1 … Sunday 7. */
export function isoDayOfWeek(dateKey: string): number {
  return toUtcDate(dateKey).getUTCDay() || 7;
}

export function isWeekend(dateKey: string): boolean {
  return isoDayOfWeek(dateKey) >= 6;
}

/** ISO 8601 week id (`YYYY-Www`) of a date key. */
export function isoWeekId(dateKey: string): string {
  const date = toUtcDate(dateKey);
  // Move to the Thursday of this ISO week; its year is the ISO year.
  date.setUTCDate(date.getUTCDate() + 4 - (date.getUTCDay() || 7));
  const year = date.getUTCFullYear();
  const week = Math.ceil(((date.getTime() - Date.UTC(year, 0, 1)) / DAY_MS + 1) / 7);
  return `${year}-W${pad2(week)}`;
}

/** Monday of ISO week 1 of `year`. */
function isoWeekOneMonday(year: number): Date {
  const jan4 = new Date(Date.UTC(year, 0, 4));
  jan4.setUTCDate(jan4.getUTCDate() - ((jan4.getUTCDay() || 7) - 1));
  return jan4;
}

/** True for a well-formed week id that exists (W53 only in long years). */
export function isValidWeekId(value: unknown): value is string {
  if (typeof value !== 'string') return false;
  const m = WEEK_ID_RE.exec(value);
  if (!m) return false;
  const week = Number(m[2]);
  if (week < 1 || week > 53) return false;
  return isoWeekId(weekStart(value)) === value;
}

/** The Monday date key of `weekId`. */
export function weekStart(weekId: string): string {
  const m = WEEK_ID_RE.exec(weekId);
  if (!m) throw new RangeError(`Invalid weekId: ${weekId}`);
  const monday = isoWeekOneMonday(Number(m[1]));
  monday.setUTCDate(monday.getUTCDate() + (Number(m[2]) - 1) * 7);
  return fromUtcDate(monday);
}

/** The seven date keys (Monday → Sunday) of `weekId`. */
export function weekDateKeys(weekId: string): string[] {
  const start = weekStart(weekId);
  return Array.from({ length: 7 }, (_, i) => addDays(start, i));
}

/** The last fully completed ISO week as of `now` in `timeZone`. */
export function lastCompletedWeekId(now: Date, timeZone: string): string {
  return isoWeekId(addDays(dateKeyFor(now, timeZone), -7));
}
