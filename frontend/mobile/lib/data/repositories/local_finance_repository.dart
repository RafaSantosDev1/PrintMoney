import 'dart:convert';

import 'package:print_money/core/storage/local_preferences_storage.dart';
import 'package:print_money/data/models/budget_category.dart';
import 'package:print_money/data/models/budget_model.dart';
import 'package:print_money/data/models/expense.dart';
import 'package:print_money/data/models/statistics_models.dart';
import 'package:print_money/data/models/user_profile.dart';
import 'package:print_money/data/repositories/finance_repository.dart';
import 'package:print_money/data/services/demo_budget_service.dart';
import 'package:print_money/data/services/demo_profile_service.dart';
import 'package:print_money/features/statistics/controllers/statistics_controller.dart';

/// Fully persistent on-device [FinanceRepository] backed by [LocalPreferencesStorage]
/// (`SharedPreferences`), allowing the mobile APK to work 100% standalone without
/// requiring a running remote backend server.
class LocalFinanceRepository implements FinanceRepository {
  LocalFinanceRepository({LocalPreferencesStorage? storage})
    : _storage = storage ?? const SharedPreferencesStorage();

  static const String storageKey = 'print_money_local_database_v1';

  final LocalPreferencesStorage _storage;

  bool _loaded = false;
  late UserProfile _profile;
  late BudgetModel _generalBudget;
  late List<BudgetCategory> _categories;
  late List<Expense> _expenses;
  int _idSeq = 1;

  Future<void> _ensureLoaded() async {
    if (_loaded) {
      return;
    }

    _seedDefaults();

    try {
      final raw = await _storage.readString(storageKey);
      if (raw != null && raw.trim().isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          _hydrateFromMap(decoded);
        }
      }
    } catch (_) {
      // Keep clean default seed if stored JSON is unavailable or corrupted.
    }

