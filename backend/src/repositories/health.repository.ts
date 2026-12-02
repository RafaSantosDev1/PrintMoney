import { DatabaseClient, DatabaseHealthResult } from '../config/database';

/**
 * Data-access contract for health/database diagnostics.
 * Isolates persistence concerns from business services.
 */
export interface HealthRepository {
  getDatabaseHealth(): Promise<DatabaseHealthResult>;
}

export class DatabaseHealthRepository implements HealthRepository {
  constructor(private readonly db: DatabaseClient) {}

  public async getDatabaseHealth(): Promise<DatabaseHealthResult> {
    return this.db.healthCheck();
  }
}
