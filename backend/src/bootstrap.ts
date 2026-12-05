import { createServer } from 'node:http';

import { createApp } from './app.js';
import { env } from './config/env.js';
import { logger } from './config/logger.js';
import { serializeError } from './config/logger.js';
import { API_PREFIX } from './config/service.js';
import { createSocketServer } from './websocket/index.js';

const SHUTDOWN_TIMEOUT_MS = 10_000;

function displayHost(host: string): string {
  return host === '0.0.0.0' || host === '::' ? 'localhost' : host;
}

export async function startServer(): Promise<void> {
  if (env.corsOrigins.length === 0) {
    logger.warn('No CORS origins configured; browser clients will be rejected (CORS_ORIGINS is empty)');
  }

  const app = createApp(env);
  const httpServer = createServer(app);
  const io = createSocketServer(httpServer, {
    allowedOrigins: env.corsOrigins,
    logger,
  });

  await new Promise<void>((resolve, reject) => {
    const onError = (error: Error): void => {
      reject(error);
    };
    httpServer.once('error', onError);
    httpServer.listen(env.port, env.host, () => {
      httpServer.off('error', onError);
      resolve();
    });
  });

  logger.info('ELFAN Core started', {
    url: `http://${displayHost(env.host)}:${env.port}`,
    health: `${API_PREFIX}/health`,
    websocket: '/socket.io',
    environment: env.nodeEnv,
    pid: process.pid,
  });

  let shuttingDown = false;

  const shutdown = async (signal: string): Promise<void> => {
    if (shuttingDown) {
      return;
    }
    shuttingDown = true;
    logger.info('Shutdown requested', { signal });

    const forceTimer = setTimeout(() => {
      logger.error('Graceful shutdown timed out; forcing exit', { timeoutMs: SHUTDOWN_TIMEOUT_MS });
      process.exit(1);
    }, SHUTDOWN_TIMEOUT_MS);
    forceTimer.unref();

    try {
      // io.close() disconnects clients and closes the underlying HTTP server.
      await new Promise<void>((resolve) => {
        io.close(() => resolve());
      });
      clearTimeout(forceTimer);
      logger.info('Shutdown complete');
      process.exit(0);
    } catch (error) {
      clearTimeout(forceTimer);
      logger.error('Shutdown failed', { error: serializeError(error) });
      process.exit(1);
    }
  };

  process.on('SIGINT', () => {
    void shutdown('SIGINT');
  });
  process.on('SIGTERM', () => {
    void shutdown('SIGTERM');
  });
  process.on('unhandledRejection', (reason) => {
    logger.error('Unhandled promise rejection', { error: serializeError(reason) });
  });
  process.on('uncaughtException', (error) => {
    logger.error('Uncaught exception', { error: serializeError(error) });
    void shutdown('uncaughtException');
  });
}
