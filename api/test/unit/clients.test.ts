import type { Messaging } from 'firebase-admin/messaging';
import { describe, expect, it } from 'vitest';

import { createFcmMessenger, REMINDER_MESSAGE } from '../../src/lib/fcm.js';
import {
  ProviderUnavailableError,
  cacheKey,
  createOpenWeatherClient,
} from '../../src/lib/openWeatherClient.js';
import {
  isQuietTime,
  isReminderDue,
  reminderMinutes,
} from '../../src/services/reminders.js';

/** A fetch fake that records URLs and replays queued responses. No network. */
function fakeFetch(responses: (Response | Error)[]) {
  const urls: URL[] = [];
  const impl = (async (input: string | URL | Request) => {
    urls.push(new URL(String(input)));
    const next = responses.shift();
    if (!next) throw new Error('no more responses');
    if (next instanceof Error) throw next;
    return next;
  }) as typeof fetch;
  return { impl, urls };
}

const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { 'content-type': 'application/json' },
  });

describe('OpenWeather client (P3)', () => {
  it('geocodes with limit=1 and maps the first result', async () => {
    const f = fakeFetch([
      json([{ name: 'Petaling Jaya', country: 'MY', lat: 3.1, lon: 101.6 }]),
    ]);
    const client = createOpenWeatherClient({ apiKey: () => 'k', fetchImpl: f.impl });
    expect(await client.geocode('Petaling Jaya')).toEqual({
      city: 'Petaling Jaya',
      country: 'MY',
      lat: 3.1,
      lon: 101.6,
    });
    expect(f.urls[0]!.pathname).toBe('/geo/1.0/direct');
    expect(f.urls[0]!.searchParams.get('limit')).toBe('1');
    expect(f.urls[0]!.searchParams.get('appid')).toBe('k');
  });

  it('returns null for no match or junk coordinates', async () => {
    const f = fakeFetch([json([]), json([{ name: 'X', lat: 'a', lon: 1 }])]);
    const client = createOpenWeatherClient({ apiKey: () => 'k', fetchImpl: f.impl });
    expect(await client.geocode('Atlantis')).toBeNull();
    expect(await client.geocode('X')).toBeNull();
  });

  it('fetches metric current weather and caches 30 min per rounded lat,lon', async () => {
    let t = 0;
    const f = fakeFetch([
      json({ main: { temp: 33.44 }, weather: [{ main: 'Clouds' }] }),
      json({ main: { temp: 25 }, weather: [{ main: 'Rain' }] }),
    ]);
    const client = createOpenWeatherClient({
      apiKey: () => 'k',
      fetchImpl: f.impl,
      now: () => t,
    });
    expect(await client.current(3.1073, 101.6067)).toEqual({
      tempC: 33.4,
      condition: 'Clouds',
    });
    t = 29 * 60 * 1000;
    expect(await client.current(3.1051, 101.6051)).toEqual({
      tempC: 33.4,
      condition: 'Clouds',
    });
    expect(f.urls).toHaveLength(1);
    expect(f.urls[0]!.searchParams.get('units')).toBe('metric');
    t = 31 * 60 * 1000;
    expect(await client.current(3.1073, 101.6067)).toEqual({
      tempC: 25,
      condition: 'Rain',
    });
    expect(f.urls).toHaveLength(2);
    expect(cacheKey(3.1073, 101.6067)).toBe('3.11,101.61');
  });

  it.each([
    ['timeout / network', new Error('aborted')],
    ['5xx', json({}, 503)],
    ['429', json({}, 429)],
    ['bad json', new Response('not json', { status: 200 })],
    ['no temperature', json({ main: {} })],
  ])('throws ProviderUnavailableError on %s', async (_label, response) => {
    const f = fakeFetch([response]);
    const client = createOpenWeatherClient({ apiKey: () => 'k', fetchImpl: f.impl });
    await expect(client.current(1, 1)).rejects.toBeInstanceOf(ProviderUnavailableError);
  });

  it('treats a missing key as unavailable without calling out', async () => {
    const f = fakeFetch([]);
    const client = createOpenWeatherClient({
      apiKey: () => {
        throw new Error('OPENWEATHER_API_KEY is not set');
      },
      fetchImpl: f.impl,
    });
    await expect(client.geocode('KL')).rejects.toBeInstanceOf(ProviderUnavailableError);
    expect(f.urls).toHaveLength(0);
  });

  it('defaults the condition when missing', async () => {
    const f = fakeFetch([json({ main: { temp: 20 } })]);
    const client = createOpenWeatherClient({ apiKey: () => 'k', fetchImpl: f.impl });
    expect((await client.current(1, 1)).condition).toBe('Unknown');
  });
});

