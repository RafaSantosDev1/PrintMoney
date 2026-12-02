import { Router } from 'express';
import { HealthController } from '../controllers/health.controller';
import { createHealthRouter } from './health.routes';

export interface ApiRouterDependencies {
  healthController: HealthController;
}

export function createApiRouter(deps: ApiRouterDependencies): Router {
  const router = Router();

  router.use('/health', createHealthRouter(deps.healthController));

  return router;
}
