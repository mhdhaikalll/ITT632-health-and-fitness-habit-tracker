import type { Server } from 'node:http';

import { loadConfig } from './config.js';
import { createDefaultApp } from './app.js';
import { createLogger } from './lib/logger.js';

const env = loadConfig();
const logger = createLogger(env);

const app = createDefaultApp(env);

const server: Server = app.listen(env.PORT, () => {
  logger.info({ port: env.PORT, env: env.NODE_ENV }, 'vitalhabit api listening');
});

/** Graceful shutdown: stop accepting, drain in-flight, exit (PRD-03 §6). */
function shutdown(signal: string): void {
  logger.info({ signal }, 'shutting down');
  const timer = setTimeout(() => {
    logger.error('forced shutdown after timeout');
    process.exit(1);
  }, 10_000);
  timer.unref();

  server.close((err) => {
    if (err) {
      logger.error({ err }, 'error during shutdown');
      process.exit(1);
    }
    logger.info('shutdown complete');
    process.exit(0);
  });
}

process.on('SIGTERM', () => shutdown('SIGTERM'));
process.on('SIGINT', () => shutdown('SIGINT'));
