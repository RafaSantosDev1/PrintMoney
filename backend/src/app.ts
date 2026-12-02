import cors, { CorsOptions } from 'cors';
import express, { Express } from 'express';
import helmet from 'helmet';
import { DatabaseClient, InMemoryDatabaseClient } from './config/database';
import { AppEnv, env as defaultEnv } from './config/env';
import { BudgetController } from './controllers/budget.controller';
import { CategoryController } from './controllers/category.controller';
import { ExpenseController } from './controllers/expense.controller';
import { HealthController } from './controllers/health.controller';
import { PersonController } from './controllers/person.controller';
import { PreferenceController } from './controllers/preference.controller';
import { ProfileController } from './controllers/profile.controller';
import { StatisticsController } from './controllers/statistics.controller';
import {
  errorMiddleware,
  notFoundMiddleware,
} from './middlewares/error.middleware';
import { BudgetRepository } from './repositories/budget.repository';
import { CategoryRepository } from './repositories/category.repository';
import { ExpenseRepository } from './repositories/expense.repository';
import { DatabaseHealthRepository } from './repositories/health.repository';
import { PersonRepository } from './repositories/person.repository';
import { PreferenceRepository } from './repositories/preference.repository';
import { ProfileRepository } from './repositories/profile.repository';
import { StatisticsRepository } from './repositories/statistics.repository';
import { UserBootstrapRepository } from './repositories/user-bootstrap.repository';
import { ApiRouterDependencies, createApiRouter } from './routes';
import { BudgetService } from './services/budget.service';
import { CategoryService } from './services/category.service';
import { ExpenseService } from './services/expense.service';
import { HealthService } from './services/health.service';
import { PersonService } from './services/person.service';
import { PreferenceService } from './services/preference.service';
import { ProfileService } from './services/profile.service';
import { StatisticsService } from './services/statistics.service';

export interface CreateAppOptions {
  env?: AppEnv;
  db?: DatabaseClient;
}

function buildCorsOptions(appEnv: AppEnv): CorsOptions {
  if (appEnv.corsOrigins.length === 0) {
    return {
      origin: appEnv.NODE_ENV !== 'production',
    };
  }

  return {
    origin(origin, callback) {
      if (!origin || appEnv.corsOrigins.includes(origin)) {
        callback(null, true);
        return;
      }
      callback(new Error('Origin not allowed by CORS policy.'));
    },
    credentials: true,
  };
}

export function createApp(options: CreateAppOptions = {}): Express {
  const appEnv = options.env ?? defaultEnv;
  const db: DatabaseClient = options.db ?? new InMemoryDatabaseClient();

  const healthRepository = new DatabaseHealthRepository(db);
  const healthService = new HealthService(healthRepository, appEnv.NODE_ENV);
  const healthController = new HealthController(healthService);

  const routerDeps: ApiRouterDependencies = {
    healthController,
  };

  if (db.prisma) {
    const prisma = db.prisma;
    const bootstrap = new UserBootstrapRepository(prisma);

    const profileRepo = new ProfileRepository(prisma, bootstrap);
    const personRepo = new PersonRepository(prisma, bootstrap);
    const budgetRepo = new BudgetRepository(prisma, bootstrap);
    const categoryRepo = new CategoryRepository(prisma, bootstrap);
    const expenseRepo = new ExpenseRepository(prisma, bootstrap);
    const preferenceRepo = new PreferenceRepository(prisma, bootstrap);
    const statisticsRepo = new StatisticsRepository(prisma, bootstrap);

    routerDeps.profileController = new ProfileController(
      new ProfileService(profileRepo),
    );
    routerDeps.personController = new PersonController(
      new PersonService(personRepo),
    );
    routerDeps.categoryController = new CategoryController(
      new CategoryService(categoryRepo, budgetRepo),
    );
    routerDeps.budgetController = new BudgetController(
      new BudgetService(budgetRepo),
    );
    routerDeps.expenseController = new ExpenseController(
      new ExpenseService(expenseRepo, categoryRepo, personRepo),
    );
    routerDeps.preferenceController = new PreferenceController(
      new PreferenceService(preferenceRepo),
    );
    routerDeps.statisticsController = new StatisticsController(
      new StatisticsService(statisticsRepo),
    );
  }

  const app = express();

  app.disable('x-powered-by');
  app.use(helmet());
  app.use(cors(buildCorsOptions(appEnv)));
  app.use(express.json({ limit: '1mb' }));

  const apiRouter = createApiRouter(routerDeps);
  app.use('/api', apiRouter);
  app.use('/api/v1', apiRouter);

  app.use(notFoundMiddleware);
  app.use(errorMiddleware);

  return app;
}
