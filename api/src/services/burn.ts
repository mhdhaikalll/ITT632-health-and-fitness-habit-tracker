/**
 * Workout burn (PRD-00 §6.4, PRD-03 §4.6): `kcal = MET × weightKg × hours`.
 *
 * MET values follow the 2011 Compendium of Physical Activities (Ainsworth et
 * al.). Compendium codes are listed for the report; the team must confirm each
 * against the published compendium before submission (see docs/DECISIONS.md).
 */

export const ACTIVITIES = [
  'walking',
  'jogging',
  'running',
  'cycling',
  'swimming',
  'strength',
  'yoga',
  'hiit',
  'badminton',
  'football',
  'other',
] as const;

export type Activity = (typeof ACTIVITIES)[number];

export interface MetEntry {
  met: number;
  /** 2011 Compendium code and description (for the report). */
  compendium: string;
}

export const MET_TABLE: Record<Activity, MetEntry> = {
  walking: { met: 3.5, compendium: '17190 walking, 2.8–3.2 mph, level, moderate pace' },
  jogging: { met: 7.0, compendium: '12020 jogging, general' },
  running: { met: 9.8, compendium: '12050 running, 6 mph (10 min/mile)' },
  cycling: {
    met: 8.0,
    compendium: '01040 bicycling, 12–13.9 mph, leisure, moderate effort',
  },
  swimming: {
    met: 5.8,
    compendium: '18310 swimming laps, freestyle, slow, light/moderate',
  },
  strength: {
    met: 3.5,
    compendium: '02050 resistance training, multiple exercises, 8–15 reps',
  },
  yoga: { met: 2.5, compendium: '02150 yoga, Hatha' },
  hiit: { met: 8.0, compendium: '02040 circuit training, vigorous, minimal rest' },
  badminton: {
    met: 5.5,
    compendium: '15030 badminton, social singles and doubles, general',
  },
  football: { met: 7.0, compendium: '15610 soccer, casual, general' },
  other: { met: 4.0, compendium: 'VitalHabit default for unlisted moderate activity' },
};

export function isActivity(value: unknown): value is Activity {
  return typeof value === 'string' && (ACTIVITIES as readonly string[]).includes(value);
}

export interface BurnResult {
  activity: Activity;
  met: number;
  durationMin: number;
  kcalBurned: number;
}

export function computeBurn(
  activity: Activity,
  durationMin: number,
  weightKg: number,
): BurnResult {
  const { met } = MET_TABLE[activity];
  return {
    activity,
    met,
    durationMin,
    kcalBurned: Math.round(met * weightKg * (durationMin / 60)),
  };
}
