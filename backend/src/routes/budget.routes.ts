import { Router } from 'express';
import { BudgetController } from '../controllers/budget.controller';
import {
  createBudgetSchema,
  idParamSchema,
  updateBudgetSchema,
} from '../validators/finance.validator';
import { validateRequest } from '../validators/validate.middleware';

export function createBudgetRouter(controller: BudgetController): Router {
  const router = Router();

  router.get('/', controller.listBudgets);
  router.post(
    '/',
    validateRequest({ body: createBudgetSchema }),
    controller.createBudget,
  );
  router.put(
    '/:id',
    validateRequest({ params: idParamSchema, body: updateBudgetSchema }),
    controller.updateBudget,
  );

  return router;
}
