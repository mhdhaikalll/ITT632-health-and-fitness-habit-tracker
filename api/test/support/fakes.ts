import type { Messenger, SendResult } from '../../src/lib/fcm.js';
import {
  ProviderUnavailableError,
  type WeatherProvider,
} from '../../src/lib/openWeatherClient.js';
import type {
  DailyDoc,
  Location,
  LogDoc,
  Profile,
  Store,
  WeatherStamp,
  WeeklyDoc,
} from '../../src/lib/store.js';
import type { WeatherSnapshot } from '../../src/services/weather.js';

/** In-memory [Store] with call counters (stands in for Firestore). */
export class MemoryStore implements Store {
  profiles = new Map<string, Profile>();
  logs = new Map<string, LogDoc[]>();
  daily = new Map<string, Map<string, DailyDoc>>();
  weekly = new Map<string, Map<string, WeeklyDoc>>();
  queries = 0;

  private sub<T>(m: Map<string, Map<string, T>>, uid: string): Map<string, T> {
    let s = m.get(uid);
    if (!s) {
      s = new Map();
      m.set(uid, s);
    }
    return s;
  }

  addLog(uid: string, log: Omit<LogDoc, 'id'> & { id?: string }): void {
    const list = this.logs.get(uid) ?? [];
    list.push({ id: log.id ?? `log-${list.length + 1}`, ...log });
    this.logs.set(uid, list);
  }

  async getProfile(uid: string) {
    const p = this.profiles.get(uid);
    return p ? structuredClone(p) : null;
  }
  async updateProfile(uid: string, patch: Partial<Profile>) {
    this.profiles.set(uid, { ...(this.profiles.get(uid) ?? {}), ...patch });
  }
  async getLogs(uid: string, from: string, to: string) {
    this.queries += 1;
    return (this.logs.get(uid) ?? []).filter((l) => l.dateKey >= from && l.dateKey <= to);
  }
  async getLogsByType(uid: string, types: readonly string[], from: string, to: string) {
    this.queries += 1;
    return (this.logs.get(uid) ?? []).filter(
      (l) => types.includes(l.type) && l.dateKey >= from && l.dateKey <= to,
    );
  }
  async getDaily(uid: string, date: string) {
    return this.sub(this.daily, uid).get(date) ?? null;
  }
  async getDailyRange(uid: string, from: string, to: string) {
    this.queries += 1;
    return [...this.sub(this.daily, uid).values()].filter(
      (d) => d.date >= from && d.date <= to,
    );
  }
  async setDaily(uid: string, date: string, doc: DailyDoc) {
    this.sub(this.daily, uid).set(date, doc);
  }
  async mergeDailyWeather(uid: string, date: string, weather: WeatherStamp) {
    const s = this.sub(this.daily, uid);
    s.set(date, { ...(s.get(date) ?? ({ date } as DailyDoc)), weather });
  }
  async getWeekly(uid: string, week: string) {
    return this.sub(this.weekly, uid).get(week) ?? null;
  }
  async mergeWeekly(uid: string, week: string, data: Record<string, unknown>) {
    const s = this.sub(this.weekly, uid);
    s.set(week, { ...(s.get(week) ?? {}), ...data });
  }
  async listReminderUsers() {
    this.queries += 1;
    return [...this.profiles.entries()]
      .filter(([, p]) => p.reminderEnabled === true)
      .map(([uid, profile]) => ({ uid, profile }));
  }
  async removeFcmTokens(uid: string, tokens: readonly string[]) {
    const p = this.profiles.get(uid);
    if (p) p.fcmTokens = (p.fcmTokens ?? []).filter((t) => !tokens.includes(t));
  }
}

/** Fake OpenWeather: set `snapshot` / `down` / `cities` per test. */
export class FakeWeather implements WeatherProvider {
  snapshot: WeatherSnapshot = { tempC: 28, condition: 'Clouds' };
  down = false;
  cities: Record<string, Location> = {
    'petaling jaya': { city: 'Petaling Jaya', country: 'MY', lat: 3.1073, lon: 101.6067 },
    'kuala lumpur': { city: 'Kuala Lumpur', country: 'MY', lat: 3.1478, lon: 101.6953 },
  };
  currentCalls = 0;

  async geocode(city: string) {
    if (this.down) throw new ProviderUnavailableError();
    return this.cities[city.toLowerCase()] ?? null;
  }
  async current() {
    this.currentCalls += 1;
    if (this.down) throw new ProviderUnavailableError();
    return this.snapshot;
  }
}

export class FakeMessenger implements Messenger {
  sent: string[][] = [];
  invalid: string[] = [];
  async sendReminder(tokens: readonly string[]): Promise<SendResult> {
    this.sent.push([...tokens]);
    const invalidTokens = tokens.filter((t) => this.invalid.includes(t));
    return { successCount: tokens.length - invalidTokens.length, invalidTokens };
  }
}
