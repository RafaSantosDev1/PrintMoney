import 'package:print_money/data/models/budget_category.dart';
import 'package:print_money/data/models/budget_model.dart';
import 'package:print_money/data/models/expense.dart';
import 'package:print_money/data/models/statistics_models.dart';
import 'package:print_money/data/models/user_profile.dart';
import 'package:print_money/data/services/finance_api_service.dart';

/// Repository abstraction decoupling Flutter controllers from HTTP implementation.
abstract interface class FinanceRepository {
  Future<UserProfile> loadProfileBundle();
  Future<UserProfile> updateProfile({
    required String name,
    required String subtitle,
    required int monthlyReferenceDay,
    double? monthlyIncome,
  });
  Future<void> deleteAllUserData();

  Future<HouseholdMember> addPerson({
    required String name,
    required String role,
  });
  Future<HouseholdMember> updatePerson({
    required String id,
    required String name,
    required String role,
  });
  Future<void> deletePerson(String id);

  Future<AppPreferences> updatePreferences(AppPreferences preferences);

  Future<List<BudgetModel>> getBudgets();
  Future<BudgetModel> createBudget({
    required String name,
    required String month,
    required double totalLimit,
    String? notes,
  });
  Future<BudgetModel> updateBudget({
    required String id,
    String? name,
    double? totalLimit,
    String? notes,
  });

  Future<List<BudgetCategory>> getCategories();
  Future<BudgetCategory> createCategory({
    required String name,
    required String description,
    required String iconKey,
    required String colorHex,
    required double budgetLimit,
    required int warningThresholdPercent,
    required bool notificationsEnabled,
  });
  Future<BudgetCategory> updateCategory({
    required String id,
    String? name,
    String? description,
    String? iconKey,
    String? colorHex,
    double? budgetLimit,
    int? warningThresholdPercent,
    bool? notificationsEnabled,
  });
  Future<void> deleteCategory(String id);

  Future<List<Expense>> getExpenses({
    String? categoryId,
    String? personId,
    String? month,
  });
  Future<Expense> createExpense({
    required String description,
    required double amount,
    required String categoryId,
    required DateTime date,
    String? personId,
    String? notes,
  });
  Future<Expense> updateExpense({
    required String id,
    required String description,
    required double amount,
    required String categoryId,
    required DateTime date,
    String? personId,
    String? notes,
  });
  Future<void> deleteExpense(String id);

  Future<StatisticsSummary> getStatisticsSummary({String? month});
  Future<List<CategoryStatisticsItem>> getCategoryStatistics({String? month});
  Future<List<MonthlyStatisticsItem>> getMonthlyStatistics();
}

/// REST API implementation of [FinanceRepository].
class RemoteFinanceRepository implements FinanceRepository {
  const RemoteFinanceRepository(this._api);

  final FinanceApiService _api;

  @override
  Future<UserProfile> loadProfileBundle() async {
    final results = await Future.wait<Object>([
      _api.fetchProfile(),
      _api.fetchPersons(),
      _api.fetchPreferences(),
    ]);

    return UserProfile.fromApi(
      profileJson: results[0] as Map<String, dynamic>,
      members: results[1] as List<HouseholdMember>,
      preferences: results[2] as AppPreferences,
    );
  }

  @override
  Future<UserProfile> updateProfile({
    required String name,
    required String subtitle,
    required int monthlyReferenceDay,
    double? monthlyIncome,
  }) async {
    final updated = await _api.updateProfile(
      name: name,
      subtitle: subtitle,
      monthlyReferenceDay: monthlyReferenceDay,
      monthlyIncome: monthlyIncome,
    );
    final results = await Future.wait<Object>([
      _api.fetchPersons(),
      _api.fetchPreferences(),
    ]);
    return UserProfile.fromApi(
      profileJson: updated,
      members: results[0] as List<HouseholdMember>,
      preferences: results[1] as AppPreferences,
    );
  }

