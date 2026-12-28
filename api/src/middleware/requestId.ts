import { randomUUID } from 'node:crypto';
import type { NextFunction, Request, Response } from 'express';

declare global {
  // eslint-disable-next-line @typescript-eslint/no-namespace
  namespace Express {
    interface Request {
      /** Correlation id, echoed as `x-request-id`. */
      id: string;
      /** Verified caller uid. Set only by the auth middleware. */
      uid?: string;
    }
  }
}

/** Assigns a request id, honouring an inbound `x-request-id` when present. */
export function requestId(req: Request, res: Response, next: NextFunction): void {
  const inbound = req.header('x-request-id');
  req.id = inbound && inbound.length <= 128 ? inbound : randomUUID();
  res.setHeader('x-request-id', req.id);
  next();
}
