import type { ErrorRequestHandler, RequestHandler } from 'express';
import { ZodError } from 'zod';

import { logger } from '../config/logger.js';
import { AppError } from '../shared/errors.js';

interface ErrorBody {
  error: {
    code: string;
    message: string;
    requestId: string;
    details?: unknown;
  };
}

function getHttpStatus(error: unknown): number | undefined {
  if (typeof error !== 'object' || error === null) {
    return undefined;
  }
  const candidate = error as { status?: unknown; statusCode?: unknown };
  const status = typeof candidate.status === 'number' ? candidate.status : candidate.statusCode;
  return typeof status === 'number' && status >= 400 && status <= 599 ? status : undefined;
}

function normalizeZodIssues(error: ZodError): Array<{ path: string; message: string }> {
  return error.issues.map((issue) => ({
    path: issue.path.map((segment) => String(segment)).join('.'),
    message: issue.message,
  }));
}

export const notFoundHandler: RequestHandler = (req, res) => {
  const body: ErrorBody = {
    error: {
      code: 'NOT_FOUND',
      message: `Cannot ${req.method} ${req.originalUrl}`,
      requestId: req.id,
    },
  };
  res.status(404).json(body);
};

/**
 * Centralized error handler. Must be registered last.
 *
 * Contract: { error: { code, message, requestId, details? } }
 */
export const errorHandler: ErrorRequestHandler = (error, req, res, next) => {
  if (res.headersSent) {
    next(error);
    return;
  }

  let statusCode = 500;
  let code = 'INTERNAL_ERROR';
  let message = 'Internal server error';
  let details: unknown;

  if (error instanceof ZodError) {
    statusCode = 400;
    code = 'VALIDATION_ERROR';
    message = 'Request validation failed';
    details = normalizeZodIssues(error);
  } else if (error instanceof AppError) {
    statusCode = error.statusCode;
    code = error.code;
    message = error.expose ? error.message : 'Internal server error';
    details = error.details;
  } else {
    const httpStatus = getHttpStatus(error);
    if (httpStatus !== undefined) {
      statusCode = httpStatus;
      code = httpStatus === 400 ? 'BAD_REQUEST' : 'REQUEST_REJECTED';
      message = error instanceof Error ? error.message : 'Request rejected';
    }
  }

  const body: ErrorBody = {
    error: {
      code,
      message,
      requestId: req.id,
      ...(details === undefined ? {} : { details }),
    },
  };

  if (statusCode >= 500) {
    logger.error('Unhandled request error', {
      requestId: req.id,
      method: req.method,
      path: req.originalUrl,
      error: error instanceof Error ? { name: error.name, message: error.message, stack: error.stack } : String(error),
    });
  }

  res.status(statusCode).json(body);
};
