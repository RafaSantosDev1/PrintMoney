import { describe, expect, it } from 'vitest';
import { DatabaseHealthResult } from '../../src/config/database';
import { HealthRepository } from '../../src/repositories/health.repository';
import { HealthService } from '../../src/services/health.service';

class StubHealthRepository implements HealthRepository {
  constructor(private readonly result: DatabaseHealthResult) {}

  public async getDatabaseHealth(): Promise<DatabaseHealthResult> {
    return this.result;
  }
}

describe('HealthService', () => {
  it('returns status ok when database is up', async () => {
    const repository = new StubHealthRepository({
      status: 'up',
      engine: 'in-memory',
      latencyMs: 1,
    });
    const service = new HealthService(repository, 'test');

    const result = await service.getHealthStatus();

    expect(result.status).toBe('ok');
    expect(result.environment).toBe('test');
    expect(result.database.status).toBe('up');
  });

  it('returns status degraded when database is down', async () => {
    const repository = new StubHealthRepository({
      status: 'down',
      engine: 'postgresql',
      latencyMs: 15,
    });
    const service = new HealthService(repository, 'production');

    const result = await service.getHealthStatus();

    expect(result.status).toBe('degraded');
    expect(result.database.engine).toBe('postgresql');
  });
});
