import 'package:flutter_test/flutter_test.dart';
import 'package:print_money/data/models/budget_category.dart';
import 'package:print_money/data/models/user_profile.dart';
import 'package:print_money/features/budget/controllers/budget_controller.dart';

void main() {
  group('BudgetController', () {
    test('loads all 10 initial categories with zero fictitious expenses', () {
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
      expect(controller.totalSpent, 0);
      expect(controller.expenses, isEmpty);

      controller.dispose();
    });

    test('computes approaching, reached, and exceeded statuses from real expenses', () async {
      final controller = BudgetController();
      const notif = NotificationPreferences();

      await controller.saveGeneralBudget(totalLimit: 1000);
      await controller.updateCategory(
        categoryId: 'food',
        budgetLimit: 200,
        warningThresholdPercent: 80,
        notificationsEnabled: true,
      );

      // 160 / 200 = 80% -> approaching
      await controller.addExpense(
        description: 'Supermercado',
        amount: 160,
        categoryId: 'food',
        date: DateTime(2026, 12, 1),
      );
      var food = controller.categories.firstWhere((c) => c.id == 'food');
      expect(food.spentAmount, 160);
      expect(food.status, BudgetLimitStatus.approaching);
      expect(
        controller.approachingAlertCategories(notif).any((c) => c.id == 'food'),
        isTrue,
      );

      // +40 -> 200 / 200 = 100% -> reached
      await controller.addExpense(
        description: 'Mercearia',
        amount: 40,
        categoryId: 'food',
        date: DateTime(2026, 12, 2),
      );
      food = controller.categories.firstWhere((c) => c.id == 'food');
      expect(food.status, BudgetLimitStatus.reached);
      expect(
        controller.reachedAlertCategories(notif).any((c) => c.id == 'food'),
        isTrue,
      );

      // +25 -> 225 / 200 -> exceeded
      await controller.addExpense(
        description: 'Jantar',
        amount: 25,
        categoryId: 'food',
        date: DateTime(2026, 12, 2),
      );
      food = controller.categories.firstWhere((c) => c.id == 'food');
      expect(food.spentAmount, 225);
      expect(food.computedRemaining, -25);
      expect(food.status, BudgetLimitStatus.exceeded);
      expect(
        controller.exceededAlertCategories(notif).any((c) => c.id == 'food'),
        isTrue,
      );
      expect(controller.effectiveTotalBudget, 1000);
      expect(controller.totalRemaining, 775);

      // Delete an expense and verify recalculation
      final firstId = controller.expenses.first.id;
      await controller.deleteExpense(firstId);
      expect(controller.totalSpent, 200);

      controller.dispose();
    });

    test('creates, toggles notifications, and deletes custom categories', () async {
      final controller = BudgetController();

      await controller.createCategory(
        name: 'Animais',
        description: 'Veterinário e ração',
        iconKey: 'pets',
        colorHex: '#20B486',
        budgetLimit: 120,
        warningThresholdPercent: 85,
        notificationsEnabled: true,
      );
      expect(controller.categories.length, 11);
      final created = controller.categories.last;
      expect(created.name, 'Animais');
      expect(created.notificationsEnabled, isTrue);

      await controller.toggleCategoryNotifications(created.id);
      expect(
        controller.categories.firstWhere((c) => c.id == created.id).notificationsEnabled,
        isFalse,
      );

      await controller.deleteCategory(created.id);
      expect(controller.categories.length, 10);

      controller.dispose();
    });
  });
}
