import request from 'supertest';
import { describe, expect, it } from 'vitest';
import { createApp } from '../../src/app';
import { InMemoryDatabaseClient } from '../../src/config/database';
import { loadEnv } from '../../src/config/env';

describe('Health REST API', () => {
  const testEnv = loadEnv({
    NODE_ENV: 'test',
    PORT: '3000',
    CORS_ORIGIN: 'http://localhost:8080',
  });

  it('GET /api/v1/health returns 200 and consistent JSON envelope when DB is connected', async () => {
    const db = new InMemoryDatabaseClient();
    await db.connect();
    const app = createApp({ env: testEnv, db });

    const response = await request(app).get('/api/v1/health');

    expect(response.status).toBe(200);
    expect(response.body.success).toBe(true);
    expect(response.body.data.status).toBe('ok');
    expect(response.body.data.database.status).toBe('up');
  });

  it('GET /api/v1/health returns 503 when DB is disconnected', async () => {
    const db = new InMemoryDatabaseClient();
    const app = createApp({ env: testEnv, db });

    const response = await request(app).get('/api/v1/health');

    expect(response.status).toBe(503);
    expect(response.body.success).toBe(true);
    expect(response.body.data.status).toBe('degraded');
  });

  it('POST /api/v1/health/echo validates request body and returns 200 on valid payload', async () => {
    const db = new InMemoryDatabaseClient();
    await db.connect();
    const app = createApp({ env: testEnv, db });

    const response = await request(app)
      .post('/api/v1/health/echo')
      .send({ message: 'ping' });

    expect(response.status).toBe(200);
    expect(response.body.success).toBe(true);
    expect(response.body.data.message).toBe('ping');
  });

  it('POST /api/v1/health/echo returns 400 VALIDATION_ERROR on invalid payload', async () => {
    const db = new InMemoryDatabaseClient();
    await db.connect();
    const app = createApp({ env: testEnv, db });

    const response = await request(app)
      .post('/api/v1/health/echo')
      .send({ message: '' });

    expect(response.status).toBe(400);
    expect(response.body.success).toBe(false);
    expect(response.body.error.code).toBe('VALIDATION_ERROR');
  });

  it('returns 404 NOT_FOUND for unknown routes', async () => {
    const app = createApp({ env: testEnv });

    const response = await request(app).get('/api/v1/unknown-route');

    expect(response.status).toBe(404);
    expect(response.body.success).toBe(false);
    expect(response.body.error.code).toBe('NOT_FOUND');
  });
});
