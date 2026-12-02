import { execSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { PrismaDatabaseClient } from '../../src/config/database';
import { CategoryRepository } from '../../src/repositories/category.repository';
import { ExpenseRepository } from '../../src/repositories/expense.repository';
import { PersonRepository } from '../../src/repositories/person.repository';
import { UserBootstrapRepository } from '../../src/repositories/user-bootstrap.repository';

const backendRoot = path.resolve(__dirname, '../..');
const prismaBin = path.resolve(
  backendRoot,
  process.platform === 'win32'
    ? 'node_modules/.bin/prisma.cmd'
    : 'node_modules/.bin/prisma',
);
const testDbPath = path.resolve(__dirname, '../../prisma/test-integration.db');
const testDbUrl = `file:${testDbPath.replace(/\\/g, '/')}`;

describe('Prisma SQLite Relational Integrity', () => {
  let db: PrismaDatabaseClient | undefined;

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
  }, 60000);

  afterAll(async () => {
    await db?.disconnect();
    if (fs.existsSync(testDbPath)) {
      fs.rmSync(testDbPath, { force: true });
    }
  });

  it('maintains relations between User, Person, Category, and Expense', async () => {
    const prisma = db!.prisma;
    const bootstrap = new UserBootstrapRepository(prisma);
    const personRepo = new PersonRepository(prisma, bootstrap);
    const categoryRepo = new CategoryRepository(prisma, bootstrap);
    const expenseRepo = new ExpenseRepository(prisma, bootstrap);

    const userId = 'rel-user';
    const person = await personRepo.create(userId, {
      name: 'Beatriz',
      role: 'Familiar',
    });
    const categories = await categoryRepo.listWithMetrics(userId);
    const category = categories[0];

    const expense = await expenseRepo.create(userId, {
      description: 'Almoço',
      amount: 14.5,
      categoryId: category.id,
      personId: person.id,
      date: new Date('2026-12-01T13:00:00Z'),
    });

    expect(expense.category.id).toBe(category.id);
    expect(expense.person?.id).toBe(person.id);

    // Deleting the person sets personId to null on expense (SetNull) without losing expense
    await personRepo.delete(userId, person.id);
    const expenseAfterPersonDelete = await expenseRepo.findById(
      userId,
      expense.id,
    );
    expect(expenseAfterPersonDelete).not.toBeNull();
    expect(expenseAfterPersonDelete?.personId).toBeNull();
  });
});
