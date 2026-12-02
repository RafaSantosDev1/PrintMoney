import 'package:material_ui/material_ui.dart';
import 'package:print_money/core/errors/api_exception.dart';
import 'package:print_money/data/models/budget_category.dart';
import 'package:print_money/data/models/budget_model.dart';
import 'package:print_money/data/models/expense.dart';
import 'package:print_money/data/models/user_profile.dart';
import 'package:print_money/data/repositories/finance_repository.dart';
import 'package:print_money/data/services/demo_budget_service.dart';

/// Manages budgets, categories, and manually recorded expenses backed by REST API.
class BudgetController extends ChangeNotifier {
  BudgetController({
    this._repository,
    List<BudgetCategory>? initialCategories,
    List<Expense>? initialExpenses,
    BudgetModel? initialGeneralBudget,
  }) : _categories = List<BudgetCategory>.from(
         initialCategories ?? const DemoBudgetService().loadInitialCategories(),
       ),
       _expenses = List<Expense>.from(initialExpenses ?? const []),
       _generalBudget =
           initialGeneralBudget ??
           const BudgetModel(
             id: 'general',
             name: 'Orçamento Mensal',
             month: 'general',
             totalLimit: 0,
           );

  final FinanceRepository? _repository;

  List<BudgetCategory> _categories;
  List<Expense> _expenses;
  BudgetModel _generalBudget;

  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;
  int _localIdSeq = 100;

  List<BudgetCategory> get categories => List.unmodifiable(_categories);
  List<Expense> get expenses => List.unmodifiable(_expenses);
  BudgetModel get generalBudget => _generalBudget;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;

  double get allocatedCategoryBudgets =>
      _categories.fold(0, (sum, item) => sum + item.budgetLimit);

  double get effectiveTotalBudget => _generalBudget.totalLimit > 0
      ? _generalBudget.totalLimit
      : allocatedCategoryBudgets;

  double get totalSpent =>
      _categories.fold(0, (sum, item) => sum + item.spentAmount);

  double get totalRemaining => effectiveTotalBudget - totalSpent;

  double get overallRatio {
    if (effectiveTotalBudget <= 0) {
      return 0;
    }
    return (totalSpent / effectiveTotalBudget).clamp(0.0, 1.0);
  }

  List<BudgetCategory> exceededAlertCategories(NotificationPreferences notif) {
    if (!notif.enabled || !notif.notifyOnExceed) {
      return const [];
    }
    return _categories
        .where(
          (item) =>
              item.notificationsEnabled &&
              item.status == BudgetLimitStatus.exceeded,
        )
        .toList(growable: false);
  }

  List<BudgetCategory> reachedAlertCategories(NotificationPreferences notif) {
    if (!notif.enabled || !notif.notifyOnReach) {
      return const [];
    }
    return _categories
        .where(
          (item) =>
              item.notificationsEnabled &&
              item.status == BudgetLimitStatus.reached,
        )
        .toList(growable: false);
  }

  List<BudgetCategory> approachingAlertCategories(
    NotificationPreferences notif,
  ) {
    if (!notif.enabled || !notif.notifyOnApproach) {
      return const [];
    }
    return _categories
        .where(
          (item) =>
              item.notificationsEnabled &&
              item.status == BudgetLimitStatus.approaching,
        )
        .toList(growable: false);
  }

