import 'package:material_ui/material_ui.dart';
import 'package:print_money/data/models/budget_category.dart';
import 'package:print_money/data/models/category_visuals.dart';

/// Category with the largest positive spending increase compared to the previous month.
class TopGrowingCategoryStat {
  const TopGrowingCategoryStat({
    required this.categoryId,
    this.slug,
    required this.name,
    required this.iconKey,
    required this.colorHex,
    required this.currentMonthSpent,
    required this.previousMonthSpent,
    required this.growthAmount,
    this.growthPercent,
    required this.currentMonth,
    required this.previousMonth,
  });

  factory TopGrowingCategoryStat.fromJson(Map<String, dynamic> json) {
    return TopGrowingCategoryStat(
      categoryId: (json['categoryId'] as String?) ?? '',
      slug: json['slug'] as String?,
      name: (json['name'] as String?) ?? '',
      iconKey: (json['icon'] as String?) ?? 'category',
      colorHex: (json['colorHex'] as String?) ?? '#64748B',
      currentMonthSpent: (json['currentMonthSpent'] as num?)?.toDouble() ?? 0,
      previousMonthSpent: (json['previousMonthSpent'] as num?)?.toDouble() ?? 0,
      growthAmount: (json['growthAmount'] as num?)?.toDouble() ?? 0,
      growthPercent: (json['growthPercent'] as num?)?.round(),
      currentMonth: (json['currentMonth'] as String?) ?? '',
      previousMonth: (json['previousMonth'] as String?) ?? '',
    );
  }

  final String categoryId;
  final String? slug;
  final String name;
  final String iconKey;
  final String colorHex;
  final double currentMonthSpent;
  final double previousMonthSpent;
  final double growthAmount;
  final int? growthPercent;
  final String currentMonth;
  final String previousMonth;

  IconData get icon => CategoryVisuals.iconFromKey(iconKey);
  Color get color => CategoryVisuals.colorFromHex(colorHex);
}

/// Overall statistics summary calculated from recorded expenses.
class StatisticsSummary {
  const StatisticsSummary({
    this.totalExpenses = 0,
    this.expenseCount = 0,
    this.generalBudgetLimit = 0,
    this.allocatedCategoryBudgets = 0,
    this.effectiveBudgetLimit = 0,
    this.remainingBudget = 0,
    this.usagePercent = 0,
    this.personsCount = 1,
    this.categoriesCount = 0,
    this.monthlyIncome = 0,
    this.currentMonth = '',
    this.previousMonth = '',
    this.currentMonthExpenses = 0,
    this.daysElapsed = 1,
    this.daysInMonth = 30,
    this.savingsBaseAmount = 0,
    this.usesIncomeBase = false,
    this.savedAmount = 0,
    this.savingsRatePercent,
    this.dailyAverageSpending = 0,
    this.monthlyForecast = 0,
    this.topGrowingCategory,
  });

  factory StatisticsSummary.fromJson(Map<String, dynamic> json) {
    final topGrowJson = json['topGrowingCategory'];
    return StatisticsSummary(
      totalExpenses: (json['totalExpenses'] as num?)?.toDouble() ?? 0,
      expenseCount: (json['expenseCount'] as num?)?.round() ?? 0,
      generalBudgetLimit:
          (json['generalBudgetLimit'] as num?)?.toDouble() ?? 0,
      allocatedCategoryBudgets:
          (json['allocatedCategoryBudgets'] as num?)?.toDouble() ?? 0,
      effectiveBudgetLimit:
          (json['effectiveBudgetLimit'] as num?)?.toDouble() ?? 0,
      remainingBudget: (json['remainingBudget'] as num?)?.toDouble() ?? 0,
      usagePercent: (json['usagePercent'] as num?)?.round() ?? 0,
      personsCount: (json['personsCount'] as num?)?.round() ?? 1,
      categoriesCount: (json['categoriesCount'] as num?)?.round() ?? 0,
      monthlyIncome: (json['monthlyIncome'] as num?)?.toDouble() ?? 0,
      currentMonth: (json['currentMonth'] as String?) ?? '',
      previousMonth: (json['previousMonth'] as String?) ?? '',
      currentMonthExpenses:
          (json['currentMonthExpenses'] as num?)?.toDouble() ?? 0,
      daysElapsed: (json['daysElapsed'] as num?)?.round() ?? 1,
      daysInMonth: (json['daysInMonth'] as num?)?.round() ?? 30,
      savingsBaseAmount: (json['savingsBaseAmount'] as num?)?.toDouble() ?? 0,
      usesIncomeBase: (json['usesIncomeBase'] as bool?) ?? false,
      savedAmount: (json['savedAmount'] as num?)?.toDouble() ?? 0,
      savingsRatePercent: (json['savingsRatePercent'] as num?)?.toDouble(),
      dailyAverageSpending:
          (json['dailyAverageSpending'] as num?)?.toDouble() ?? 0,
      monthlyForecast: (json['monthlyForecast'] as num?)?.toDouble() ?? 0,
      topGrowingCategory: topGrowJson is Map<String, dynamic>
          ? TopGrowingCategoryStat.fromJson(topGrowJson)
          : null,
    );
  }

