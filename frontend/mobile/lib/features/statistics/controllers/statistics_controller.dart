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

  /// Computes an up-to-date [StatisticsSummary] (including savings rate,
  /// daily average spending, monthly forecast, and top growing category)
  /// purely from locally available expenses, categories, budget, and income.
  static StatisticsSummary computeLocalSummary({
    required List<BudgetCategory> categories,
    required List<Expense> expenses,
    required double generalBudgetLimit,
    required int personsCount,
    double monthlyIncome = 0,
    DateTime? now,
  }) {
    final referenceNow = now ?? DateTime.now();
    final targetYear = referenceNow.year;
    final targetMonth = referenceNow.month;
    final currentMonthKey =
        '${targetYear.toString().padLeft(4, '0')}-'
        '${targetMonth.toString().padLeft(2, '0')}';

    final prevYear = targetMonth == 1 ? targetYear - 1 : targetYear;
    final prevMonth = targetMonth == 1 ? 12 : targetMonth - 1;
    final previousMonthKey =
        '${prevYear.toString().padLeft(4, '0')}-'
        '${prevMonth.toString().padLeft(2, '0')}';

    final daysInMonth = DateTime(targetYear, targetMonth + 1, 0).day;
    final daysElapsed = referenceNow.day.clamp(1, daysInMonth);

    final totalExpenses = _roundMoney(
      expenses.fold<double>(0, (sum, item) => sum + item.amount),
    );
    final allocated = _roundMoney(
      categories.fold<double>(0, (sum, item) => sum + item.budgetLimit),
    );
    final effectiveBudget = generalBudgetLimit > 0
        ? _roundMoney(generalBudgetLimit)
        : allocated;
    final remaining = _roundMoney(effectiveBudget - totalExpenses);
    final usagePercent = effectiveBudget > 0
        ? ((totalExpenses / effectiveBudget) * 100).round()
        : 0;

    var currentMonthExpenses = 0.0;
    final currentSpentByCategory = <String, double>{};
    final previousSpentByCategory = <String, double>{};

    for (final exp in expenses) {
      if (exp.date.year == targetYear && exp.date.month == targetMonth) {
        currentMonthExpenses += exp.amount;
        currentSpentByCategory[exp.categoryId] =
            (currentSpentByCategory[exp.categoryId] ?? 0) + exp.amount;
      } else if (exp.date.year == prevYear && exp.date.month == prevMonth) {
        previousSpentByCategory[exp.categoryId] =
            (previousSpentByCategory[exp.categoryId] ?? 0) + exp.amount;
      }
    }
    currentMonthExpenses = _roundMoney(currentMonthExpenses);

    final normalizedIncome = _roundMoney(monthlyIncome > 0 ? monthlyIncome : 0);
    final usesIncomeBase = normalizedIncome > 0;
    final savingsBase = usesIncomeBase ? normalizedIncome : effectiveBudget;
    final savedAmount = savingsBase > 0
        ? _roundMoney(savingsBase - currentMonthExpenses)
        : 0.0;
    final savingsRatePercent = savingsBase > 0
        ? _roundOneDecimal((savedAmount / savingsBase) * 100)
        : null;

    final dailyAverage = daysElapsed > 0
        ? _roundMoney(currentMonthExpenses / daysElapsed)
        : 0.0;
    final monthlyForecast = _roundMoney(dailyAverage * daysInMonth);

    TopGrowingCategoryStat? topGrowing;
    for (final cat in categories) {
      final curr = _roundMoney(currentSpentByCategory[cat.id] ?? 0);
      final prev = _roundMoney(previousSpentByCategory[cat.id] ?? 0);
      final growthAmount = _roundMoney(curr - prev);
      if (growthAmount <= 0) {
        continue;
      }
      if (topGrowing == null ||
          growthAmount > topGrowing.growthAmount ||
          (growthAmount == topGrowing.growthAmount &&
              curr > topGrowing.currentMonthSpent)) {
        topGrowing = TopGrowingCategoryStat(
          categoryId: cat.id,
          slug: cat.slug,
          name: cat.name,
          iconKey: cat.iconKey,
          colorHex: cat.colorHex,
          currentMonthSpent: curr,
          previousMonthSpent: prev,
          growthAmount: growthAmount,
          growthPercent: prev > 0 ? ((growthAmount / prev) * 100).round() : null,
          currentMonth: currentMonthKey,
          previousMonth: previousMonthKey,
        );
      }
    }

    return StatisticsSummary(
      totalExpenses: totalExpenses,
      expenseCount: expenses.length,
      generalBudgetLimit: _roundMoney(generalBudgetLimit),
      allocatedCategoryBudgets: allocated,
      effectiveBudgetLimit: effectiveBudget,
      remainingBudget: remaining,
      usagePercent: usagePercent,
      personsCount: personsCount,
      categoriesCount: categories.length,
      monthlyIncome: normalizedIncome,
      currentMonth: currentMonthKey,
      previousMonth: previousMonthKey,
      currentMonthExpenses: currentMonthExpenses,
      daysElapsed: daysElapsed,
      daysInMonth: daysInMonth,
      savingsBaseAmount: savingsBase,
      usesIncomeBase: usesIncomeBase,
      savedAmount: savedAmount,
      savingsRatePercent: savingsRatePercent,
      dailyAverageSpending: dailyAverage,
      monthlyForecast: monthlyForecast,
      topGrowingCategory: topGrowing,
    );
  }

  static double _roundMoney(double value) => (value * 100).round() / 100;

  static double _roundOneDecimal(double value) => (value * 10).round() / 10;

  /// Computes equivalent statistics locally from real recorded expenses
  /// (used when no backend repository is attached, e.g. offline/tests).
  void syncFromLocal({
    required List<BudgetCategory> categories,
    required List<Expense> expenses,
    required double generalBudgetLimit,
    required int personsCount,
    double monthlyIncome = 0,
    DateTime? now,
  }) {
    _summary = computeLocalSummary(
      categories: categories,
      expenses: expenses,
      generalBudgetLimit: generalBudgetLimit,
      personsCount: personsCount,
      monthlyIncome: monthlyIncome,
      now: now,
    );

    final totalExpenses = _summary.totalExpenses;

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