    _loaded = true;
  }

  void _seedDefaults({AppPreferences? preservedPreferences}) {
    final defaultProfile = const DemoProfileService().loadInitialProfile();
    _profile = preservedPreferences != null
        ? defaultProfile.copyWith(preferences: preservedPreferences)
        : defaultProfile;
    _generalBudget = const BudgetModel(
      id: 'local_general',
      name: 'Orçamento Mensal',
      month: 'general',
      totalLimit: 0,
    );
    _categories = List<BudgetCategory>.from(
      const DemoBudgetService().loadInitialCategories(),
    );
    _expenses = <Expense>[];
    _idSeq = 1;
  }

  void _hydrateFromMap(Map<String, dynamic> map) {
    final seq = (map['idSeq'] as num?)?.round();
    if (seq != null && seq > 0) {
      _idSeq = seq;
    }

    final profileMap = map['profile'] as Map<String, dynamic>?;
    final membersRaw = map['members'] as List<dynamic>?;
    final prefsMap = map['preferences'] as Map<String, dynamic>?;

    if (profileMap != null) {
      final members =
          membersRaw
              ?.whereType<Map<String, dynamic>>()
              .map(HouseholdMember.fromJson)
              .toList() ??
          _profile.members;
      final preferences = prefsMap != null
          ? AppPreferences.fromJson(prefsMap)
          : _profile.preferences;

      _profile = UserProfile.fromApi(
        profileJson: profileMap,
        members: members.isEmpty ? _profile.members : members,
        preferences: preferences,
      );
    }

    final budgetMap = map['generalBudget'] as Map<String, dynamic>?;
    if (budgetMap != null) {
      _generalBudget = BudgetModel.fromJson(budgetMap);
    }

    final categoriesRaw = map['categories'] as List<dynamic>?;
    if (categoriesRaw != null) {
      final parsed = categoriesRaw
          .whereType<Map<String, dynamic>>()
          .map(BudgetCategory.fromJson)
          .toList();
      if (parsed.isNotEmpty) {
        _categories = parsed;
      }
    }

    final expensesRaw = map['expenses'] as List<dynamic>?;
    if (expensesRaw != null) {
      _expenses = expensesRaw
          .whereType<Map<String, dynamic>>()
          .map(Expense.fromJson)
          .toList();
    }

    _recomputeCategoriesAndExpenses();
  }

  Future<void> _persist() async {
    final payload = <String, dynamic>{
      'idSeq': _idSeq,
      'profile': {
        'name': _profile.name,
        'subtitle': _profile.subtitle,
        'monthlyReferenceDay': _profile.monthlyReferenceDay,
        'monthlyIncome': _profile.monthlyIncome,
      },
      'members': _profile.members
          .map((m) => {'id': m.id, 'name': m.name, 'role': m.role})
          .toList(),
      'preferences': _profile.preferences.toJson(),
      'generalBudget': {
        'id': _generalBudget.id,
        'name': _generalBudget.name,
        'month': _generalBudget.month,
        'totalLimit': _generalBudget.totalLimit,
        'notes': _generalBudget.notes,
      },
      'categories': _categories
          .map(
            (c) => {
              'id': c.id,
              'slug': c.slug,
              'name': c.name,
              'description': c.description,
              'icon': c.iconKey,
              'colorHex': c.colorHex,
              'budgetLimit': c.budgetLimit,
              'spentAmount': c.spentAmount,
              'warningThresholdPercent': c.warningThresholdPercent,
              'notificationsEnabled': c.notificationsEnabled,
              'isDefault': c.isDefault,
            },
          )
          .toList(),
      'expenses': _expenses
          .map(
            (e) => {
              'id': e.id,
              'description': e.description,
              'amount': e.amount,
              'categoryId': e.categoryId,
              'category': {
                'name': e.categoryName,
                'icon': e.categoryIconKey,
                'colorHex': e.categoryColorHex,
              },
              'personId': e.personId,
              'person': e.personName != null ? {'name': e.personName} : null,
              'date': e.date.toIso8601String(),
              'notes': e.notes,
            },
          )
          .toList(),
    };

    try {
      await _storage.writeString(storageKey, jsonEncode(payload));
    } catch (_) {
      // Ignore storage write errors in restricted environments.
    }
  }

  String _nextId(String prefix) => '${prefix}_${_idSeq++}';

  double _roundMoney(double value) => (value * 100).round() / 100;

  void _recomputeCategoriesAndExpenses() {
    final categoryById = <String, BudgetCategory>{
      for (final c in _categories) c.id: c,
    };
    final memberById = <String, HouseholdMember>{
      for (final m in _profile.members) m.id: m,
    };

    _expenses = _expenses
        .map((e) {
          final cat = categoryById[e.categoryId];
          final member = e.personId != null ? memberById[e.personId!] : null;
          return Expense(
            id: e.id,
            description: e.description,
            amount: _roundMoney(e.amount),
            categoryId: e.categoryId,
            categoryName: cat?.name ?? e.categoryName,
            categoryIconKey: cat?.iconKey ?? e.categoryIconKey,
            categoryColorHex: cat?.colorHex ?? e.categoryColorHex,
            personId: member != null ? e.personId : null,
            personName: member?.name,
            date: e.date,
            notes: e.notes,
          );
        })
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    final spentByCat = <String, double>{};
    for (final e in _expenses) {
      spentByCat[e.categoryId] = _roundMoney(
        (spentByCat[e.categoryId] ?? 0) + e.amount,
      );
    }

    _categories = _categories
        .map((cat) {
          final spent = spentByCat[cat.id] ?? 0.0;
          final remaining = _roundMoney(cat.budgetLimit - spent);
          final usagePercent = cat.budgetLimit > 0
              ? ((spent / cat.budgetLimit) * 100).round()
              : 0;
          return cat.copyWith(
            spentAmount: spent,
            remainingAmount: remaining,
            usagePercent: usagePercent,
            limitStatus: null,
          );
        })
        .toList();
  }

  @override
  Future<UserProfile> loadProfileBundle() async {
    await _ensureLoaded();
    return _profile;
  }

  @override
  Future<UserProfile> updateProfile({
    required String name,
    required String subtitle,
    required int monthlyReferenceDay,
    double? monthlyIncome,
  }) async {
    await _ensureLoaded();
    _profile = _profile.copyWith(
      name: name.trim(),
      subtitle: subtitle.trim(),
      monthlyReferenceDay: monthlyReferenceDay.clamp(1, 28),
      monthlyIncome: monthlyIncome != null
          ? _roundMoney(monthlyIncome < 0 ? 0 : monthlyIncome)
          : _profile.monthlyIncome,
    );
    await _persist();
    return _profile;
  }

  @override
  Future<void> deleteAllUserData() async {
    await _ensureLoaded();
    final preservedTheme = _profile.preferences.themeMode;
    final preservedLang = _profile.preferences.languageCode;
    _seedDefaults(
      preservedPreferences: AppPreferences(
        languageCode: preservedLang,
        themeMode: preservedTheme,
      ),
    );
    await _persist();
  }

  @override
  Future<HouseholdMember> addPerson({
    required String name,
    required String role,
  }) async {
    await _ensureLoaded();
    final member = HouseholdMember(
      id: _nextId('person'),
      name: name.trim(),
      role: role.trim().isEmpty ? 'Familiar' : role.trim(),
    );
    _profile = _profile.copyWith(members: [..._profile.members, member]);
    await _persist();
    return member;
  }

  @override
  Future<HouseholdMember> updatePerson({
    required String id,
    required String name,
    required String role,
  }) async {
    await _ensureLoaded();
    final updated = HouseholdMember(
      id: id,
      name: name.trim(),
      role: role.trim().isEmpty ? 'Familiar' : role.trim(),
    );
    _profile = _profile.copyWith(
      members: _profile.members
          .map((m) => m.id == id ? updated : m)
          .toList(growable: false),
    );
    _recomputeCategoriesAndExpenses();
    await _persist();
    return updated;
  }

  @override
  Future<void> deletePerson(String id) async {
    await _ensureLoaded();
    if (_profile.members.length <= 1) {
      return;
    }
    _profile = _profile.copyWith(
      members: _profile.members
          .where((m) => m.id != id)
          .toList(growable: false),
    );
    _recomputeCategoriesAndExpenses();
    await _persist();
  }

  @override
  Future<AppPreferences> updatePreferences(AppPreferences preferences) async {
    await _ensureLoaded();
    _profile = _profile.copyWith(preferences: preferences);
    await _persist();
    return preferences;
  }

  @override
  Future<List<BudgetModel>> getBudgets() async {
    await _ensureLoaded();
    return [_generalBudget];
  }

  @override
  Future<BudgetModel> createBudget({
    required String name,
    required String month,
    required double totalLimit,
    String? notes,
  }) async {
    await _ensureLoaded();
    _generalBudget = BudgetModel(
      id: _generalBudget.id.isEmpty ? 'local_general' : _generalBudget.id,
      name: name.trim().isEmpty ? 'Orçamento Mensal' : name.trim(),
      month: month,
      totalLimit: _roundMoney(totalLimit < 0 ? 0 : totalLimit),
      notes: notes,
    );
    await _persist();
    return _generalBudget;
  }

  @override
  Future<BudgetModel> updateBudget({
    required String id,
    String? name,
    double? totalLimit,
    String? notes,
  }) async {
    await _ensureLoaded();
    _generalBudget = BudgetModel(
      id: id.isEmpty ? _generalBudget.id : id,
      name: (name != null && name.trim().isNotEmpty)
          ? name.trim()
          : _generalBudget.name,
      month: _generalBudget.month,
      totalLimit: totalLimit != null
          ? _roundMoney(totalLimit < 0 ? 0 : totalLimit)
          : _generalBudget.totalLimit,
      notes: notes ?? _generalBudget.notes,
    );
    await _persist();
    return _generalBudget;
  }

  @override
  Future<List<BudgetCategory>> getCategories() async {
    await _ensureLoaded();
    _recomputeCategoriesAndExpenses();
    return List<BudgetCategory>.unmodifiable(_categories);
  }

  @override
  Future<BudgetCategory> createCategory({
    required String name,
    required String description,
    required String iconKey,
    required String colorHex,
    required double budgetLimit,
    required int warningThresholdPercent,
    required bool notificationsEnabled,
  }) async {
    await _ensureLoaded();
    final created = BudgetCategory(
      id: _nextId('cat'),
      name: name.trim(),
      description: description.trim(),
      iconKey: iconKey,
      colorHex: colorHex,
      budgetLimit: _roundMoney(budgetLimit < 0 ? 0 : budgetLimit),
      spentAmount: 0,
      warningThresholdPercent: warningThresholdPercent.clamp(10, 99),
      notificationsEnabled: notificationsEnabled,
    );
    _categories = [..._categories, created];
    _recomputeCategoriesAndExpenses();
    await _persist();
    return _categories.firstWhere((c) => c.id == created.id);
  }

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
  }) async {
    await _ensureLoaded();
    _categories = _categories
        .map(
          (c) => c.id == id
              ? c.copyWith(
                  name: name?.trim(),
                  description: description?.trim(),
                  iconKey: iconKey,
                  colorHex: colorHex,
                  budgetLimit: budgetLimit != null
                      ? _roundMoney(budgetLimit < 0 ? 0 : budgetLimit)
                      : c.budgetLimit,
                  warningThresholdPercent: warningThresholdPercent?.clamp(
                    10,
                    99,
                  ),
                  notificationsEnabled: notificationsEnabled,
                )
              : c,
        )
        .toList();
    _recomputeCategoriesAndExpenses();
    await _persist();
    return _categories.firstWhere((c) => c.id == id);
  }

  @override
  Future<void> deleteCategory(String id) async {
    await _ensureLoaded();
    _categories = _categories.where((c) => c.id != id).toList();
    _expenses = _expenses.where((e) => e.categoryId != id).toList();
    _recomputeCategoriesAndExpenses();
    await _persist();
  }

  @override
  Future<List<Expense>> getExpenses({
    String? categoryId,
    String? personId,
    String? month,
  }) async {
    await _ensureLoaded();
    _recomputeCategoriesAndExpenses();
    return _expenses
        .where((e) {
          if (categoryId != null && e.categoryId != categoryId) {
            return false;
          }
          if (personId != null && e.personId != personId) {
            return false;
          }
          if (month != null) {
            final key =
                '${e.date.year.toString().padLeft(4, '0')}-'
                '${e.date.month.toString().padLeft(2, '0')}';
            if (key != month) {
              return false;
            }
          }
          return true;
        })
        .toList(growable: false);
  }

  @override
  Future<Expense> createExpense({
    required String description,
    required double amount,
    required String categoryId,
    required DateTime date,
    String? personId,
    String? notes,
  }) async {
    await _ensureLoaded();
    final created = Expense(
      id: _nextId('exp'),
      description: description.trim(),
      amount: _roundMoney(amount),
      categoryId: categoryId,
      personId: personId,
      date: date,
      notes: notes?.trim(),
    );
    _expenses = [created, ..._expenses];
    _recomputeCategoriesAndExpenses();
    await _persist();
    return _expenses.firstWhere((e) => e.id == created.id);
  }

  @override
  Future<Expense> updateExpense({
    required String id,
    required String description,
    required double amount,
    required String categoryId,
    required DateTime date,
    String? personId,
    String? notes,
  }) async {
    await _ensureLoaded();
    _expenses = _expenses
        .map(
          (e) => e.id == id
              ? Expense(
                  id: id,
                  description: description.trim(),
                  amount: _roundMoney(amount),
                  categoryId: categoryId,
                  personId: personId,
                  date: date,
                  notes: notes?.trim(),
                )
              : e,
        )
        .toList();
    _recomputeCategoriesAndExpenses();
    await _persist();
    return _expenses.firstWhere((e) => e.id == id);
  }

  @override
  Future<void> deleteExpense(String id) async {
    await _ensureLoaded();
    _expenses = _expenses.where((e) => e.id != id).toList();
    _recomputeCategoriesAndExpenses();
    await _persist();
  }

  @override
  Future<StatisticsSummary> getStatisticsSummary({String? month}) async {
    await _ensureLoaded();
    _recomputeCategoriesAndExpenses();
    return StatisticsController.computeLocalSummary(
      categories: _categories,
      expenses: _expenses,
      generalBudgetLimit: _generalBudget.totalLimit,
      personsCount: _profile.householdCount,
      monthlyIncome: _profile.monthlyIncome,
    );
  }

  @override
  Future<List<CategoryStatisticsItem>> getCategoryStatistics({
    String? month,
  }) async {
    await _ensureLoaded();
    _recomputeCategoriesAndExpenses();
    final filtered = await getExpenses(month: month);
    final total = filtered.fold<double>(0, (sum, e) => sum + e.amount);
    final spentByCat = <String, double>{};
    final countByCat = <String, int>{};
    for (final exp in filtered) {
      spentByCat[exp.categoryId] = _roundMoney(
        (spentByCat[exp.categoryId] ?? 0) + exp.amount,
      );
      countByCat[exp.categoryId] = (countByCat[exp.categoryId] ?? 0) + 1;
    }

    return _categories
        .map((cat) {
          final spent = spentByCat[cat.id] ?? 0.0;
          final limit = cat.budgetLimit;
          final usage = limit > 0 ? ((spent / limit) * 100).round() : 0;
          final share = total > 0 ? ((spent / total) * 100).round() : 0;
          return CategoryStatisticsItem(
            categoryId: cat.id,
            name: cat.name,
            iconKey: cat.iconKey,
            colorHex: cat.colorHex,
            budgetLimit: limit,
            spentAmount: spent,
            remainingAmount: _roundMoney(limit - spent),
            usagePercent: usage,
            sharePercent: share,
            expenseCount: countByCat[cat.id] ?? 0,
            limitStatus: cat.status,
          );
        })
        .toList(growable: false);
  }

  @override
  Future<List<MonthlyStatisticsItem>> getMonthlyStatistics() async {
    await _ensureLoaded();
    final totals = <String, double>{};
    final counts = <String, int>{};
    for (final exp in _expenses) {
      final key =
          '${exp.date.year.toString().padLeft(4, '0')}-'
          '${exp.date.month.toString().padLeft(2, '0')}';
      totals[key] = _roundMoney((totals[key] ?? 0) + exp.amount);
      counts[key] = (counts[key] ?? 0) + 1;
    }
    final keys = totals.keys.toList()..sort();
    return keys
        .map(
          (k) => MonthlyStatisticsItem(
            month: k,
            totalExpenses: totals[k] ?? 0,
            expenseCount: counts[k] ?? 0,
          ),
        )
        .toList(growable: false);
  }
}
