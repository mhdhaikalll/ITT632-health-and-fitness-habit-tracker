import {
  FieldPath,
  FieldValue,
  Timestamp,
  type DocumentData,
  type Firestore,
} from 'firebase-admin/firestore';

import type {
  DailyDoc,
  LogDoc,
  LogType,
  Profile,
  ServerProfilePatch,
  Store,
  WeatherStamp,
  WeeklyDoc,
} from './store.js';

/** Converts Firestore Timestamps (at any depth) to Dates. */
function revive<T>(value: unknown): T {
  if (value instanceof Timestamp) return value.toDate() as T;
  if (Array.isArray(value)) return value.map((v) => revive(v)) as T;
  if (value && typeof value === 'object') {
    const out: Record<string, unknown> = {};
    for (const [k, v] of Object.entries(value)) out[k] = revive(v);
    return out as T;
  }
  return value as T;
}

function toLog(id: string, data: DocumentData): LogDoc {
  const d = revive<Record<string, unknown>>(data);
  return {
    id,
    type: d.type as LogType,
    dateKey: String(d.dateKey),
    loggedAt: d.loggedAt instanceof Date ? d.loggedAt : new Date(0),
    value: (d.value as Record<string, unknown>) ?? {},
  };
}

/** The real P1 binding. `db` is resolved lazily so a missing credential fails per request. */
export function createFirestoreStore(db: () => Firestore): Store {
  const user = (uid: string) => db().collection('users').doc(uid);

  return {
    async getProfile(uid) {
      const snap = await user(uid).get();
      return snap.exists ? revive<Profile>(snap.data()) : null;
    },

    async updateProfile(uid, patch: ServerProfilePatch) {
      await user(uid).set(patch, { merge: true });
    },

    async getLogs(uid, from, to) {
      const snap = await user(uid)
        .collection('logs')
        .where('dateKey', '>=', from)
        .where('dateKey', '<=', to)
        .get();
      return snap.docs.map((d) => toLog(d.id, d.data()));
    },

    async getLogsByType(uid, types, from, to) {
      const snap = await user(uid)
        .collection('logs')
        .where('type', 'in', [...types])
        .where('dateKey', '>=', from)
        .where('dateKey', '<=', to)
        .get();
      return snap.docs.map((d) => toLog(d.id, d.data()));
    },

    async getDaily(uid, date) {
      const snap = await user(uid).collection('daily').doc(date).get();
      return snap.exists ? revive<DailyDoc>(snap.data()) : null;
    },

    async getDailyRange(uid, from, to) {
      const snap = await user(uid)
        .collection('daily')
        .where(FieldPath.documentId(), '>=', from)
        .where(FieldPath.documentId(), '<=', to)
        .get();
      return snap.docs.map((d) => revive<DailyDoc>(d.data()));
    },

    async setDaily(uid, date, doc: DailyDoc) {
      await user(uid).collection('daily').doc(date).set(doc);
    },

    async mergeDailyWeather(uid, date, weather: WeatherStamp) {
      await user(uid)
        .collection('daily')
        .doc(date)
        .set({ date, weather }, { merge: true });
    },

    async getWeekly(uid, week) {
      const snap = await user(uid).collection('weekly').doc(week).get();
      return snap.exists ? revive<WeeklyDoc>(snap.data()) : null;
    },

    async mergeWeekly(uid, week, data) {
      await user(uid).collection('weekly').doc(week).set(data, { merge: true });
    },

    async listReminderUsers() {
      const snap = await db()
        .collection('users')
        .where('reminderEnabled', '==', true)
        .get();
      return snap.docs.map((d) => ({ uid: d.id, profile: revive<Profile>(d.data()) }));
    },

    async removeFcmTokens(uid, tokens) {
      if (tokens.length === 0) return;
      await user(uid).update({ fcmTokens: FieldValue.arrayRemove(...tokens) });
    },
  };
}
