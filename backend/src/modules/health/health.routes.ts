import { Router } from 'express';

import { buildHealthReport } from './health.service.js';

export const healthRouter: Router = Router();

/**
 * GET /api/health  (also exposed as GET /api/v1/health)
 */
healthRouter.get('/', (_req, res) => {
  res.setHeader('Cache-Control', 'no-store');
  res.status(200).json(buildHealthReport());
});