  final double totalExpenses;
  final int expenseCount;
  final double generalBudgetLimit;
  final double allocatedCategoryBudgets;
  final double effectiveBudgetLimit;
  final double remainingBudget;
  final int usagePercent;
  final int personsCount;
  final int categoriesCount;
  final double monthlyIncome;
  final String currentMonth;
  final String previousMonth;
  final double currentMonthExpenses;
  final int daysElapsed;
  final int daysInMonth;
  final double savingsBaseAmount;
  final bool usesIncomeBase;
  final double savedAmount;
  final double? savingsRatePercent;
  final double dailyAverageSpending;
  final double monthlyForecast;
  final TopGrowingCategoryStat? topGrowingCategory;
}

/// Per-category distribution and budget comparison item.
class CategoryStatisticsItem {
  const CategoryStatisticsItem({
    required this.categoryId,
    required this.name,
    required this.iconKey,
    required this.colorHex,
    required this.budgetLimit,
    required this.spentAmount,
    required this.remainingAmount,
    required this.usagePercent,
    required this.sharePercent,
    required this.expenseCount,
    required this.limitStatus,
  });

  factory CategoryStatisticsItem.fromJson(Map<String, dynamic> json) {
    return CategoryStatisticsItem(
      categoryId: (json['categoryId'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      iconKey: (json['icon'] as String?) ?? 'category',
      colorHex: (json['colorHex'] as String?) ?? '#64748B',
      budgetLimit: (json['budgetLimit'] as num?)?.toDouble() ?? 0,
      spentAmount: (json['spentAmount'] as num?)?.toDouble() ?? 0,
      remainingAmount: (json['remainingAmount'] as num?)?.toDouble() ?? 0,
      usagePercent: (json['usagePercent'] as num?)?.round() ?? 0,
      sharePercent: (json['sharePercent'] as num?)?.round() ?? 0,
      expenseCount: (json['expenseCount'] as num?)?.round() ?? 0,
      limitStatus: _parseStatus(json['limitStatus'] as String?),
    );
  }

  final String categoryId;
  final String name;
  final String iconKey;
  final String colorHex;
  final double budgetLimit;
  final double spentAmount;
  final double remainingAmount;
  final int usagePercent;
  final int sharePercent;
  final int expenseCount;
  final BudgetLimitStatus limitStatus;

  IconData get icon => CategoryVisuals.iconFromKey(iconKey);
  Color get color => CategoryVisuals.colorFromHex(colorHex);

  static BudgetLimitStatus _parseStatus(String? raw) {
    return switch (raw) {
      'healthy' => BudgetLimitStatus.healthy,
      'approaching' => BudgetLimitStatus.approaching,
      'reached' => BudgetLimitStatus.reached,
      'exceeded' => BudgetLimitStatus.exceeded,
      _ => BudgetLimitStatus.unconfigured,
    };
  }
}

/// Monthly spending total for evolution display.
class MonthlyStatisticsItem {
  const MonthlyStatisticsItem({
    required this.month,
    required this.totalExpenses,
    required this.expenseCount,
  });

  factory MonthlyStatisticsItem.fromJson(Map<String, dynamic> json) {
    return MonthlyStatisticsItem(
      month: (json['month'] as String?) ?? '',
      totalExpenses: (json['totalExpenses'] as num?)?.toDouble() ?? 0,
      expenseCount: (json['expenseCount'] as num?)?.round() ?? 0,
    );
  }

  final String month;
  final double totalExpenses;
  final int expenseCount;
}
