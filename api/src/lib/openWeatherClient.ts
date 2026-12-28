/**
 * OpenWeather client (P3): Geocoding + Current Weather Data. API-side only, so
 * the key never reaches the app (AGENT.md §6.7).
 *
 * - units=metric, 3 s timeout per call
 * - current weather cached in memory for 30 min per rounded `lat,lon` (2 dp)
 * - URLs are never logged (they carry the key)
 */

import type { WeatherSnapshot } from '../services/weather.js';
import type { Location } from './store.js';

export const WEATHER_TIMEOUT_MS = 3_000;
export const WEATHER_CACHE_TTL_MS = 30 * 60 * 1000;

const GEO_URL = 'https://api.openweathermap.org/geo/1.0/direct';
const CURRENT_URL = 'https://api.openweathermap.org/data/2.5/weather';

/** The provider is down, slow, rate-limited or not configured. */
export class ProviderUnavailableError extends Error {
  constructor(message = 'Weather provider unavailable.') {
    super(message);
    this.name = 'ProviderUnavailableError';
  }
}

export interface WeatherProvider {
  /** First geocoding match, or null when the city is unknown. */
  geocode(city: string): Promise<Location | null>;
  /** Current conditions; throws [ProviderUnavailableError] on any failure. */
  current(lat: number, lon: number): Promise<WeatherSnapshot>;
}

export interface OpenWeatherOptions {
  /** Read lazily so a missing key fails per request, never at boot. */
  apiKey: () => string;
  fetchImpl?: typeof fetch;
  now?: () => number;
  timeoutMs?: number;
  ttlMs?: number;
}

export const cacheKey = (lat: number, lon: number): string =>
  `${lat.toFixed(2)},${lon.toFixed(2)}`;

export function createOpenWeatherClient(options: OpenWeatherOptions): WeatherProvider {
  const fetchImpl = options.fetchImpl ?? fetch;
  const now = options.now ?? Date.now;
  const timeoutMs = options.timeoutMs ?? WEATHER_TIMEOUT_MS;
  const ttlMs = options.ttlMs ?? WEATHER_CACHE_TTL_MS;
  const cache = new Map<string, { at: number; value: WeatherSnapshot }>();

  async function getJson(base: string, params: Record<string, string>): Promise<unknown> {
    let key: string;
    try {
      key = options.apiKey();
    } catch {
      throw new ProviderUnavailableError('Weather provider is not configured.');
    }
    const url = new URL(base);
    for (const [k, v] of Object.entries(params)) url.searchParams.set(k, v);
    url.searchParams.set('appid', key);

    let res: Response;
    try {
      res = await fetchImpl(url, { signal: AbortSignal.timeout(timeoutMs) });
    } catch {
      throw new ProviderUnavailableError('Weather provider timed out or is unreachable.');
    }
    if (!res.ok) {
      throw new ProviderUnavailableError(`Weather provider answered ${res.status}.`);
    }
    try {
      return await res.json();
    } catch {
      throw new ProviderUnavailableError('Weather provider sent an unreadable response.');
    }
  }

  return {
    async geocode(city) {
      const body = await getJson(GEO_URL, { q: city, limit: '1' });
      if (!Array.isArray(body) || body.length === 0) return null;
      const first = body[0] as Record<string, unknown>;
      const lat = Number(first.lat);
      const lon = Number(first.lon);
      if (!Number.isFinite(lat) || !Number.isFinite(lon)) return null;
      return {
        city: typeof first.name === 'string' ? first.name : city,
        country: typeof first.country === 'string' ? first.country : '',
        lat,
        lon,
      };
    },

    async current(lat, lon) {
      const key = cacheKey(lat, lon);
      const hit = cache.get(key);
      if (hit && now() - hit.at < ttlMs) return hit.value;

      const body = (await getJson(CURRENT_URL, {
        lat: lat.toFixed(4),
        lon: lon.toFixed(4),
        units: 'metric',
      })) as { main?: { temp?: unknown }; weather?: { main?: unknown }[] };
      const tempC = Number(body.main?.temp);
      if (!Number.isFinite(tempC)) {
        throw new ProviderUnavailableError('Weather provider sent no temperature.');
      }
      const condition =
        typeof body.weather?.[0]?.main === 'string' ? body.weather[0].main : 'Unknown';
      const value: WeatherSnapshot = { tempC: Math.round(tempC * 10) / 10, condition };
      cache.set(key, { at: now(), value });
      return value;
    },
  };
}
