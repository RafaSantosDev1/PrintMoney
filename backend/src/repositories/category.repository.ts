import { Category, PrismaClient } from '@prisma/client';
import {
  BudgetLimitStatus,
  calculateCategoryBudgetMetrics,
} from '../utils/budget-calculations';
import { UserBootstrapRepository } from './user-bootstrap.repository';

export interface CategoryWithMetrics extends Category {
  spentAmount: number;
  remainingAmount: number;
  usagePercent: number;
  limitStatus: BudgetLimitStatus;
}

export interface CreateCategoryInput {
  name: string;
  description: string;
  icon: string;
  colorHex: string;
  budgetLimit: number;
  warningThresholdPercent: number;
  notificationsEnabled: boolean;
  budgetId?: string;
}

export interface UpdateCategoryInput {
  name?: string;
  description?: string;
  icon?: string;
  colorHex?: string;
  budgetLimit?: number;
  warningThresholdPercent?: number;
  notificationsEnabled?: boolean;
  budgetId?: string | null;
}

export class CategoryRepository {
  constructor(
    private readonly prisma: PrismaClient,
    private readonly bootstrap: UserBootstrapRepository,
  ) {}

  public async listWithMetrics(userId: string): Promise<CategoryWithMetrics[]> {
    await this.bootstrap.ensureUserInitialized(userId);

    const [categories, groupedExpenses] = await Promise.all([
      this.prisma.category.findMany({
        where: { userId },
        orderBy: [{ isDefault: 'desc' }, { createdAt: 'asc' }],
      }),
      this.prisma.expense.groupBy({
        by: ['categoryId'],
        where: { userId },
        _sum: { amount: true },
      }),
    ]);

    const spentByCategory = new Map<string, number>();
    for (const row of groupedExpenses) {
      spentByCategory.set(row.categoryId, row._sum.amount ?? 0);
    }

    return categories.map((category) => {
      const spent = spentByCategory.get(category.id) ?? 0;
      const metrics = calculateCategoryBudgetMetrics(
        category.budgetLimit,
        spent,
        category.warningThresholdPercent,
      );
      return { ...category, ...metrics };
    });
  }

  public async findById(userId: string, id: string): Promise<Category | null> {
    await this.bootstrap.ensureUserInitialized(userId);
    return this.prisma.category.findFirst({
      where: { id, userId },
    });
  }

  public async create(
    userId: string,
    input: CreateCategoryInput,
  ): Promise<CategoryWithMetrics> {
    await this.bootstrap.ensureUserInitialized(userId);

    let budgetId = input.budgetId;
    if (!budgetId) {
      const generalBudget = await this.prisma.budget.findFirst({
        where: { userId, month: 'general' },
        select: { id: true },
      });
      budgetId = generalBudget?.id;
    }

    const created = await this.prisma.category.create({
      data: {
        userId,
        budgetId,
        name: input.name,
        description: input.description,
        icon: input.icon,
        colorHex: input.colorHex,
        budgetLimit: input.budgetLimit,
        warningThresholdPercent: input.warningThresholdPercent,
        notificationsEnabled: input.notificationsEnabled,
        isDefault: false,
      },
    });

    const metrics = calculateCategoryBudgetMetrics(
      created.budgetLimit,
      0,
      created.warningThresholdPercent,
    );
    return { ...created, ...metrics };
  }

  public async update(
    userId: string,
    id: string,
    input: UpdateCategoryInput,
  ): Promise<CategoryWithMetrics | null> {
    const existing = await this.findById(userId, id);
    if (!existing) {
      return null;
    }

    const updated = await this.prisma.category.update({
      where: { id },
      data: {
        ...(input.name !== undefined ? { name: input.name } : {}),
        ...(input.description !== undefined
          ? { description: input.description }
          : {}),
        ...(input.icon !== undefined ? { icon: input.icon } : {}),
        ...(input.colorHex !== undefined ? { colorHex: input.colorHex } : {}),
        ...(input.budgetLimit !== undefined
          ? { budgetLimit: input.budgetLimit }
          : {}),
        ...(input.warningThresholdPercent !== undefined
          ? { warningThresholdPercent: input.warningThresholdPercent }
          : {}),
        ...(input.notificationsEnabled !== undefined
          ? { notificationsEnabled: input.notificationsEnabled }
          : {}),
        ...(input.budgetId !== undefined ? { budgetId: input.budgetId } : {}),
      },
    });

    const spentAggregate = await this.prisma.expense.aggregate({
      where: { userId, categoryId: id },
      _sum: { amount: true },
    });

    const metrics = calculateCategoryBudgetMetrics(
      updated.budgetLimit,
      spentAggregate._sum.amount ?? 0,
      updated.warningThresholdPercent,
    );

    return { ...updated, ...metrics };
  }

  public async delete(userId: string, id: string): Promise<boolean> {
    const result = await this.prisma.category.deleteMany({
      where: { id, userId },
    });
    return result.count > 0;
  }
}
