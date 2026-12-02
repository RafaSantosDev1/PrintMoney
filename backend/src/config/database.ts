export interface DatabaseHealthResult {
  status: 'up' | 'down';
  engine: 'in-memory' | 'postgresql';
  latencyMs: number;
}

/**
 * Database abstraction decoupled from business services.
 *
 * When PostgreSQL is enabled, implement this interface using `pg.Pool`
 * and swap the factory output without changing controllers or services.
 */
export interface DatabaseClient {
  readonly engine: 'in-memory' | 'postgresql';
  connect(): Promise<void>;
  disconnect(): Promise<void>;
  healthCheck(): Promise<DatabaseHealthResult>;
}

export class InMemoryDatabaseClient implements DatabaseClient {
  public readonly engine = 'in-memory' as const;
  private connected = false;

  public async connect(): Promise<void> {
    this.connected = true;
  }

  public async disconnect(): Promise<void> {
    this.connected = false;
  }

  public async healthCheck(): Promise<DatabaseHealthResult> {
    const start = Date.now();
    return {
      status: this.connected ? 'up' : 'down',
      engine: this.engine,
      latencyMs: Date.now() - start,
    };
  }
}

export function createDatabaseClient(databaseUrl?: string): DatabaseClient {
  if (databaseUrl && databaseUrl.trim().length > 0) {
    // PostgreSQL adapter hook: install `pg` and return PostgresDatabaseClient here.
    throw new Error(
      'PostgreSQL DATABASE_URL detected, but PostgresDatabaseClient is not wired yet. ' +
        'Install `pg` and bind it in src/config/database.ts.',
    );
  }

  return new InMemoryDatabaseClient();
}
