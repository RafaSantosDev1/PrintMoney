import { Budget, PrismaClient } from '@prisma/client';
import { UserBootstrapRepository } from './user-bootstrap.repository';

export interface CreateBudgetInput {
  name: string;
  month: string;
  totalLimit: number;
  notes?: string | null;
}

export interface UpdateBudgetInput {
  name?: string;
  totalLimit?: number;
  notes?: string | null;
}

export class BudgetRepository {
  constructor(
    private readonly prisma: PrismaClient,
    private readonly bootstrap: UserBootstrapRepository,
  ) {}

  public async listByUser(userId: string): Promise<Budget[]> {
    await this.bootstrap.ensureUserInitialized(userId);
    return this.prisma.budget.findMany({
      where: { userId },
      orderBy: { createdAt: 'asc' },
    });
  }

  public async findById(userId: string, id: string): Promise<Budget | null> {
    await this.bootstrap.ensureUserInitialized(userId);
    return this.prisma.budget.findFirst({
      where: { id, userId },
    });
  }

  public async findByMonth(
    userId: string,
    month: string,
  ): Promise<Budget | null> {
    await this.bootstrap.ensureUserInitialized(userId);
    return this.prisma.budget.findUnique({
      where: { userId_month: { userId, month } },
    });
  }

  public async create(
    userId: string,
    input: CreateBudgetInput,
  ): Promise<Budget> {
    await this.bootstrap.ensureUserInitialized(userId);
    return this.prisma.budget.create({
      data: {
        userId,
        name: input.name,
        month: input.month,
        totalLimit: input.totalLimit,
        notes: input.notes ?? null,
      },
    });
  }

  public async update(
    userId: string,
    id: string,
    input: UpdateBudgetInput,
  ): Promise<Budget | null> {
    const existing = await this.findById(userId, id);
    if (!existing) {
      return null;
    }

    return this.prisma.budget.update({
      where: { id },
      data: {
        ...(input.name !== undefined ? { name: input.name } : {}),
        ...(input.totalLimit !== undefined
          ? { totalLimit: input.totalLimit }
          : {}),
        ...(input.notes !== undefined ? { notes: input.notes } : {}),
      },
    });
  }
}
