import { Router } from 'express';
import { BudgetController } from '../controllers/budget.controller';
import { CategoryController } from '../controllers/category.controller';
import { ExpenseController } from '../controllers/expense.controller';
import { HealthController } from '../controllers/health.controller';
import { PersonController } from '../controllers/person.controller';
import { PreferenceController } from '../controllers/preference.controller';
import { ProfileController } from '../controllers/profile.controller';
import { StatisticsController } from '../controllers/statistics.controller';
import { resolveUserContext } from '../middlewares/user-context.middleware';
import { createBudgetRouter } from './budget.routes';
import { createCategoryRouter } from './category.routes';
import { createExpenseRouter } from './expense.routes';
import { createHealthRouter } from './health.routes';
import { createPersonRouter } from './person.routes';
import { createPreferenceRouter } from './preference.routes';
import { createProfileRouter } from './profile.routes';
import { createStatisticsRouter } from './statistics.routes';

export interface ApiRouterDependencies {
  healthController: HealthController;
  profileController?: ProfileController;
  personController?: PersonController;
  categoryController?: CategoryController;
  budgetController?: BudgetController;
  expenseController?: ExpenseController;
  preferenceController?: PreferenceController;
  statisticsController?: StatisticsController;
}

export function createApiRouter(deps: ApiRouterDependencies): Router {
  const router = Router();

  router.use('/health', createHealthRouter(deps.healthController));

  if (deps.profileController) {
    router.use(
      '/profile',
      resolveUserContext,
      createProfileRouter(deps.profileController),
    );
  }
  if (deps.personController) {
    router.use(
      '/persons',
      resolveUserContext,
      createPersonRouter(deps.personController),
    );
  }
  if (deps.categoryController) {
    router.use(
      '/categories',
      resolveUserContext,
      createCategoryRouter(deps.categoryController),
    );
  }
  if (deps.budgetController) {
    router.use(
      '/budgets',
      resolveUserContext,
      createBudgetRouter(deps.budgetController),
    );
  }
  if (deps.expenseController) {
    router.use(
      '/expenses',
      resolveUserContext,
      createExpenseRouter(deps.expenseController),
    );
  }
  if (deps.preferenceController) {
    router.use(
      '/preferences',
      resolveUserContext,
      createPreferenceRouter(deps.preferenceController),
    );
  }
  if (deps.statisticsController) {
    router.use(
      '/statistics',
      resolveUserContext,
      createStatisticsRouter(deps.statisticsController),
    );
  }

  return router;
}
