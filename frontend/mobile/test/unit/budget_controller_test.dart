import 'package:flutter_test/flutter_test.dart';
import 'package:print_money/data/models/budget_category.dart';
import 'package:print_money/features/budget/controllers/budget_controller.dart';

void main() {
  group('BudgetController', () {
    test('loads all 10 initial categories with computed totals', () {
      final controller = BudgetController();

      expect(controller.categories.length, 10);
      expect(
        controller.categories.map((c) => c.name),
        containsAll([
          'Alimentação',
          'Despesas da casa',
          'Transportes',
          'Saúde',
          'Educação',
          'Lazer',
          'Compras',
          'Subscrições',
          'Poupanças',
          'Outros',
        ]),
      );
      expect(controller.totalBudget, greaterThan(0));
      expect(controller.totalRemaining, controller.totalBudget - controller.totalSpent);

      controller.dispose();
    });

    test('updates category budget limit, spent amount, and alert status', () {
      final controller = BudgetController();

      controller.updateCategory(
        categoryId: 'food',
        budgetLimit: 300,
        spentAmount: 350,
        warningThresholdPercent: 80,
        notificationsEnabled: true,
      );

      final food = controller.categories.firstWhere((c) => c.id == 'food');
      expect(food.budgetLimit, 300);
      expect(food.spentAmount, 350);
      expect(food.status, BudgetLimitStatus.exceeded);
      expect(controller.exceededAlertCategories.any((c) => c.id == 'food'), isTrue);

      controller.dispose();
    });

    test('toggles notifications per category', () {
      final controller = BudgetController();
      final before = controller.categories.firstWhere((c) => c.id == 'leisure');
      expect(before.notificationsEnabled, isTrue);

      controller.toggleCategoryNotifications('leisure');

      final after = controller.categories.firstWhere((c) => c.id == 'leisure');
      expect(after.notificationsEnabled, isFalse);

      controller.dispose();
    });
  });
}
