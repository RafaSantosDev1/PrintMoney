import 'package:print_money/core/constants/api_constants.dart';
import 'package:print_money/core/network/api_client.dart';
import 'package:print_money/data/models/budget_category.dart';
import 'package:print_money/data/models/budget_model.dart';
import 'package:print_money/data/models/expense.dart';
import 'package:print_money/data/models/statistics_models.dart';
import 'package:print_money/data/models/user_profile.dart';

/// Centralized REST API service for all PrintMoney backend endpoints.
class FinanceApiService {
  const FinanceApiService(this._apiClient);

  final ApiClient _apiClient;

  // Profile & Data deletion
  Future<Map<String, dynamic>> fetchProfile() async {
    final res = await _apiClient.get(ApiConstants.profileEndpoint);
    return (res['data'] as Map<String, dynamic>?) ?? const <String, dynamic>{};
  }

  Future<Map<String, dynamic>> updateProfile({
    required String name,
    required String subtitle,
    required int monthlyReferenceDay,
    double? monthlyIncome,
  }) async {
    final res = await _apiClient.put(
      ApiConstants.profileEndpoint,
      body: {
        'name': name,
        'subtitle': subtitle,
        'monthlyReferenceDay': monthlyReferenceDay,
        'monthlyIncome': ?monthlyIncome,
      },
    );
    return (res['data'] as Map<String, dynamic>?) ?? const <String, dynamic>{};
  }

  Future<void> deleteAllUserData() async {
    await _apiClient.delete(ApiConstants.profileDataEndpoint);
  }

  // Persons
  Future<List<HouseholdMember>> fetchPersons() async {
    final res = await _apiClient.get(ApiConstants.personsEndpoint);
    final list = (res['data'] as List<dynamic>?) ?? const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(HouseholdMember.fromJson)
        .toList();
  }

