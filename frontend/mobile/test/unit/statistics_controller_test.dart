import 'package:flutter_test/flutter_test.dart';
import 'package:print_money/data/models/budget_category.dart';
import 'package:print_money/data/models/expense.dart';
import 'package:print_money/features/statistics/controllers/statistics_controller.dart';

void main() {
  group('StatisticsController', () {
    test('calculates real summary, shares, and monthly evolution from recorded expenses', () {
      final controller = StatisticsController();
      final categories = const [
        BudgetCategory(
          id: 'food',
          slug: 'food',
          name: 'Alimentação',
          description: '',
          iconKey: 'restaurant',
          colorHex: '#20B486',
          budgetLimit: 400,
          spentAmount: 0,
        ),
        BudgetCategory(
          id: 'transport',
          slug: 'transport',
          name: 'Transportes',
          description: '',
          iconKey: 'directions_car',
          colorHex: '#0EA5E9',
          budgetLimit: 100,
          spentAmount: 0,
        ),
      ];

      final expenses = [
        Expense(
          id: 'e1',
          description: 'Supermercado',
          amount: 150,
          categoryId: 'food',
          date: DateTime(2026, 11, 15),
        ),
        Expense(
          id: 'e2',
          description: 'Combustível',
          amount: 50,
          categoryId: 'transport',
          date: DateTime(2026, 12, 1),
        ),
      ];

      controller.syncFromLocal(
        categories: categories,
        expenses: expenses,
        generalBudgetLimit: 1000,
        personsCount: 2,
        monthlyIncome: 2000,
        now: DateTime(2026, 12, 10),
      );

      expect(controller.summary.totalExpenses, 200);
      expect(controller.summary.expenseCount, 2);
      expect(controller.summary.remainingBudget, 800);
      expect(controller.summary.usagePercent, 20);
      expect(controller.summary.personsCount, 2);

      // 4 new monthly insights (Dec 2026, day 10 of 31; Dec expenses = 50, Nov = 150)
      expect(controller.summary.monthlyIncome, 2000);
      expect(controller.summary.usesIncomeBase, isTrue);
      expect(controller.summary.currentMonthExpenses, 50);
      expect(controller.summary.savedAmount, 1950);
      expect(controller.summary.savingsRatePercent, 97.5);
      expect(controller.summary.daysElapsed, 10);
      expect(controller.summary.daysInMonth, 31);
      expect(controller.summary.dailyAverageSpending, 5.0);
      expect(controller.summary.monthlyForecast, 155.0);

      // Transport grew from 0 in Nov to 50 in Dec; Food dropped from 150 to 0
      final topGrowing = controller.summary.topGrowingCategory;
      expect(topGrowing, isNotNull);
      expect(topGrowing!.categoryId, 'transport');
      expect(topGrowing.previousMonthSpent, 0);
      expect(topGrowing.currentMonthSpent, 50);
      expect(topGrowing.growthAmount, 50);
      expect(topGrowing.growthPercent, isNull);

      final foodStat = controller.categoryStats.firstWhere(
        (c) => c.categoryId == 'food',
      );
      expect(foodStat.spentAmount, 150);
      expect(foodStat.sharePercent, 75);

      expect(controller.monthlyStats.length, 2);
      expect(controller.monthlyStats[0].month, '2026-11');
      expect(controller.monthlyStats[0].totalExpenses, 150);
      expect(controller.monthlyStats[1].month, '2026-12');
      expect(controller.monthlyStats[1].totalExpenses, 50);

      controller.dispose();
    });

    test('computes growth percentage and budget fallback savings rate accurately', () {
      final categories = const [
        BudgetCategory(
          id: 'food',
          slug: 'food',
          name: 'Alimentação',
          description: '',
          iconKey: 'restaurant',
          colorHex: '#20B486',
          budgetLimit: 500,
          spentAmount: 0,
        ),
        BudgetCategory(
          id: 'leisure',
          slug: 'leisure',
          name: 'Lazer',
          description: '',
          iconKey: 'sports_esports',
          colorHex: '#8B5CF6',
          budgetLimit: 200,
          spentAmount: 0,
        ),
      ];

      final expenses = [
        // Previous month (Nov 2026)
        Expense(
          id: 'p1',
          description: 'Jantar',
          amount: 100,
          categoryId: 'food',
          date: DateTime(2026, 11, 12),
        ),
        Expense(
          id: 'p2',
          description: 'Cinema',
          amount: 40,
          categoryId: 'leisure',
          date: DateTime(2026, 11, 18),
        ),
        // Current month (Dec 2026)
        Expense(
          id: 'c1',
          description: 'Supermercado',
          amount: 250,
          categoryId: 'food',
          date: DateTime(2026, 12, 2),
        ),
        Expense(
          id: 'c2',
          description: 'Concerto',
          amount: 50,
          categoryId: 'leisure',
          date: DateTime(2026, 12, 3),
        ),
      ];

      // No monthlyIncome configured -> falls back to generalBudgetLimit (1000)
      final summary = StatisticsController.computeLocalSummary(
        categories: categories,
        expenses: expenses,
        generalBudgetLimit: 1000,
        personsCount: 1,
        now: DateTime(2026, 12, 15),
      );

      expect(summary.usesIncomeBase, isFalse);
      expect(summary.savingsBaseAmount, 1000);
      expect(summary.currentMonthExpenses, 300);
      expect(summary.savedAmount, 700);
      expect(summary.savingsRatePercent, 70.0);
      expect(summary.dailyAverageSpending, 20.0);
      expect(summary.monthlyForecast, 620.0);

      // Food grew +150 (+150%) vs Leisure +10 (+25%)
      expect(summary.topGrowingCategory, isNotNull);
      expect(summary.topGrowingCategory!.categoryId, 'food');
      expect(summary.topGrowingCategory!.growthAmount, 150);
      expect(summary.topGrowingCategory!.growthPercent, 150);
    });
  });
}
