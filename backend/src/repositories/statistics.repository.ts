import { PrismaClient } from '@prisma/client';
import {
  BudgetLimitStatus,
  calculateCategoryBudgetMetrics,
} from '../utils/budget-calculations';
import { UserBootstrapRepository } from './user-bootstrap.repository';

export interface TopGrowingCategoryStat {
  categoryId: string;
  slug: string | null;
  name: string;
  icon: string;
  colorHex: string;
  currentMonthSpent: number;
  previousMonthSpent: number;
  growthAmount: number;
  growthPercent: number | null;
  currentMonth: string;
  previousMonth: string;
}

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
  monthlyIncome: number;
  currentMonth: string;
  previousMonth: string;
  currentMonthExpenses: number;
  daysElapsed: number;
  daysInMonth: number;
  savingsBaseAmount: number;
  usesIncomeBase: boolean;
  savedAmount: number;
  savingsRatePercent: number | null;
  dailyAverageSpending: number;
  monthlyForecast: number;
  topGrowingCategory: TopGrowingCategoryStat | null;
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

function roundOneDecimal(value: number): number {
  return Math.round(value * 10) / 10;
}

function formatMonthKey(year: number, monthNum: number): string {
  return `${year}-${String(monthNum).padStart(2, '0')}`;
}

function resolveTargetMonth(month?: string, now = new Date()): {
  year: number;
  monthNum: number;
  key: string;
} {
  if (month) {
    const [yearStr, monthStr] = month.split('-');
    const year = Number(yearStr);
    const monthNum = Number(monthStr);
    if (!Number.isNaN(year) && !Number.isNaN(monthNum) && monthNum >= 1 && monthNum <= 12) {
      return { year, monthNum, key: formatMonthKey(year, monthNum) };
    }
  }
  const year = now.getUTCFullYear();
  const monthNum = now.getUTCMonth() + 1;
  return { year, monthNum, key: formatMonthKey(year, monthNum) };
}

function getPreviousMonthInfo(year: number, monthNum: number): {
  year: number;
  monthNum: number;
  key: string;
} {
  if (monthNum === 1) {
    return { year: year - 1, monthNum: 12, key: formatMonthKey(year - 1, 12) };
  }
  return { year, monthNum: monthNum - 1, key: formatMonthKey(year, monthNum - 1) };
}

function getDaysElapsedInMonth(year: number, monthNum: number, daysInMonth: number, now = new Date()): number {
  const nowYear = now.getUTCFullYear();
  const nowMonth = now.getUTCMonth() + 1;
  if (year === nowYear && monthNum === nowMonth) {
    return Math.max(1, Math.min(daysInMonth, now.getUTCDate()));
  }
  if (year < nowYear || (year === nowYear && monthNum < nowMonth)) {
    return daysInMonth;
  }
  return 1;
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
    const now = new Date();
    const targetMonth = resolveTargetMonth(month, now);
    const prevMonth = getPreviousMonthInfo(targetMonth.year, targetMonth.monthNum);
    const dateFilter = monthRange(month);
    const currentMonthRange = monthRange(targetMonth.key)!;
    const previousMonthRange = monthRange(prevMonth.key)!;

    const [
      expenseAgg,
      currentMonthAgg,
      currentMonthByCategory,
      previousMonthByCategory,
      categories,
      budgets,
      personsCount,
      profile,
    ] = await Promise.all([
      this.prisma.expense.aggregate({
        where: { userId, ...(dateFilter ? { date: dateFilter } : {}) },
        _sum: { amount: true },
        _count: { id: true },
      }),
      this.prisma.expense.aggregate({
        where: { userId, date: currentMonthRange },
        _sum: { amount: true },
      }),
      this.prisma.expense.groupBy({
        by: ['categoryId'],
        where: { userId, date: currentMonthRange },
        _sum: { amount: true },
      }),
      this.prisma.expense.groupBy({
        by: ['categoryId'],
        where: { userId, date: previousMonthRange },
        _sum: { amount: true },
      }),
      this.prisma.category.findMany({
        where: { userId },
        select: {
          id: true,
          slug: true,
          name: true,
          icon: true,
          colorHex: true,
          budgetLimit: true,
        },
      }),
      this.prisma.budget.findMany({
        where: { userId },
      }),
      this.prisma.person.count({ where: { userId } }),
      this.prisma.profile.findUnique({
        where: { userId },
        select: { monthlyIncome: true },
      }),
    ]);

    const totalExpenses = roundMoney(expenseAgg._sum.amount ?? 0);
    const currentMonthExpenses = roundMoney(currentMonthAgg._sum.amount ?? 0);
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

    // Advanced monthly insights
    const daysInMonth = new Date(
      Date.UTC(targetMonth.year, targetMonth.monthNum, 0),
    ).getUTCDate();
    const daysElapsed = getDaysElapsedInMonth(
      targetMonth.year,
      targetMonth.monthNum,
      daysInMonth,
      now,
    );

    const monthlyIncome = roundMoney(profile?.monthlyIncome ?? 0);
    const usesIncomeBase = monthlyIncome > 0;
    const savingsBaseAmount = usesIncomeBase ? monthlyIncome : effectiveBudgetLimit;
    const savedAmount =
      savingsBaseAmount > 0
        ? roundMoney(savingsBaseAmount - currentMonthExpenses)
        : 0;
    const savingsRatePercent =
      savingsBaseAmount > 0
        ? roundOneDecimal((savedAmount / savingsBaseAmount) * 100)
        : null;

    const dailyAverageSpending =
      daysElapsed > 0 ? roundMoney(currentMonthExpenses / daysElapsed) : 0;
    const monthlyForecast = roundMoney(dailyAverageSpending * daysInMonth);

    // Top growing category vs previous month
    const currentSpentMap = new Map<string, number>();
    for (const row of currentMonthByCategory) {
      currentSpentMap.set(row.categoryId, roundMoney(row._sum.amount ?? 0));
    }
    const previousSpentMap = new Map<string, number>();
    for (const row of previousMonthByCategory) {
      previousSpentMap.set(row.categoryId, roundMoney(row._sum.amount ?? 0));
    }

    let topGrowingCategory: TopGrowingCategoryStat | null = null;
    for (const category of categories) {
      const curr = currentSpentMap.get(category.id) ?? 0;
      const prev = previousSpentMap.get(category.id) ?? 0;
      const growthAmount = roundMoney(curr - prev);
      if (growthAmount <= 0) {
        continue;
      }
      if (
        !topGrowingCategory ||
        growthAmount > topGrowingCategory.growthAmount ||
        (growthAmount === topGrowingCategory.growthAmount &&
          curr > topGrowingCategory.currentMonthSpent)
      ) {
        topGrowingCategory = {
          categoryId: category.id,
          slug: category.slug,
          name: category.name,
          icon: category.icon,
          colorHex: category.colorHex,
          currentMonthSpent: curr,
          previousMonthSpent: prev,
          growthAmount,
          growthPercent:
            prev > 0 ? Math.round((growthAmount / prev) * 100) : null,
          currentMonth: targetMonth.key,
          previousMonth: prevMonth.key,
        };
      }
    }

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
      monthlyIncome,
      currentMonth: targetMonth.key,
      previousMonth: prevMonth.key,
      currentMonthExpenses,
      daysElapsed,
      daysInMonth,
      savingsBaseAmount,
      usesIncomeBase,
      savedAmount,
      savingsRatePercent,
      dailyAverageSpending,
      monthlyForecast,
      topGrowingCategory,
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
