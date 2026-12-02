import 'package:material_ui/material_ui.dart';
import 'package:print_money/data/models/category_visuals.dart';

/// Budget limit status computed from actual expenses vs defined budget limit.
enum BudgetLimitStatus {
  unconfigured,
  healthy,
  approaching,
  reached,
  exceeded,
}

/// Represents a spending/savings category persisted in the backend.
class BudgetCategory {
  const BudgetCategory({
    required this.id,
    this.slug,
    required this.name,
    required this.description,
    required this.iconKey,
    required this.colorHex,
    required this.budgetLimit,
    required this.spentAmount,
    this.remainingAmount,
    this.usagePercent,
    this.limitStatus,
    this.warningThresholdPercent = 80,
    this.notificationsEnabled = true,
    this.isDefault = false,
  });

  factory BudgetCategory.fromJson(Map<String, dynamic> json) {
    final limit = (json['budgetLimit'] as num?)?.toDouble() ?? 0.0;
    final spent = (json['spentAmount'] as num?)?.toDouble() ?? 0.0;
    final remaining =
        (json['remainingAmount'] as num?)?.toDouble() ?? (limit - spent);
    final percent = (json['usagePercent'] as num?)?.round();
    final rawStatus = json['limitStatus'] as String?;

    return BudgetCategory(
      id: (json['id'] as String?) ?? '',
      slug: json['slug'] as String?,
      name: (json['name'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      iconKey: (json['icon'] as String?) ?? 'category',
      colorHex: (json['colorHex'] as String?) ?? '#64748B',
      budgetLimit: limit,
      spentAmount: spent,
      remainingAmount: remaining,
      usagePercent: percent,
      limitStatus: _parseStatus(rawStatus),
      warningThresholdPercent:
          (json['warningThresholdPercent'] as num?)?.round() ?? 80,
      notificationsEnabled: (json['notificationsEnabled'] as bool?) ?? true,
      isDefault: (json['isDefault'] as bool?) ?? false,
    );
  }

  final String id;
  final String? slug;
  final String name;
  final String description;
  final String iconKey;
  final String colorHex;
  final double budgetLimit;
  final double spentAmount;
  final double? remainingAmount;
  final int? usagePercent;
  final BudgetLimitStatus? limitStatus;
  final int warningThresholdPercent;
  final bool notificationsEnabled;
  final bool isDefault;

  IconData get icon => CategoryVisuals.iconFromKey(iconKey);
  Color get color => CategoryVisuals.colorFromHex(colorHex);

  double get computedRemaining => remainingAmount ?? (budgetLimit - spentAmount);

  double get usageRatio {
    if (budgetLimit <= 0) {
      return 0;
    }
    return spentAmount / budgetLimit;
  }

  int get computedUsagePercent {
    if (usagePercent != null) {
      return usagePercent!;
    }
    if (budgetLimit <= 0) {
      return 0;
    }
    return (usageRatio * 100).round();
  }

  BudgetLimitStatus get status {
    if (limitStatus != null) {
      return limitStatus!;
    }
    if (budgetLimit <= 0) {
      return BudgetLimitStatus.unconfigured;
    }
    if (spentAmount > budgetLimit) {
      return BudgetLimitStatus.exceeded;
    }
    if (spentAmount == budgetLimit) {
      return BudgetLimitStatus.reached;
    }
    if (usageRatio * 100 >= warningThresholdPercent) {
      return BudgetLimitStatus.approaching;
    }
    return BudgetLimitStatus.healthy;
  }

  static BudgetLimitStatus? _parseStatus(String? raw) {
    return switch (raw) {
      'unconfigured' => BudgetLimitStatus.unconfigured,
      'healthy' => BudgetLimitStatus.healthy,
      'approaching' => BudgetLimitStatus.approaching,
      'reached' => BudgetLimitStatus.reached,
      'exceeded' => BudgetLimitStatus.exceeded,
      _ => null,
    };
  }

  BudgetCategory copyWith({
    String? name,
    String? description,
    String? iconKey,
    String? colorHex,
    double? budgetLimit,
    double? spentAmount,
    double? remainingAmount,
    int? usagePercent,
    BudgetLimitStatus? limitStatus,
    int? warningThresholdPercent,
    bool? notificationsEnabled,
  }) {
    return BudgetCategory(
      id: id,
      slug: slug,
      name: name ?? this.name,
      description: description ?? this.description,
      iconKey: iconKey ?? this.iconKey,
      colorHex: colorHex ?? this.colorHex,
      budgetLimit: budgetLimit ?? this.budgetLimit,
      spentAmount: spentAmount ?? this.spentAmount,
      remainingAmount: remainingAmount,
      usagePercent: usagePercent,
      limitStatus: limitStatus,
      warningThresholdPercent:
          warningThresholdPercent ?? this.warningThresholdPercent,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      isDefault: isDefault,
    );
  }
}
