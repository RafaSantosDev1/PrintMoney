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
      );

      expect(controller.summary.totalExpenses, 200);
      expect(controller.summary.expenseCount, 2);
      expect(controller.summary.remainingBudget, 800);
      expect(controller.summary.usagePercent, 20);
      expect(controller.summary.personsCount, 2);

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
  });
}
