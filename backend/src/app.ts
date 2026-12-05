import cors from 'cors';
import express, { type Express } from 'express';
import helmet from 'helmet';

import { env, type AppEnv } from './config/env.js';
import { errorHandler, notFoundHandler } from './middleware/error-handler.js';
import { requestContext, requestLogger } from './middleware/request-context.js';
import { apiRouter } from './routes/index.js';
import { rootRouter } from './routes/root.js';
import { AppError } from './shared/errors.js';

/**
 * Builds the Express application.
 *
 * `app` is transport-only: it must not open ports or bind Socket.IO, so it can
 * be exercised by tests without side effects.
 */
export function createApp(appEnv: AppEnv = env): Express {
  const app = express();

  app.disable('x-powered-by');

  const allowedOrigins = new Set(appEnv.corsOrigins);

  // Request context comes first so every later rejection (including CORS and
  // body-parser failures) is logged with a correlation id.
  app.use(requestContext);
  app.use(requestLogger);

  app.use(
    helmet({
      // Audio/asset responses will be consumed by native apps and the admin SPA.
      crossOriginResourcePolicy: { policy: 'cross-origin' },
    }),
  );

  app.use(
    cors({
      origin(origin, callback) {
        // Native clients (Android TV / Flutter desktop) send no Origin header.
        if (origin === undefined || allowedOrigins.has(origin)) {
          callback(null, true);
          return;
        }
        callback(
          new AppError('Origin is not allowed by the CORS policy', {
            statusCode: 403,
            code: 'CORS_ORIGIN_DENIED',
          }),
        );
      },
      credentials: true,
      methods: ['GET', 'POST', 'PATCH', 'PUT', 'DELETE', 'OPTIONS'],
      allowedHeaders: ['Content-Type', 'Authorization', 'X-Device-Token', 'X-Request-Id'],
      exposedHeaders: ['X-Request-Id'],
      maxAge: 600,
    }),
  );

  app.use(express.json({ limit: '1mb' }));
  app.use(express.urlencoded({ extended: false, limit: '1mb' }));

  app.use('/', rootRouter);
  app.use('/api', apiRouter);

  app.use(notFoundHandler);
  app.use(errorHandler);

  return app;
}
