import { Router } from 'express';

import { env } from '../config/env.js';
import { API_PREFIX, API_VERSION, SERVICE_NAME, SERVICE_VERSION } from '../config/service.js';

export const rootRouter: Router = Router();

/**
 * GET / — service discovery document (no secrets).
 */
rootRouter.get('/', (_req, res) => {
  res.status(200).json({
    service: SERVICE_NAME,
    version: SERVICE_VERSION,
    status: 'running',
    environment: env.nodeEnv,
    timestamp: new Date().toISOString(),
    endpoints: {
      health: `${API_PREFIX}/health`,
      api: `${API_PREFIX}/${API_VERSION}`,
      apiHealth: `${API_PREFIX}/${API_VERSION}/health`,
    },
  });
});
