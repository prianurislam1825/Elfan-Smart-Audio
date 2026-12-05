import { Router } from 'express';

import { API_PREFIX, API_VERSION } from '../config/service.js';
import { healthRouter } from '../modules/health/health.routes.js';

/**
 * Versioned API surface (v1).
 *
 * Every business module added in later phases is mounted here, so clients can
 * pin themselves to a stable contract: /api/v1/<module>.
 */
export const v1Router: Router = Router();

v1Router.get('/', (_req, res) => {
  res.status(200).json({
    version: API_VERSION,
    status: 'available',
    endpoints: [`${API_PREFIX}/${API_VERSION}/health`],
  });
});

v1Router.use('/health', healthRouter);
