import { Router } from 'express';

import { healthRouter } from '../modules/health/health.routes.js';
import { v1Router } from './v1.js';

/**
 * /api router.
 *
 * - `/api/health` is an unversioned operational endpoint (stable, for monitoring).
 * - `/api/v1/*` is the versioned surface used by ELFAN TV and ELFAN Admin.
 */
export const apiRouter: Router = Router();

apiRouter.use('/health', healthRouter);
apiRouter.use('/v1', v1Router);
