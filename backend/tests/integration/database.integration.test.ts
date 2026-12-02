import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { InMemoryDatabaseClient } from '../../src/config/database';
import { DatabaseHealthRepository } from '../../src/repositories/health.repository';

describe('Database integration (DatabaseClient -> DatabaseHealthRepository)', () => {
  const db = new InMemoryDatabaseClient();
  const repository = new DatabaseHealthRepository(db);

  beforeAll(async () => {
    await db.connect();
  });

  afterAll(async () => {
    await db.disconnect();
  });

  it('reports database as up while connected', async () => {
    const health = await repository.getDatabaseHealth();

    expect(health.status).toBe('up');
    expect(health.engine).toBe('in-memory');
    expect(health.latencyMs).toBeGreaterThanOrEqual(0);
  });

  it('reports database as down after disconnect', async () => {
    const isolatedDb = new InMemoryDatabaseClient();
    const isolatedRepo = new DatabaseHealthRepository(isolatedDb);

    await isolatedDb.connect();
    await isolatedDb.disconnect();

    const health = await isolatedRepo.getDatabaseHealth();
    expect(health.status).toBe('down');
  });
});