  Future<HouseholdMember> createPerson({
    required String name,
    required String role,
  }) async {
    final res = await _apiClient.post(
      ApiConstants.personsEndpoint,
      body: {'name': name, 'role': role},
    );
    return HouseholdMember.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<HouseholdMember> updatePerson({
    required String id,
    required String name,
    required String role,
  }) async {
    final res = await _apiClient.put(
      '${ApiConstants.personsEndpoint}/$id',
      body: {'name': name, 'role': role},
    );
    return HouseholdMember.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<void> deletePerson(String id) async {
    await _apiClient.delete('${ApiConstants.personsEndpoint}/$id');
  }

  // Categories
  Future<List<BudgetCategory>> fetchCategories() async {
    final res = await _apiClient.get(ApiConstants.categoriesEndpoint);
    final list = (res['data'] as List<dynamic>?) ?? const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(BudgetCategory.fromJson)
        .toList();
  }

  Future<BudgetCategory> createCategory({
    required String name,
    required String description,
    required String iconKey,
    required String colorHex,
    required double budgetLimit,
    required int warningThresholdPercent,
    required bool notificationsEnabled,
  }) async {
    final res = await _apiClient.post(
      ApiConstants.categoriesEndpoint,
      body: {
        'name': name,
        'description': description,
        'icon': iconKey,
        'colorHex': colorHex,
        'budgetLimit': budgetLimit,
        'warningThresholdPercent': warningThresholdPercent,
        'notificationsEnabled': notificationsEnabled,
      },
    );
    return BudgetCategory.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<BudgetCategory> updateCategory({
    required String id,
    String? name,
    String? description,
    String? iconKey,
    String? colorHex,
    double? budgetLimit,
    int? warningThresholdPercent,
    bool? notificationsEnabled,
  }) async {
    final body = <String, dynamic>{
      'name': ?name,
      'description': ?description,
      'icon': ?iconKey,
      'colorHex': ?colorHex,
      'budgetLimit': ?budgetLimit,
      'warningThresholdPercent': ?warningThresholdPercent,
      'notificationsEnabled': ?notificationsEnabled,
    };

    final res = await _apiClient.put(
      '${ApiConstants.categoriesEndpoint}/$id',
      body: body,
    );
    return BudgetCategory.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<void> deleteCategory(String id) async {
    await _apiClient.delete('${ApiConstants.categoriesEndpoint}/$id');
  }

  // Budgets
  Future<List<BudgetModel>> fetchBudgets() async {
    final res = await _apiClient.get(ApiConstants.budgetsEndpoint);
    final list = (res['data'] as List<dynamic>?) ?? const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(BudgetModel.fromJson)
        .toList();
  }

  Future<BudgetModel> createBudget({
    required String name,
    required String month,
    required double totalLimit,
    String? notes,
  }) async {
    final res = await _apiClient.post(
      ApiConstants.budgetsEndpoint,
      body: {
        'name': name,
        'month': month,
        'totalLimit': totalLimit,
        'notes': notes,
      },
    );
    return BudgetModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<BudgetModel> updateBudget({
    required String id,
    String? name,
    double? totalLimit,
    String? notes,
  }) async {
    final res = await _apiClient.put(
      '${ApiConstants.budgetsEndpoint}/$id',
      body: {
        'name': ?name,
        'totalLimit': ?totalLimit,
        'notes': ?notes,
      },
    );
    return BudgetModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  // Expenses
  Future<List<Expense>> fetchExpenses({
    String? categoryId,
    String? personId,
    String? month,
  }) async {
    final query = <String, String>{
      'categoryId': ?categoryId,
      'personId': ?personId,
      'month': ?month,
    };
    final res = await _apiClient.get(
      ApiConstants.expensesEndpoint,
      queryParameters: query.isEmpty ? null : query,
    );
    final list = (res['data'] as List<dynamic>?) ?? const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(Expense.fromJson)
        .toList();
  }

  Future<Expense> createExpense({
    required String description,
    required double amount,
    required String categoryId,
    required DateTime date,
    String? personId,
    String? notes,
  }) async {
    final res = await _apiClient.post(
      ApiConstants.expensesEndpoint,
      body: {
        'description': description,
        'amount': amount,
        'categoryId': categoryId,
        'date': date.toUtc().toIso8601String(),
        'personId': personId,
        'notes': notes,
      },
    );
    return Expense.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<Expense> updateExpense({
    required String id,
    required String description,
    required double amount,
    required String categoryId,
    required DateTime date,
    String? personId,
    String? notes,
  }) async {
    final res = await _apiClient.put(
      '${ApiConstants.expensesEndpoint}/$id',
      body: {
        'description': description,
        'amount': amount,
        'categoryId': categoryId,
        'date': date.toUtc().toIso8601String(),
        'personId': personId,
        'notes': notes,
      },
    );
    return Expense.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<void> deleteExpense(String id) async {
    await _apiClient.delete('${ApiConstants.expensesEndpoint}/$id');
  }

  // Preferences
  Future<AppPreferences> fetchPreferences() async {
    final res = await _apiClient.get(ApiConstants.preferencesEndpoint);
    return AppPreferences.fromJson(
      (res['data'] as Map<String, dynamic>?) ?? const <String, dynamic>{},
    );
  }

  Future<AppPreferences> updatePreferences(AppPreferences preferences) async {
    final res = await _apiClient.put(
      ApiConstants.preferencesEndpoint,
      body: preferences.toJson(),
    );
    return AppPreferences.fromJson(
      (res['data'] as Map<String, dynamic>?) ?? const <String, dynamic>{},
    );
  }

  // Statistics
  Future<StatisticsSummary> fetchStatisticsSummary({String? month}) async {
    final res = await _apiClient.get(
      ApiConstants.statisticsSummaryEndpoint,
      queryParameters: month != null ? {'month': month} : null,
    );
    return StatisticsSummary.fromJson(
      (res['data'] as Map<String, dynamic>?) ?? const <String, dynamic>{},
    );
  }

  Future<List<CategoryStatisticsItem>> fetchCategoryStatistics({
    String? month,
  }) async {
    final res = await _apiClient.get(
      ApiConstants.statisticsCategoriesEndpoint,
      queryParameters: month != null ? {'month': month} : null,
    );
    final list = (res['data'] as List<dynamic>?) ?? const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(CategoryStatisticsItem.fromJson)
        .toList();
  }

  Future<List<MonthlyStatisticsItem>> fetchMonthlyStatistics() async {
    final res = await _apiClient.get(ApiConstants.statisticsMonthlyEndpoint);
    final list = (res['data'] as List<dynamic>?) ?? const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(MonthlyStatisticsItem.fromJson)
        .toList();
  }
}
