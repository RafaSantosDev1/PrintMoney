import { Router } from 'express';
import { StatisticsController } from '../controllers/statistics.controller';
import { statisticsQuerySchema } from '../validators/finance.validator';
import { validateRequest } from '../validators/validate.middleware';

export function createStatisticsRouter(
  controller: StatisticsController,
): Router {
  const router = Router();

  router.get(
    '/summary',
    validateRequest({ query: statisticsQuerySchema }),
    controller.getSummary,
  );
  router.get(
    '/categories',
    validateRequest({ query: statisticsQuerySchema }),
    controller.getCategoryBreakdown,
  );
  router.get('/monthly', controller.getMonthlyEvolution);

  return router;
}