  Future<void> refreshAll() async {
    final repo = _repository;
    if (repo == null) {
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait<Object>([
        repo.getCategories(),
        repo.getBudgets(),
        repo.getExpenses(),
      ]);

      _categories = results[0] as List<BudgetCategory>;
      final budgets = results[1] as List<BudgetModel>;
      if (budgets.isNotEmpty) {
        _generalBudget = budgets.firstWhere(
          (b) => b.month == 'general',
          orElse: () => budgets.first,
        );
      }
      _expenses = results[2] as List<Expense>;
    } on ApiException catch (error) {
      _errorMessage = error.message;
    } catch (_) {
      _errorMessage = 'Unable to load budget data from backend.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> saveGeneralBudget({
    required double totalLimit,
    String? name,
  }) async {
    final safeLimit = totalLimit < 0 ? 0.0 : totalLimit;
    final repo = _repository;
    if (repo == null) {
      _generalBudget = BudgetModel(
        id: _generalBudget.id,
        name: name ?? _generalBudget.name,
        month: _generalBudget.month,
        totalLimit: safeLimit,
      );
      notifyListeners();
      return true;
    }

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (_generalBudget.id.isNotEmpty && _generalBudget.id != 'general') {
        _generalBudget = await repo.updateBudget(
          id: _generalBudget.id,
          name: name ?? _generalBudget.name,
          totalLimit: safeLimit,
        );
      } else {
        _generalBudget = await repo.createBudget(
          name: name ?? 'Orçamento Mensal',
          month: 'general',
          totalLimit: safeLimit,
        );
      }
      return true;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (_) {
      _errorMessage = 'Failed to save overall budget.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> createCategory({
    required String name,
    required String description,
    required String iconKey,
    required String colorHex,
    required double budgetLimit,
    required int warningThresholdPercent,
    required bool notificationsEnabled,
  }) async {
    final repo = _repository;
    if (repo == null) {
      _categories.add(
        BudgetCategory(
          id: 'cat_${_localIdSeq++}',
          name: name.trim(),
          description: description.trim(),
          iconKey: iconKey,
          colorHex: colorHex,
          budgetLimit: budgetLimit < 0 ? 0 : budgetLimit,
          spentAmount: 0,
          warningThresholdPercent: warningThresholdPercent.clamp(10, 99),
          notificationsEnabled: notificationsEnabled,
        ),
      );
      notifyListeners();
      return true;
    }

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await repo.createCategory(
        name: name.trim(),
        description: description.trim(),
        iconKey: iconKey,
        colorHex: colorHex,
        budgetLimit: budgetLimit < 0 ? 0 : budgetLimit,
        warningThresholdPercent: warningThresholdPercent.clamp(10, 99),
        notificationsEnabled: notificationsEnabled,
      );
      _categories = await repo.getCategories();
      return true;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (_) {
      _errorMessage = 'Failed to create category.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> updateCategory({
    required String categoryId,
    String? name,
    String? description,
    String? iconKey,
    String? colorHex,
    required double budgetLimit,
    required int warningThresholdPercent,
    required bool notificationsEnabled,
  }) async {
    final repo = _repository;
    if (repo == null) {
      final index = _categories.indexWhere((item) => item.id == categoryId);
      if (index == -1) {
        return false;
      }
      _categories[index] = _categories[index].copyWith(
        name: name?.trim(),
        description: description?.trim(),
        iconKey: iconKey,
        colorHex: colorHex,
        budgetLimit: budgetLimit < 0 ? 0 : budgetLimit,
        warningThresholdPercent: warningThresholdPercent.clamp(10, 99),
        notificationsEnabled: notificationsEnabled,
      );
      notifyListeners();
      return true;
    }

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await repo.updateCategory(
        id: categoryId,
        name: name?.trim(),
        description: description?.trim(),
        iconKey: iconKey,
        colorHex: colorHex,
        budgetLimit: budgetLimit < 0 ? 0 : budgetLimit,
        warningThresholdPercent: warningThresholdPercent.clamp(10, 99),
        notificationsEnabled: notificationsEnabled,
      );
      _categories = await repo.getCategories();
      return true;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (_) {
      _errorMessage = 'Failed to update category.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> toggleCategoryNotifications(String categoryId) async {
    final index = _categories.indexWhere((item) => item.id == categoryId);
    if (index == -1) {
      return false;
    }
    final current = _categories[index];
    return updateCategory(
      categoryId: categoryId,
      budgetLimit: current.budgetLimit,
      warningThresholdPercent: current.warningThresholdPercent,
      notificationsEnabled: !current.notificationsEnabled,
    );
  }

  Future<bool> deleteCategory(String categoryId) async {
    final repo = _repository;
    if (repo == null) {
      _categories.removeWhere((c) => c.id == categoryId);
      _expenses.removeWhere((e) => e.categoryId == categoryId);
      notifyListeners();
      return true;
    }

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await repo.deleteCategory(categoryId);
      await refreshAll();
      return true;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      _isSaving = false;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = 'Failed to delete category.';
      _isSaving = false;
      notifyListeners();
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> addExpense({
    required String description,
    required double amount,
    required String categoryId,
    required DateTime date,
    String? personId,
    String? personName,
    String? notes,
  }) async {
    final repo = _repository;
    if (repo == null) {
      final catIndex = _categories.indexWhere((c) => c.id == categoryId);
      if (catIndex == -1) {
        return false;
      }
      final cat = _categories[catIndex];
      _expenses.insert(
        0,
        Expense(
          id: 'exp_${_localIdSeq++}',
          description: description.trim(),
          amount: amount,
          categoryId: categoryId,
          categoryName: cat.name,
          categoryIconKey: cat.iconKey,
          categoryColorHex: cat.colorHex,
          personId: personId,
          personName: personName,
          date: date,
          notes: notes?.trim(),
        ),
      );
      _recalculateLocalSpent();
      notifyListeners();
      return true;
    }

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await repo.createExpense(
        description: description.trim(),
        amount: amount,
        categoryId: categoryId,
        date: date,
        personId: personId,
        notes: (notes != null && notes.trim().isNotEmpty) ? notes.trim() : null,
      );
      await refreshAll();
      return true;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (_) {
      _errorMessage = 'Failed to add expense.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> updateExpense({
    required String id,
    required String description,
    required double amount,
    required String categoryId,
    required DateTime date,
    String? personId,
    String? personName,
    String? notes,
  }) async {
    final repo = _repository;
    if (repo == null) {
      final idx = _expenses.indexWhere((e) => e.id == id);
      final catIndex = _categories.indexWhere((c) => c.id == categoryId);
      if (idx == -1 || catIndex == -1) {
        return false;
      }
      final cat = _categories[catIndex];
      _expenses[idx] = Expense(
        id: id,
        description: description.trim(),
        amount: amount,
        categoryId: categoryId,
        categoryName: cat.name,
        categoryIconKey: cat.iconKey,
        categoryColorHex: cat.colorHex,
        personId: personId,
        personName: personName,
        date: date,
        notes: notes?.trim(),
      );
      _recalculateLocalSpent();
      notifyListeners();
      return true;
    }

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await repo.updateExpense(
        id: id,
        description: description.trim(),
        amount: amount,
        categoryId: categoryId,
        date: date,
        personId: personId,
        notes: (notes != null && notes.trim().isNotEmpty) ? notes.trim() : null,
      );
      await refreshAll();
      return true;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (_) {
      _errorMessage = 'Failed to update expense.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> deleteExpense(String id) async {
    final repo = _repository;
    if (repo == null) {
      _expenses.removeWhere((e) => e.id == id);
      _recalculateLocalSpent();
      notifyListeners();
      return true;
    }

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await repo.deleteExpense(id);
      await refreshAll();
      return true;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (_) {
      _errorMessage = 'Failed to delete expense.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  void _recalculateLocalSpent() {
    final totals = <String, double>{};
    for (final exp in _expenses) {
      totals[exp.categoryId] = (totals[exp.categoryId] ?? 0) + exp.amount;
    }
    _categories = _categories
        .map(
          (c) => c.copyWith(spentAmount: totals[c.id] ?? 0),
        )
        .toList();
  }
}