describe('FCM messenger (P1)', () => {
  it('sends the reminder and reports unregistered tokens', async () => {
    const calls: unknown[] = [];
    const messaging = {
      async sendEachForMulticast(msg: unknown) {
        calls.push(msg);
        return {
          successCount: 1,
          failureCount: 2,
          responses: [
            { success: true },
            {
              success: false,
              error: { code: 'messaging/registration-token-not-registered' },
            },
            { success: false, error: { code: 'messaging/internal-error' } },
          ],
        };
      },
    } as unknown as Messaging;
    const m = createFcmMessenger(() => messaging);
    const res = await m.sendReminder(['a', 'b', 'c']);
    expect(res).toEqual({ successCount: 1, invalidTokens: ['b'] });
    expect(calls[0]).toMatchObject({
      tokens: ['a', 'b', 'c'],
      notification: { title: REMINDER_MESSAGE.title, body: REMINDER_MESSAGE.body },
      data: { route: '/log' },
    });
    expect(await m.sendReminder([])).toEqual({ successCount: 0, invalidTokens: [] });
  });
});

describe('reminder timing (PRD-02 §1.5)', () => {
  it('defaults to 21:00 and clamps into 07:00–22:15 (window ends by 22:30)', () => {
    expect(reminderMinutes(undefined)).toBe(21 * 60);
    expect(reminderMinutes('bad')).toBe(21 * 60);
    expect(reminderMinutes('06:00')).toBe(7 * 60);
    expect(reminderMinutes('23:45')).toBe(22 * 60 + 15);
    expect(reminderMinutes('22:30')).toBe(22 * 60 + 15);
    expect(reminderMinutes('08:15')).toBe(8 * 60 + 15);
  });

  it('is due only inside the 15-minute window outside quiet hours', () => {
    expect(isReminderDue(21 * 60, '21:00')).toBe(true);
    expect(isReminderDue(21 * 60 + 14, '21:00')).toBe(true);
    expect(isReminderDue(21 * 60 + 15, '21:00')).toBe(false);
    expect(isReminderDue(20 * 60 + 59, '21:00')).toBe(false);
    expect(isReminderDue(22 * 60 + 20, '22:30')).toBe(true);
    expect(isReminderDue(22 * 60 + 30, '22:30')).toBe(false); // quiet starts at 22:30
    expect(isQuietTime(6 * 60 + 59)).toBe(true);
    expect(isQuietTime(7 * 60)).toBe(false);
  });
});

describe('loadServiceAccount', () => {
  const key = JSON.stringify({ type: 'service_account', project_id: 'demo' });

  it('accepts the JSON text', async () => {
    const { loadServiceAccount } = await import('../../src/lib/firebaseAdmin.js');
    expect(loadServiceAccount(key)).toMatchObject({ project_id: 'demo' });
  });

  it('reads a key file path', async () => {
    const { loadServiceAccount } = await import('../../src/lib/firebaseAdmin.js');
    expect(loadServiceAccount('key.json', () => key)).toMatchObject({
      project_id: 'demo',
    });
  });

  it('fails clearly, without echoing the value', async () => {
    const { loadServiceAccount } = await import('../../src/lib/firebaseAdmin.js');
    const missing = (): string => {
      throw new Error('ENOENT secret-path');
    };
    expect(() => loadServiceAccount('nope.json', missing)).toThrow(/key file path/);
    expect(() => loadServiceAccount('nope.json', missing)).not.toThrow(/secret-path/);
    expect(() => loadServiceAccount('{broken')).toThrow(/valid JSON/);
    expect(() => loadServiceAccount('  ')).toThrow(/not set/);
  });
});
