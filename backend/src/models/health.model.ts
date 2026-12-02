import { DatabaseHealthResult } from '../config/database';

export interface HealthStatus {
  status: 'ok' | 'degraded';
  service: string;
  environment: string;
  database: DatabaseHealthResult;
  timestamp: string;
}

export interface EchoPayload {
  message: string;
  receivedAt: string;
}
