import cors, { CorsOptions } from 'cors';
import express, { Express } from 'express';
import helmet from 'helmet';
import { DatabaseClient, InMemoryDatabaseClient } from './config/database';
import { AppEnv, env as defaultEnv } from './config/env';
import { HealthController } from './controllers/health.controller';
import {
  errorMiddleware,
  notFoundMiddleware,
} from './middlewares/error.middleware';
import { DatabaseHealthRepository } from './repositories/health.repository';
import { createApiRouter } from './routes';
import { HealthService } from './services/health.service';

export interface CreateAppOptions {
  env?: AppEnv;
  db?: DatabaseClient;
}

function buildCorsOptions(appEnv: AppEnv): CorsOptions {
  if (appEnv.corsOrigins.length === 0) {
    return {
      origin: appEnv.NODE_ENV === 'development',
    };
  }

  return {
    origin(origin, callback) {
      // Allow non-browser clients (mobile apps, curl, Supertest) with no Origin header.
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
  const db = options.db ?? new InMemoryDatabaseClient();

  const healthRepository = new DatabaseHealthRepository(db);
  const healthService = new HealthService(healthRepository, appEnv.NODE_ENV);
  const healthController = new HealthController(healthService);

  const app = express();

  app.disable('x-powered-by');
  app.use(helmet());
  app.use(cors(buildCorsOptions(appEnv)));
  app.use(express.json({ limit: '1mb' }));

  app.use('/api/v1', createApiRouter({ healthController }));

  app.use(notFoundMiddleware);
  app.use(errorMiddleware);

  return app;
}
