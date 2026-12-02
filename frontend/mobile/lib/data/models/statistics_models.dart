import 'package:material_ui/material_ui.dart';
import 'package:print_money/data/models/budget_category.dart';
import 'package:print_money/data/models/category_visuals.dart';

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
  });

  factory StatisticsSummary.fromJson(Map<String, dynamic> json) {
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
