import { EchoPayload, HealthStatus } from '../models/health.model';
import { HealthRepository } from '../repositories/health.repository';

export class HealthService {
  constructor(
    private readonly healthRepository: HealthRepository,
    private readonly environment: string,
  ) {}

  public async getHealthStatus(): Promise<HealthStatus> {
    const database = await this.healthRepository.getDatabaseHealth();

    return {
      status: database.status === 'up' ? 'ok' : 'degraded',
      service: 'print-money-api',
      environment: this.environment,
      database,
      timestamp: new Date().toISOString(),
    };
  }

  public createEcho(message: string): EchoPayload {
    return {
      message,
      receivedAt: new Date().toISOString(),
    };
  }
}
