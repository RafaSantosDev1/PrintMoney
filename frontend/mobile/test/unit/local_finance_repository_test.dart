import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:print_money/core/storage/local_preferences_storage.dart';
import 'package:print_money/data/models/user_profile.dart';
import 'package:print_money/data/repositories/local_finance_repository.dart';

void main() {
  group('LocalFinanceRepository', () {
    test('persists profile, budget, categories, expenses, and statistics across restarts', () async {
      final storage = MemoryPreferencesStorage();
      final repo = LocalFinanceRepository(storage: storage);

      // Update profile including monthly income
      final updatedProfile = await repo.updateProfile(
        name: 'Rafael',
        subtitle: 'Orçamento pessoal',
        monthlyReferenceDay: 5,
        monthlyIncome: 2000,
      );
      expect(updatedProfile.name, 'Rafael');
      expect(updatedProfile.monthlyIncome, 2000);

      // Add a household member
      final member = await repo.addPerson(name: 'Ana', role: 'Familiar');
      expect(member.name, 'Ana');

      // Update preferences (dark mode + English)
      await repo.updatePreferences(
        const AppPreferences(languageCode: 'en', themeMode: ThemeMode.dark),
      );

      // Set general budget
      final budget = await repo.createBudget(
        name: 'Orçamento Mensal',
        month: 'general',
        totalLimit: 1200,
      );
      expect(budget.totalLimit, 1200);

      // Create custom category and add expense
      final customCat = await repo.createCategory(
        name: 'Café',
        description: 'Cafetaria',
        iconKey: 'restaurant',
        colorHex: '#20B486',
        budgetLimit: 100,
        warningThresholdPercent: 80,
        notificationsEnabled: true,
      );

      final expense = await repo.createExpense(
        description: 'Expresso e pastel',
        amount: 25,
        categoryId: customCat.id,
        date: DateTime.now(),
        personId: member.id,
      );
      expect(expense.amount, 25);
      expect(expense.personName, 'Ana');

      // Simulate full app restart using the same storage
      final restartedRepo = LocalFinanceRepository(storage: storage);
      final loadedProfile = await restartedRepo.loadProfileBundle();
      expect(loadedProfile.name, 'Rafael');
      expect(loadedProfile.monthlyIncome, 2000);
      expect(loadedProfile.members.length, 2);
      expect(loadedProfile.preferences.languageCode, 'en');
      expect(loadedProfile.preferences.themeMode, ThemeMode.dark);

      final loadedBudgets = await restartedRepo.getBudgets();
      expect(loadedBudgets.first.totalLimit, 1200);

      final loadedCategories = await restartedRepo.getCategories();
      final reloadedCat = loadedCategories.firstWhere(
        (c) => c.id == customCat.id,
      );
      expect(reloadedCat.spentAmount, 25);

      final loadedExpenses = await restartedRepo.getExpenses();
      expect(loadedExpenses.length, 1);
      expect(loadedExpenses.first.description, 'Expresso e pastel');

      final summary = await restartedRepo.getStatisticsSummary();
      expect(summary.totalExpenses, 25);
      expect(summary.monthlyIncome, 2000);
      expect(summary.usesIncomeBase, isTrue);
      expect(summary.savedAmount, 1975);
      expect(summary.dailyAverageSpending, greaterThan(0));

      // Delete all user data resets records while keeping themeMode
      await restartedRepo.deleteAllUserData();
      final afterResetProfile = await restartedRepo.loadProfileBundle();
      expect(afterResetProfile.members.length, 1);
      expect(afterResetProfile.preferences.themeMode, ThemeMode.dark);
      expect((await restartedRepo.getExpenses()).isEmpty, isTrue);
    });
  });
}
