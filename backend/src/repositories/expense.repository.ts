import { Expense, Prisma, PrismaClient } from '@prisma/client';
import { UserBootstrapRepository } from './user-bootstrap.repository';

export interface ExpenseWithRelations extends Expense {
  category: {
    id: string;
    name: string;
    icon: string;
    colorHex: string;
  };
  person: {
    id: string;
    name: string;
    role: string;
  } | null;
}

export interface ExpenseFilters {
  categoryId?: string;
  personId?: string;
  month?: string;
}

export interface CreateExpenseInput {
  description: string;
  amount: number;
  categoryId: string;
  date: Date;
  personId?: string | null;
  notes?: string | null;
}

export interface UpdateExpenseInput {
  description?: string;
  amount?: number;
  categoryId?: string;
  date?: Date;
  personId?: string | null;
  notes?: string | null;
}

const expenseInclude = {
  category: {
    select: {
      id: true,
      name: true,
      icon: true,
      colorHex: true,
    },
  },
  person: {
    select: {
      id: true,
      name: true,
      role: true,
    },
  },
} satisfies Prisma.ExpenseInclude;

function buildMonthRange(month: string): { gte: Date; lt: Date } {
  const [yearStr, monthStr] = month.split('-');
  const year = Number(yearStr);
  const monthIndex = Number(monthStr) - 1;
  const start = new Date(Date.UTC(year, monthIndex, 1, 0, 0, 0, 0));
  const end = new Date(Date.UTC(year, monthIndex + 1, 1, 0, 0, 0, 0));
  return { gte: start, lt: end };
}

export class ExpenseRepository {
  constructor(
    private readonly prisma: PrismaClient,
    private readonly bootstrap: UserBootstrapRepository,
  ) {}

  public async listByUser(
    userId: string,
    filters: ExpenseFilters = {},
  ): Promise<ExpenseWithRelations[]> {
    await this.bootstrap.ensureUserInitialized(userId);

    const where: Prisma.ExpenseWhereInput = {
      userId,
      ...(filters.categoryId ? { categoryId: filters.categoryId } : {}),
      ...(filters.personId ? { personId: filters.personId } : {}),
      ...(filters.month ? { date: buildMonthRange(filters.month) } : {}),
    };

    return this.prisma.expense.findMany({
      where,
      include: expenseInclude,
      orderBy: [{ date: 'desc' }, { createdAt: 'desc' }],
    });
  }

  public async findById(
    userId: string,
    id: string,
  ): Promise<ExpenseWithRelations | null> {
    await this.bootstrap.ensureUserInitialized(userId);
    return this.prisma.expense.findFirst({
      where: { id, userId },
      include: expenseInclude,
    });
  }

  public async create(
    userId: string,
    input: CreateExpenseInput,
  ): Promise<ExpenseWithRelations> {
    await this.bootstrap.ensureUserInitialized(userId);
    return this.prisma.expense.create({
      data: {
        userId,
        categoryId: input.categoryId,
        personId: input.personId ?? null,
        description: input.description,
        amount: input.amount,
        date: input.date,
        notes: input.notes ?? null,
      },
      include: expenseInclude,
    });
  }

  public async update(
    userId: string,
    id: string,
    input: UpdateExpenseInput,
  ): Promise<ExpenseWithRelations | null> {
    const existing = await this.findById(userId, id);
    if (!existing) {
      return null;
    }

    return this.prisma.expense.update({
      where: { id },
      data: {
        ...(input.description !== undefined
          ? { description: input.description }
          : {}),
        ...(input.amount !== undefined ? { amount: input.amount } : {}),
        ...(input.categoryId !== undefined
          ? { categoryId: input.categoryId }
          : {}),
        ...(input.date !== undefined ? { date: input.date } : {}),
        ...(input.personId !== undefined ? { personId: input.personId } : {}),
        ...(input.notes !== undefined ? { notes: input.notes } : {}),
      },
      include: expenseInclude,
    });
  }

  public async delete(userId: string, id: string): Promise<boolean> {
    const result = await this.prisma.expense.deleteMany({
      where: { id, userId },
    });
    return result.count > 0;
  }
}
