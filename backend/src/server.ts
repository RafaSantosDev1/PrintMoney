import { createApp } from './app';
import { createDatabaseClient } from './config/database';
import { env } from './config/env';

async function bootstrap(): Promise<void> {
  const db = createDatabaseClient(env.DATABASE_URL);
  await db.connect();

  const app = createApp({ env, db });

  const server = app.listen(env.PORT, () => {
    console.log(
      `[print-money-api] listening on port ${env.PORT} (${env.NODE_ENV}, db=${db.engine})`,
    );
  });

  const shutdown = async (signal: string): Promise<void> => {
    console.log(`[print-money-api] received ${signal}, shutting down...`);
    server.close(async () => {
      await db.disconnect();
      process.exit(0);
    });
  };

  process.on('SIGINT', () => void shutdown('SIGINT'));
  process.on('SIGTERM', () => void shutdown('SIGTERM'));
}

bootstrap().catch((error) => {
  console.error('[print-money-api] failed to start server:', error);
  process.exit(1);
});
