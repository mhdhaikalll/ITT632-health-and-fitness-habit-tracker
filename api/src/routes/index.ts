import type { RequestHandler, Router } from 'express';

import { notImplemented, type RouteInfo } from './health.js';

/**
 * Mounts every protected route declared in [ROUTE_TABLE], splitting by auth mode
 * so the token guard is never applied to cron routes.
 *
 * - `token` routes go on the token router (mounted under `/api` behind auth).
 * - `cron` routes go on the cron router (mounted under `/api` **before** auth).
 *
 * Handlers come from `handlers.ts`, keyed `METHOD path`. A route without a
 * handler answers 501, so the auth contract stays testable for every entry.
 */
export function mountRoutes(
  tokenRouter: Router,
  cronRouter: Router,
  routes: readonly RouteInfo[],
  handlers: Record<string, RequestHandler[]> = {},
): void {
  for (const route of routes) {
    const target =
      route.auth === 'token' ? tokenRouter : route.auth === 'cron' ? cronRouter : null;
    if (!target) continue; // public routes are mounted by their own router
    const handler = handlers[`${route.method.toUpperCase()} ${route.path}`] ?? [
      notImplemented(),
    ];
    // Router is mounted at '/api', so drop that prefix from the table path.
    const path = route.path.startsWith('/api/') ? route.path.slice(4) : route.path;
    switch (route.method) {
      case 'get':
        target.get(path, ...handler);
        break;
      case 'post':
        target.post(path, ...handler);
        break;
      case 'put':
        target.put(path, ...handler);
        break;
    }
  }
}
