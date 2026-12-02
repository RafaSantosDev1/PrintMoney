import { PrismaClient } from '@prisma/client';
import {
  BudgetLimitStatus,
  calculateCategoryBudgetMetrics,
} from '../utils/budget-calculations';
import { UserBootstrapRepository } from './user-bootstrap.repository';

export interface StatisticsSummary {
  totalExpenses: number;
  expenseCount: number;
  generalBudgetLimit: number;
  allocatedCategoryBudgets: number;
  effectiveBudgetLimit: number;
  remainingBudget: number;
  usagePercent: number;
  personsCount: number;
  categoriesCount: number;
}

export interface CategoryStatisticsItem {
  categoryId: string;
  name: string;
  icon: string;
  colorHex: string;
  budgetLimit: number;
  spentAmount: number;
  remainingAmount: number;
  usagePercent: number;
  sharePercent: number;
  expenseCount: number;
  limitStatus: BudgetLimitStatus;
}

export interface MonthlyStatisticsItem {
  month: string;
  totalExpenses: number;
  expenseCount: number;
}

function roundMoney(value: number): number {
  return Math.round(value * 100) / 100;
}

function monthRange(month?: string): { gte: Date; lt: Date } | undefined {
  if (!month) {
    return undefined;
  }
  const [yearStr, monthStr] = month.split('-');
  const year = Number(yearStr);
  const monthIndex = Number(monthStr) - 1;
  return {
    gte: new Date(Date.UTC(year, monthIndex, 1, 0, 0, 0, 0)),
    lt: new Date(Date.UTC(year, monthIndex + 1, 1, 0, 0, 0, 0)),
  };
}

export class StatisticsRepository {
  constructor(
    private readonly prisma: PrismaClient,
    private readonly bootstrap: UserBootstrapRepository,
  ) {}

  public async getSummary(
    userId: string,
    month?: string,
  ): Promise<StatisticsSummary> {
    await this.bootstrap.ensureUserInitialized(userId);
    const dateFilter = monthRange(month);

    const [expenseAgg, categories, budgets, personsCount] = await Promise.all([
      this.prisma.expense.aggregate({
        where: { userId, ...(dateFilter ? { date: dateFilter } : {}) },
        _sum: { amount: true },
        _count: { id: true },
      }),
      this.prisma.category.findMany({
        where: { userId },
        select: { budgetLimit: true },
      }),
      this.prisma.budget.findMany({
        where: { userId },
      }),
      this.prisma.person.count({ where: { userId } }),
    ]);

    const totalExpenses = roundMoney(expenseAgg._sum.amount ?? 0);
    const expenseCount = expenseAgg._count.id;
    const allocatedCategoryBudgets = roundMoney(
      categories.reduce((sum, c) => sum + c.budgetLimit, 0),
    );
    const matchedBudget =
      (month ? budgets.find((b) => b.month === month) : undefined) ??
      budgets.find((b) => b.month === 'general');
    const generalBudgetLimit = roundMoney(matchedBudget?.totalLimit ?? 0);
    const effectiveBudgetLimit =
      generalBudgetLimit > 0 ? generalBudgetLimit : allocatedCategoryBudgets;
    const remainingBudget = roundMoney(effectiveBudgetLimit - totalExpenses);
    const usagePercent =
      effectiveBudgetLimit > 0
        ? Math.round((totalExpenses / effectiveBudgetLimit) * 100)
        : 0;

    return {
      totalExpenses,
      expenseCount,
      generalBudgetLimit,
      allocatedCategoryBudgets,
      effectiveBudgetLimit,
      remainingBudget,
      usagePercent,
      personsCount,
      categoriesCount: categories.length,
    };
  }

  public async getCategoryBreakdown(
    userId: string,
    month?: string,
  ): Promise<CategoryStatisticsItem[]> {
    await this.bootstrap.ensureUserInitialized(userId);
    const dateFilter = monthRange(month);

    const [categories, grouped] = await Promise.all([
      this.prisma.category.findMany({
        where: { userId },
        orderBy: [{ isDefault: 'desc' }, { createdAt: 'asc' }],
      }),
      this.prisma.expense.groupBy({
        by: ['categoryId'],
        where: { userId, ...(dateFilter ? { date: dateFilter } : {}) },
        _sum: { amount: true },
        _count: { id: true },
      }),
    ]);

    const spentMap = new Map<string, { amount: number; count: number }>();
    let grandTotal = 0;

    for (const row of grouped) {
      const amount = roundMoney(row._sum.amount ?? 0);
      grandTotal += amount;
      spentMap.set(row.categoryId, { amount, count: row._count.id });
    }

    return categories.map((category) => {
      const stats = spentMap.get(category.id) ?? { amount: 0, count: 0 };
      const metrics = calculateCategoryBudgetMetrics(
        category.budgetLimit,
        stats.amount,
        category.warningThresholdPercent,
      );
      const sharePercent =
        grandTotal > 0 ? Math.round((stats.amount / grandTotal) * 100) : 0;

      return {
        categoryId: category.id,
        name: category.name,
        icon: category.icon,
        colorHex: category.colorHex,
        budgetLimit: roundMoney(category.budgetLimit),
        spentAmount: metrics.spentAmount,
        remainingAmount: metrics.remainingAmount,
        usagePercent: metrics.usagePercent,
        sharePercent,
        expenseCount: stats.count,
        limitStatus: metrics.limitStatus,
      };
    });
  }

  public async getMonthlyEvolution(
    userId: string,
  ): Promise<MonthlyStatisticsItem[]> {
    await this.bootstrap.ensureUserInitialized(userId);

    const expenses = await this.prisma.expense.findMany({
      where: { userId },
      select: { amount: true, date: true },
      orderBy: { date: 'asc' },
    });

    const buckets = new Map<string, { total: number; count: number }>();

    for (const expense of expenses) {
      const year = expense.date.getUTCFullYear();
      const month = String(expense.date.getUTCMonth() + 1).padStart(2, '0');
      const key = `${year}-${month}`;
      const current = buckets.get(key) ?? { total: 0, count: 0 };
      current.total = roundMoney(current.total + expense.amount);
      current.count += 1;
      buckets.set(key, current);
    }

    return Array.from(buckets.entries())
      .sort(([a], [b]) => a.localeCompare(b))
      .map(([month, data]) => ({
        month,
        totalExpenses: data.total,
        expenseCount: data.count,
      }));
  }
}
