import { randomUUID } from 'node:crypto';

import type { RequestHandler } from 'express';

import { logger, type Logger } from '../config/logger.js';

declare global {
  namespace Express {
    interface Request {
      /** Correlation id for logs and error responses (also returned as X-Request-Id). */
      id: string;
      log: Logger;
    }
  }
}

const REQUEST_ID_PATTERN = /^[A-Za-z0-9._:-]{8,128}$/;

function resolveRequestId(headerValue: unknown): string {
  if (typeof headerValue === 'string' && REQUEST_ID_PATTERN.test(headerValue)) {
    return headerValue;
  }
  return randomUUID();
}

/**
 * Assigns a request id (honouring a well-formed inbound X-Request-Id) and a
 * request-scoped child logger.
 */
export const requestContext: RequestHandler = (req, res, next) => {
  const requestId = resolveRequestId(req.headers['x-request-id']);
  req.id = requestId;
  req.log = logger.child({ requestId });
  res.setHeader('X-Request-Id', requestId);
  next();
};

/** Logs one line per completed HTTP request. */
export const requestLogger: RequestHandler = (req, res, next) => {
  const startedAt = process.hrtime.bigint();

  res.on('finish', () => {
    const durationMs = Number(process.hrtime.bigint() - startedAt) / 1_000_000;
    const context = {
      method: req.method,
      path: req.originalUrl,
      status: res.statusCode,
      durationMs: Math.round(durationMs * 100) / 100,
    };

    if (res.statusCode >= 500) {
      req.log.error('HTTP request failed', context);
      return;
    }
    if (res.statusCode >= 400) {
      req.log.warn('HTTP request rejected', context);
      return;
    }
    req.log.info('HTTP request completed', context);
  });

  next();
};