  @override
  Future<void> deleteAllUserData() => _api.deleteAllUserData();

  @override
  Future<HouseholdMember> addPerson({
    required String name,
    required String role,
  }) => _api.createPerson(name: name, role: role);

  @override
  Future<HouseholdMember> updatePerson({
    required String id,
    required String name,
    required String role,
  }) => _api.updatePerson(id: id, name: name, role: role);

  @override
  Future<void> deletePerson(String id) => _api.deletePerson(id);

  @override
  Future<AppPreferences> updatePreferences(AppPreferences preferences) =>
      _api.updatePreferences(preferences);

  @override
  Future<List<BudgetModel>> getBudgets() => _api.fetchBudgets();

  @override
  Future<BudgetModel> createBudget({
    required String name,
    required String month,
    required double totalLimit,
    String? notes,
  }) => _api.createBudget(
    name: name,
    month: month,
    totalLimit: totalLimit,
    notes: notes,
  );

  @override
  Future<BudgetModel> updateBudget({
    required String id,
    String? name,
    double? totalLimit,
    String? notes,
  }) => _api.updateBudget(
    id: id,
    name: name,
    totalLimit: totalLimit,
    notes: notes,
  );

  @override
  Future<List<BudgetCategory>> getCategories() => _api.fetchCategories();

  @override
  Future<BudgetCategory> createCategory({
    required String name,
    required String description,
    required String iconKey,
    required String colorHex,
    required double budgetLimit,
    required int warningThresholdPercent,
    required bool notificationsEnabled,
  }) => _api.createCategory(
    name: name,
    description: description,
    iconKey: iconKey,
    colorHex: colorHex,
    budgetLimit: budgetLimit,
    warningThresholdPercent: warningThresholdPercent,
    notificationsEnabled: notificationsEnabled,
  );

  @override
  Future<BudgetCategory> updateCategory({
    required String id,
    String? name,
    String? description,
    String? iconKey,
    String? colorHex,
    double? budgetLimit,
    int? warningThresholdPercent,
    bool? notificationsEnabled,
  }) => _api.updateCategory(
    id: id,
    name: name,
    description: description,
    iconKey: iconKey,
    colorHex: colorHex,
    budgetLimit: budgetLimit,
    warningThresholdPercent: warningThresholdPercent,
    notificationsEnabled: notificationsEnabled,
  );

  @override
  Future<void> deleteCategory(String id) => _api.deleteCategory(id);

  @override
  Future<List<Expense>> getExpenses({
    String? categoryId,
    String? personId,
    String? month,
  }) => _api.fetchExpenses(
    categoryId: categoryId,
    personId: personId,
    month: month,
  );

  @override
  Future<Expense> createExpense({
    required String description,
    required double amount,
    required String categoryId,
    required DateTime date,
    String? personId,
    String? notes,
  }) => _api.createExpense(
    description: description,
    amount: amount,
    categoryId: categoryId,
    date: date,
    personId: personId,
    notes: notes,
  );

  @override
  Future<Expense> updateExpense({
    required String id,
    required String description,
    required double amount,
    required String categoryId,
    required DateTime date,
    String? personId,
    String? notes,
  }) => _api.updateExpense(
    id: id,
    description: description,
    amount: amount,
    categoryId: categoryId,
    date: date,
    personId: personId,
    notes: notes,
  );

  @override
  Future<void> deleteExpense(String id) => _api.deleteExpense(id);

  @override
  Future<StatisticsSummary> getStatisticsSummary({String? month}) =>
      _api.fetchStatisticsSummary(month: month);

  @override
  Future<List<CategoryStatisticsItem>> getCategoryStatistics({String? month}) =>
      _api.fetchCategoryStatistics(month: month);

  @override
  Future<List<MonthlyStatisticsItem>> getMonthlyStatistics() =>
      _api.fetchMonthlyStatistics();
}
