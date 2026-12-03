import { execSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import request from 'supertest';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { createApp } from '../../src/app';
import { PrismaDatabaseClient } from '../../src/config/database';
import { loadEnv } from '../../src/config/env';

const backendRoot = path.resolve(__dirname, '../..');
const prismaBin = path.resolve(
  backendRoot,
  process.platform === 'win32'
    ? 'node_modules/.bin/prisma.cmd'
    : 'node_modules/.bin/prisma',
);
const testDbPath = path.resolve(__dirname, '../../prisma/test-api.db');
const testDbUrl = `file:${testDbPath.replace(/\\/g, '/')}`;

describe('Finance REST API (SQLite + Prisma)', () => {
  let db: PrismaDatabaseClient | undefined;
  let app: ReturnType<typeof createApp>;

  beforeAll(async () => {
    if (fs.existsSync(testDbPath)) {
      fs.rmSync(testDbPath, { force: true });
    }

    execSync(`"${prismaBin}" db push --skip-generate`, {
      cwd: backendRoot,
      env: { ...process.env, DATABASE_URL: testDbUrl },
      stdio: 'pipe',
    });

    db = new PrismaDatabaseClient(testDbUrl);
    await db.connect();

    app = createApp({
      env: loadEnv({ NODE_ENV: 'test', PORT: '3000', DATABASE_URL: testDbUrl }),
      db,
    });
  }, 60000);

  afterAll(async () => {
    await db?.disconnect();
    if (fs.existsSync(testDbPath)) {
      fs.rmSync(testDbPath, { force: true });
    }
  });

  it('GET /api/profile and PUT /api/profile manage profile data', async () => {
    const initial = await request(app)
      .get('/api/profile')
      .set('x-user-id', 'user-alpha');

    expect(initial.status).toBe(200);
    expect(initial.body.success).toBe(true);
    expect(initial.body.data.personsCount).toBe(1);

    const updated = await request(app)
      .put('/api/profile')
      .set('x-user-id', 'user-alpha')
      .send({
        name: 'Rafael Silva',
        subtitle: 'Orçamento Familiar',
        monthlyReferenceDay: 5,
      });

    expect(updated.status).toBe(200);
    expect(updated.body.data.name).toBe('Rafael Silva');
    expect(updated.body.data.monthlyReferenceDay).toBe(5);
  });

  it('CRUD /api/persons supports add, update, delete, and protects last person', async () => {
    const listBefore = await request(app)
      .get('/api/persons')
      .set('x-user-id', 'user-persons');
    expect(listBefore.status).toBe(200);
    expect(listBefore.body.data).toHaveLength(1);

    const firstId = listBefore.body.data[0].id as string;
    const blockedDelete = await request(app)
      .delete(`/api/persons/${firstId}`)
      .set('x-user-id', 'user-persons');
    expect(blockedDelete.status).toBe(400);

    const created = await request(app)
      .post('/api/persons')
      .set('x-user-id', 'user-persons')
      .send({ name: 'Ana', role: 'Parceira' });
    expect(created.status).toBe(201);
    const createdId = created.body.data.id as string;

    const updated = await request(app)
      .put(`/api/persons/${createdId}`)
      .set('x-user-id', 'user-persons')
      .send({ name: 'Ana Maria', role: 'Familiar' });
    expect(updated.status).toBe(200);
    expect(updated.body.data.name).toBe('Ana Maria');

    const deleted = await request(app)
      .delete(`/api/persons/${createdId}`)
      .set('x-user-id', 'user-persons');
    expect(deleted.status).toBe(204);
  });

  it('CRUD /api/categories, /api/budgets, /api/expenses and /api/statistics compute real metrics', async () => {
    const userId = 'user-finance';

    // 1. Initial 10 categories
    const catsRes = await request(app)
      .get('/api/categories')
      .set('x-user-id', userId);
    expect(catsRes.status).toBe(200);
    expect(catsRes.body.data).toHaveLength(10);

    const foodCategory = catsRes.body.data.find(
      (c: { slug: string }) => c.slug === 'food',
    );
    expect(foodCategory).toBeDefined();

    // 2. Update category limit
    const updatedCat = await request(app)
      .put(`/api/categories/${foodCategory.id}`)
      .set('x-user-id', userId)
      .send({ budgetLimit: 200, warningThresholdPercent: 80 });
    expect(updatedCat.status).toBe(200);
    expect(updatedCat.body.data.budgetLimit).toBe(200);

    // 3. Create custom category & delete it later
    const customCat = await request(app)
      .post('/api/categories')
      .set('x-user-id', userId)
      .send({
        name: 'Animais',
        description: 'Ração e veterinário',
        icon: 'pets',
        colorHex: '#20B486',
        budgetLimit: 100,
      });
    expect(customCat.status).toBe(201);

    // 4. Update general budget
    const budgetsRes = await request(app)
      .get('/api/budgets')
      .set('x-user-id', userId);
    expect(budgetsRes.status).toBe(200);
    const generalBudgetId = budgetsRes.body.data[0].id as string;

    const updatedBudget = await request(app)
      .put(`/api/budgets/${generalBudgetId}`)
      .set('x-user-id', userId)
      .send({ totalLimit: 1500 });
    expect(updatedBudget.status).toBe(200);
    expect(updatedBudget.body.data.totalLimit).toBe(1500);

    // 5. Add person & register real expense
    const personRes = await request(app)
      .post('/api/persons')
      .set('x-user-id', userId)
      .send({ name: 'Carlos', role: 'Familiar' });
    const personId = personRes.body.data.id as string;

    const expRes = await request(app)
      .post('/api/expenses')
      .set('x-user-id', userId)
      .send({
        description: 'Supermercado semanal',
        amount: 170,
        categoryId: foodCategory.id,
        date: '2026-12-02T12:00:00.000Z',
        personId,
        notes: 'Compras do mês',
      });
    expect(expRes.status).toBe(201);
    expect(expRes.body.data.amount).toBe(170);
    expect(expRes.body.data.person.name).toBe('Carlos');
    const expenseId = expRes.body.data.id as string;

    // 6. Verify validation rejects negative/zero amount
    const invalidExp = await request(app)
      .post('/api/expenses')
      .set('x-user-id', userId)
      .send({
        description: 'Inválida',
        amount: -10,
        categoryId: foodCategory.id,
        date: '2026-12-02T12:00:00.000Z',
      });
    expect(invalidExp.status).toBe(400);
    expect(invalidExp.body.error.code).toBe('VALIDATION_ERROR');

    // 7. Verify category metrics reflect real expense (170 / 200 = 85% approaching)
    const catsAfter = await request(app)
      .get('/api/categories')
      .set('x-user-id', userId);
    const foodAfter = catsAfter.body.data.find(
      (c: { id: string }) => c.id === foodCategory.id,
    );
    expect(foodAfter.spentAmount).toBe(170);
    expect(foodAfter.remainingAmount).toBe(30);
    expect(foodAfter.usagePercent).toBe(85);
    expect(foodAfter.limitStatus).toBe('approaching');

    // 8. Verify statistics endpoints calculate from real expenses
    // Set monthly income and add a previous-month expense to verify growth, savings rate, daily avg, and forecast
    await request(app)
      .put('/api/profile')
      .set('x-user-id', userId)
      .send({
        name: 'Ana Silva',
        subtitle: 'Orçamento da família',
        monthlyReferenceDay: 5,
        monthlyIncome: 2000,
      });

    await request(app)
      .post('/api/expenses')
      .set('x-user-id', userId)
      .send({
        description: 'Supermercado mês anterior',
        amount: 100,
        categoryId: foodCategory.id,
        date: '2026-11-15T12:00:00.000Z',
      });

    const summaryRes = await request(app)
      .get('/api/statistics/summary?month=2026-12')
      .set('x-user-id', userId);
    expect(summaryRes.status).toBe(200);
    expect(summaryRes.body.data.totalExpenses).toBe(170);
    expect(summaryRes.body.data.generalBudgetLimit).toBe(1500);
    expect(summaryRes.body.data.remainingBudget).toBe(1330);
    expect(summaryRes.body.data.monthlyIncome).toBe(2000);
    expect(summaryRes.body.data.usesIncomeBase).toBe(true);
    expect(summaryRes.body.data.savedAmount).toBe(1830);
    expect(summaryRes.body.data.savingsRatePercent).toBe(91.5);
    expect(summaryRes.body.data.dailyAverageSpending).toBeGreaterThan(0);
    expect(summaryRes.body.data.monthlyForecast).toBeCloseTo(
      summaryRes.body.data.dailyAverageSpending * summaryRes.body.data.daysInMonth,
      1,
    );
    expect(summaryRes.body.data.topGrowingCategory).toMatchObject({
      categoryId: foodCategory.id,
      currentMonthSpent: 170,
      previousMonthSpent: 100,
      growthAmount: 70,
      growthPercent: 70,
    });

    const catStatsRes = await request(app)
      .get('/api/statistics/categories?month=2026-12')
      .set('x-user-id', userId);
    expect(catStatsRes.status).toBe(200);
    const foodStat = catStatsRes.body.data.find(
      (c: { categoryId: string }) => c.categoryId === foodCategory.id,
    );
    expect(foodStat.spentAmount).toBe(170);
    expect(foodStat.sharePercent).toBe(100);

    const monthlyRes = await request(app)
      .get('/api/statistics/monthly')
      .set('x-user-id', userId);
    expect(monthlyRes.status).toBe(200);
    expect(monthlyRes.body.data).toEqual([
      { month: '2026-11', totalExpenses: 100, expenseCount: 1 },
      { month: '2026-12', totalExpenses: 170, expenseCount: 1 },
    ]);

    // 9. Verify user isolation: another user cannot access or delete userId's expense
    const otherUserDelete = await request(app)
      .delete(`/api/expenses/${expenseId}`)
      .set('x-user-id', 'other-user');
    expect(otherUserDelete.status).toBe(404);

    // 10. Update and delete expense
    const updatedExp = await request(app)
      .put(`/api/expenses/${expenseId}`)
      .set('x-user-id', userId)
      .send({ amount: 185 });
    expect(updatedExp.status).toBe(200);
    expect(updatedExp.body.data.amount).toBe(185);

    const deletedExp = await request(app)
      .delete(`/api/expenses/${expenseId}`)
      .set('x-user-id', userId);
    expect(deletedExp.status).toBe(204);

    // 11. Delete custom category
    const delCat = await request(app)
      .delete(`/api/categories/${customCat.body.data.id}`)
      .set('x-user-id', userId);
    expect(delCat.status).toBe(204);
  });

  it('GET/PUT /api/preferences persists language, themeMode, and notification preferences', async () => {
    const userId = 'user-prefs';

    const updated = await request(app)
      .put('/api/preferences')
      .set('x-user-id', userId)
      .send({
        language: 'en',
        themeMode: 'dark',
        currencyCode: 'USD',
        currencySymbol: '$',
        notifications: {
          enabled: true,
          notifyOnApproach: true,
          notifyOnReach: false,
          notifyOnExceed: true,
          defaultWarningThreshold: 75,
        },
      });

    expect(updated.status).toBe(200);
    expect(updated.body.data.language).toBe('en');
    expect(updated.body.data.themeMode).toBe('dark');
    expect(updated.body.data.notifications.notifyOnReach).toBe(false);
    expect(updated.body.data.notifications.defaultWarningThreshold).toBe(75);

    const fetched = await request(app)
      .get('/api/preferences')
      .set('x-user-id', userId);
    expect(fetched.status).toBe(200);
    expect(fetched.body.data.language).toBe('en');
    expect(fetched.body.data.themeMode).toBe('dark');
  });

  it('DELETE /api/profile/data resets user records cleanly while preserving appearance themeMode', async () => {
    const userId = 'user-reset';

    await request(app)
      .put('/api/profile')
      .set('x-user-id', userId)
      .send({ name: 'Custom Name', subtitle: 'Sub', monthlyReferenceDay: 10 });

    await request(app)
      .put('/api/preferences')
      .set('x-user-id', userId)
      .send({ themeMode: 'dark' });

    const delRes = await request(app)
      .delete('/api/profile/data')
      .set('x-user-id', userId);
    expect(delRes.status).toBe(200);
    expect(delRes.body.data.deleted).toBe(true);

    const profileAfter = await request(app)
      .get('/api/profile')
      .set('x-user-id', userId);
    expect(profileAfter.body.data.name).toBe('Utilizador');
    expect(profileAfter.body.data.personsCount).toBe(1);

    const prefsAfter = await request(app)
      .get('/api/preferences')
      .set('x-user-id', userId);
    expect(prefsAfter.body.data.themeMode).toBe('dark');
  });
});
