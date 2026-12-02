import 'package:material_ui/material_ui.dart';
import 'package:print_money/core/errors/api_exception.dart';
import 'package:print_money/data/models/budget_category.dart';
import 'package:print_money/data/models/expense.dart';
import 'package:print_money/data/models/statistics_models.dart';
import 'package:print_money/data/repositories/finance_repository.dart';

/// Manages financial statistics calculated strictly from recorded expenses,
/// backed by `/api/statistics/*` with local calculation fallback when offline.
class StatisticsController extends ChangeNotifier {
  StatisticsController({this._repository});

  final FinanceRepository? _repository;

  StatisticsSummary _summary = const StatisticsSummary();
  List<CategoryStatisticsItem> _categoryStats = const [];
  List<MonthlyStatisticsItem> _monthlyStats = const [];
  bool _isLoading = false;
  String? _errorMessage;

  StatisticsSummary get summary => _summary;
  List<CategoryStatisticsItem> get categoryStats =>
      List.unmodifiable(_categoryStats);
  List<MonthlyStatisticsItem> get monthlyStats =>
      List.unmodifiable(_monthlyStats);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  bool get hasBackend => _repository != null;

  /// Loads summary, category distribution, and monthly evolution from the API.
  Future<void> refresh({String? month}) async {
    final repo = _repository;
    if (repo == null) {
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait<Object>([
        repo.getStatisticsSummary(month: month),
        repo.getCategoryStatistics(month: month),
        repo.getMonthlyStatistics(),
      ]);

      _summary = results[0] as StatisticsSummary;
      _categoryStats = results[1] as List<CategoryStatisticsItem>;
      _monthlyStats = results[2] as List<MonthlyStatisticsItem>;
    } on ApiException catch (error) {
      _errorMessage = error.message;
    } catch (_) {
      _errorMessage = 'Unable to load statistics from backend.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Computes equivalent statistics locally from real recorded expenses
  /// (used when no backend repository is attached, e.g. offline/tests).
  void syncFromLocal({
    required List<BudgetCategory> categories,
    required List<Expense> expenses,
    required double generalBudgetLimit,
    required int personsCount,
  }) {
    final totalExpenses = expenses.fold<double>(
      0,
      (sum, item) => sum + item.amount,
    );
    final allocated = categories.fold<double>(
      0,
      (sum, item) => sum + item.budgetLimit,
    );
    final effectiveBudget = generalBudgetLimit > 0
        ? generalBudgetLimit
        : allocated;
    final remaining = effectiveBudget - totalExpenses;
    final usagePercent = effectiveBudget > 0
        ? ((totalExpenses / effectiveBudget) * 100).round()
        : 0;

    _summary = StatisticsSummary(
      totalExpenses: totalExpenses,
      expenseCount: expenses.length,
      generalBudgetLimit: generalBudgetLimit,
      allocatedCategoryBudgets: allocated,
      effectiveBudgetLimit: effectiveBudget,
      remainingBudget: remaining,
      usagePercent: usagePercent,
      personsCount: personsCount,
      categoriesCount: categories.length,
    );

    final spentByCategory = <String, double>{};
    final countByCategory = <String, int>{};
    final monthlyTotals = <String, double>{};
    final monthlyCounts = <String, int>{};

    for (final exp in expenses) {
      spentByCategory[exp.categoryId] =
          (spentByCategory[exp.categoryId] ?? 0) + exp.amount;
      countByCategory[exp.categoryId] =
          (countByCategory[exp.categoryId] ?? 0) + 1;

      final monthKey =
          '${exp.date.year.toString().padLeft(4, '0')}-'
          '${exp.date.month.toString().padLeft(2, '0')}';
      monthlyTotals[monthKey] = (monthlyTotals[monthKey] ?? 0) + exp.amount;
      monthlyCounts[monthKey] = (monthlyCounts[monthKey] ?? 0) + 1;
    }

    _categoryStats = categories.map((cat) {
      final spent = spentByCategory[cat.id] ?? 0;
      final limit = cat.budgetLimit;
      final catRemaining = limit - spent;
      final catUsage = limit > 0 ? ((spent / limit) * 100).round() : 0;
      final share = totalExpenses > 0
          ? ((spent / totalExpenses) * 100).round()
          : 0;

      BudgetLimitStatus status;
      if (limit <= 0) {
        status = BudgetLimitStatus.unconfigured;
      } else if (spent > limit) {
        status = BudgetLimitStatus.exceeded;
      } else if (spent == limit) {
        status = BudgetLimitStatus.reached;
      } else if (catUsage >= cat.warningThresholdPercent) {
        status = BudgetLimitStatus.approaching;
      } else {
        status = BudgetLimitStatus.healthy;
      }

      return CategoryStatisticsItem(
        categoryId: cat.id,
        name: cat.name,
        iconKey: cat.iconKey,
        colorHex: cat.colorHex,
        budgetLimit: limit,
        spentAmount: spent,
        remainingAmount: catRemaining,
        usagePercent: catUsage,
        sharePercent: share,
        expenseCount: countByCategory[cat.id] ?? 0,
        limitStatus: status,
      );
    }).toList(growable: false);

    final sortedMonths = monthlyTotals.keys.toList()..sort();
    _monthlyStats = sortedMonths
        .map(
          (m) => MonthlyStatisticsItem(
            month: m,
            totalExpenses: monthlyTotals[m] ?? 0,
            expenseCount: monthlyCounts[m] ?? 0,
          ),
        )
        .toList(growable: false);

    notifyListeners();
  }
}
