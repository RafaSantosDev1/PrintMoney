import { Router } from 'express';
import { ExpenseController } from '../controllers/expense.controller';
import {
  createExpenseSchema,
  expenseQuerySchema,
  idParamSchema,
  updateExpenseSchema,
} from '../validators/finance.validator';
import { validateRequest } from '../validators/validate.middleware';

export function createExpenseRouter(controller: ExpenseController): Router {
  const router = Router();

  router.get(
    '/',
    validateRequest({ query: expenseQuerySchema }),
    controller.listExpenses,
  );
  router.post(
    '/',
    validateRequest({ body: createExpenseSchema }),
    controller.createExpense,
  );
  router.put(
    '/:id',
    validateRequest({ params: idParamSchema, body: updateExpenseSchema }),
    controller.updateExpense,
  );
  router.delete(
    '/:id',
    validateRequest({ params: idParamSchema }),
    controller.deleteExpense,
  );

  return router;
}
