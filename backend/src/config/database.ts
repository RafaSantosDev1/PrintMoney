import { PrismaClient } from '@prisma/client';

export interface DatabaseHealthResult {
  status: 'up' | 'down';
  engine: 'in-memory' | 'sqlite' | 'postgresql';
  latencyMs: number;
}

/**
 * Database abstraction decoupled from business services.
 * Currently backed by Prisma + SQLite; changing Prisma's datasource
 * provider to "postgresql" migrates the persistence layer seamlessly.
 */
export interface DatabaseClient {
  readonly engine: 'in-memory' | 'sqlite' | 'postgresql';
  readonly prisma?: PrismaClient;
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

export class PrismaDatabaseClient implements DatabaseClient {
  public readonly engine: 'sqlite' | 'postgresql';
  public readonly prisma: PrismaClient;

  constructor(databaseUrl?: string) {
    const resolvedUrl = databaseUrl ?? process.env.DATABASE_URL ?? 'file:./dev.db';
    this.engine = resolvedUrl.startsWith('postgres') ? 'postgresql' : 'sqlite';
    this.prisma = new PrismaClient({
      datasources: {
        db: { url: resolvedUrl },
      },
    });
  }

  public async connect(): Promise<void> {
    await this.prisma.$connect();
  }

  public async disconnect(): Promise<void> {
    await this.prisma.$disconnect();
  }

  public async healthCheck(): Promise<DatabaseHealthResult> {
    const start = Date.now();
    try {
      await this.prisma.$queryRaw`SELECT 1`;
      return {
        status: 'up',
        engine: this.engine,
        latencyMs: Date.now() - start,
      };
    } catch {
      return {
        status: 'down',
        engine: this.engine,
        latencyMs: Date.now() - start,
      };
    }
  }
}

export function createDatabaseClient(databaseUrl?: string): DatabaseClient {
  return new PrismaDatabaseClient(databaseUrl);
}
