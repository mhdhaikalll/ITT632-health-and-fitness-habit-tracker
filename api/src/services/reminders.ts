/**
 * Reminder timing (PRD-02 §1.5, AGENT.md §9). Pure.
 * Default 21:00 local; never between 22:30 and 07:00; one per day; the job
 * runs every 15 minutes and fires for users whose time falls in that window.
 */

export const DEFAULT_REMINDER_TIME = '21:00';
export const QUIET_START_MIN = 22 * 60 + 30; // 22:30
export const QUIET_END_MIN = 7 * 60; // 07:00
export const JOB_WINDOW_MIN = 15;

const TIME_RE = /^([01]\d|2[0-3]):([0-5]\d)$/;

/** Latest window start, so a 22:30 setting still fires (22:15–22:30) before quiet hours. */
export const LATEST_WINDOW_START_MIN = QUIET_START_MIN - JOB_WINDOW_MIN;

/** `HH:mm` → minutes, defaulting to 21:00 and clamped into 07:00–22:15. */
export function reminderMinutes(time: unknown): number {
  const m = typeof time === 'string' ? TIME_RE.exec(time) : null;
  const mins = m ? Number(m[1]) * 60 + Number(m[2]) : 21 * 60;
  return Math.min(LATEST_WINDOW_START_MIN, Math.max(QUIET_END_MIN, mins));
}

export function isQuietTime(localMinutes: number): boolean {
  return localMinutes >= QUIET_START_MIN || localMinutes < QUIET_END_MIN;
}

/** True when `localMinutes` is in `[reminder, reminder + 15)` and not quiet. */
export function isReminderDue(localMinutes: number, reminderTime: unknown): boolean {
  if (isQuietTime(localMinutes)) return false;
  const start = reminderMinutes(reminderTime);
  return localMinutes >= start && localMinutes < start + JOB_WINDOW_MIN;
}
