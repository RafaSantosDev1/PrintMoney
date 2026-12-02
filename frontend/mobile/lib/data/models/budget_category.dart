import 'package:material_ui/material_ui.dart';

/// Visual budget health status derived from spent vs defined limit.
enum BudgetLimitStatus {
  healthy,
  warning,
  exceeded,
}

/// Represents a personal expense/savings budget category.
class BudgetCategory {
  const BudgetCategory({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
    required this.budgetLimit,
    required this.spentAmount,
    this.warningThresholdPercent = 80,
    this.notificationsEnabled = true,
  });

  final String id;
  final String name;
  final String description;
  final IconData icon;
  final Color color;
  final double budgetLimit;
  final double spentAmount;
  final int warningThresholdPercent;
  final bool notificationsEnabled;

  double get remainingAmount => budgetLimit - spentAmount;

  double get usageRatio {
    if (budgetLimit <= 0) {
      return spentAmount > 0 ? 1.0 : 0.0;
    }
    return spentAmount / budgetLimit;
  }

  int get usagePercent => (usageRatio * 100).round();

  BudgetLimitStatus get status {
    if (budgetLimit <= 0) {
      return spentAmount > 0
          ? BudgetLimitStatus.exceeded
          : BudgetLimitStatus.healthy;
    }
    if (spentAmount > budgetLimit) {
      return BudgetLimitStatus.exceeded;
    }
    if (usageRatio * 100 >= warningThresholdPercent) {
      return BudgetLimitStatus.warning;
    }
    return BudgetLimitStatus.healthy;
  }

  bool get hasActiveAlert =>
      notificationsEnabled && status != BudgetLimitStatus.healthy;

  BudgetCategory copyWith({
    String? name,
    String? description,
    IconData? icon,
    Color? color,
    double? budgetLimit,
    double? spentAmount,
    int? warningThresholdPercent,
    bool? notificationsEnabled,
  }) {
    return BudgetCategory(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      budgetLimit: budgetLimit ?? this.budgetLimit,
      spentAmount: spentAmount ?? this.spentAmount,
      warningThresholdPercent:
          warningThresholdPercent ?? this.warningThresholdPercent,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    );
  }
}
