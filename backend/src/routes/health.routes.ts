import { Router } from 'express';
import { HealthController } from '../controllers/health.controller';
import { echoBodySchema } from '../validators/health.validator';
import { validateRequest } from '../validators/validate.middleware';

export function createHealthRouter(controller: HealthController): Router {
  const router = Router();

  router.get('/', controller.getHealth);
  router.post(
    '/echo',
    validateRequest({ body: echoBodySchema }),
    controller.echo,
  );

  return router;
}
