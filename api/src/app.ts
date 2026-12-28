import express, { type Express } from 'express';
import helmet from 'helmet';
import { pinoHttp } from 'pino-http';

import { requireSecret, type Env } from './config.js';
import { createFcmMessenger, type Messenger } from './lib/fcm.js';
import { createAdminSdk, type AdminSdk } from './lib/firebaseAdmin.js';
import { createFirestoreStore } from './lib/firestoreStore.js';
import { createLogger, type Logger } from './lib/logger.js';
import {
  createOpenWeatherClient,
  type WeatherProvider,
} from './lib/openWeatherClient.js';
import type { Store } from './lib/store.js';
import { createAuthMiddleware } from './middleware/auth.js';
import { createErrorHandler, notFoundHandler } from './middleware/errorEnvelope.js';
import { createRateLimiter } from './middleware/rateLimit.js';
import { requestId } from './middleware/requestId.js';
import { ROUTE_TABLE, createHealthRouter } from './routes/health.js';
import { createHandlers } from './routes/handlers.js';
import { mountRoutes } from './routes/index.js';

export interface AppDeps {
  env: Env;
  admin: AdminSdk;
  logger: Logger;
  /** Overrides the default 100/15min; 0 disables limiting (tests). */
  rateLimit?: { windowMs: number; limit: number } | false;
  /** Persistence port; defaults to Firestore via the Admin SDK. */
  store?: Store;
  /** P3 client; defaults to OpenWeather with the server-side key. */
  weather?: WeatherProvider;
  /** P1 FCM; defaults to the Admin SDK messaging client. */
  messenger?: Messenger;
  /** Clock (tests pin it). */
  now?: () => Date;
}

/**
 * Builds the Express app. Config values are read lazily through the injected
 * env so a missing secret never fails at startup (only the route that needs
 * it). Tests inject a fake [AdminSdk] — no test hits a real provider.
 */
export function createApp(deps: AppDeps): Express {
  const { admin, logger } = deps;
  const app = express();

  // Trust exactly one proxy hop (Render/Railway terminate TLS in front).
  app.set('trust proxy', 1);
  app.disable('x-powered-by');

  app.use(requestId);
  app.use(
    pinoHttp({
      logger,
      genReqId: (req) => (req as express.Request).id,
      serializers: {
        req: (req) => ({ id: req.id, method: req.method, url: req.url }),
        res: (res) => ({ statusCode: res.statusCode }),
      },
    }),
  );
  app.use(helmet());
  app.use(express.json({ limit: '10kb' }));

  // Public: /health only (API-01).
  app.use(createHealthRouter());

  // Cron routes are secret-protected, NOT ID-token protected (API-11), so they
  // are mounted before the token guard and never get the per-uid limiter
  // (a scheduler has no uid).
  const cronApi = express.Router();
  app.use('/api', cronApi);

  // Token-protected subtree: auth first, then the per-uid limiter. Mounting the
  // limiter here (never globally) means /health is unmetered and uidKey always
  // has a uid.
  const api = express.Router();
  const auth = createAuthMiddleware(admin);
  api.use(auth);
  if (deps.rateLimit !== false) {
    api.use(
      createRateLimiter(
        deps.rateLimit
          ? { windowMs: deps.rateLimit.windowMs, limit: deps.rateLimit.limit }
          : undefined,
      ),
    );
  }
  const handlers = createHandlers({
    env: deps.env,
    logger,
    now: deps.now ?? (() => new Date()),
    store: deps.store ?? createFirestoreStore(() => admin.firestore()),
    weather:
      deps.weather ??
      createOpenWeatherClient({
        apiKey: () => requireSecret(deps.env.OPENWEATHER_API_KEY, 'OPENWEATHER_API_KEY'),
      }),
    messenger: deps.messenger ?? createFcmMessenger(() => admin.messaging()),
  });
  mountRoutes(api, cronApi, ROUTE_TABLE, handlers);
  app.use('/api', api);

  app.use(notFoundHandler);
  app.use(createErrorHandler(logger));

  return app;
}

/** Convenience for `server.ts` and the integration harness. */
export function createDefaultApp(env: Env): Express {
  return createApp({
    env,
    admin: createAdminSdk(env),
    logger: createLogger(env),
  });
}
