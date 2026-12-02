import 'package:material_ui/material_ui.dart';
import 'package:print_money/data/models/budget_category.dart';
import 'package:print_money/data/services/demo_budget_service.dart';

/// Manages the user's budget categories, limits, and informative limit alerts.
class BudgetController extends ChangeNotifier {
  BudgetController({BudgetDataService? dataService})
    : _categories = List<BudgetCategory>.from(
        (dataService ?? const DemoBudgetService()).loadInitialCategories(),
      );

  final List<BudgetCategory> _categories;

  List<BudgetCategory> get categories => List.unmodifiable(_categories);

  double get totalBudget =>
      _categories.fold(0, (sum, item) => sum + item.budgetLimit);

  double get totalSpent =>
      _categories.fold(0, (sum, item) => sum + item.spentAmount);

  double get totalRemaining => totalBudget - totalSpent;

  double get overallRatio {
    if (totalBudget <= 0) {
      return 0;
    }
    return (totalSpent / totalBudget).clamp(0.0, 1.0);
  }

  List<BudgetCategory> get exceededAlertCategories => _categories
      .where(
        (item) =>
            item.notificationsEnabled &&
            item.status == BudgetLimitStatus.exceeded,
      )
      .toList(growable: false);

  List<BudgetCategory> get warningAlertCategories => _categories
      .where(
        (item) =>
            item.notificationsEnabled &&
            item.status == BudgetLimitStatus.warning,
      )
      .toList(growable: false);

  void updateCategory({
    required String categoryId,
    required double budgetLimit,
    required double spentAmount,
    required int warningThresholdPercent,
    required bool notificationsEnabled,
  }) {
    final index = _categories.indexWhere((item) => item.id == categoryId);
    if (index == -1) {
      return;
    }

    _categories[index] = _categories[index].copyWith(
      budgetLimit: budgetLimit < 0 ? 0 : budgetLimit,
      spentAmount: spentAmount < 0 ? 0 : spentAmount,
      warningThresholdPercent: warningThresholdPercent.clamp(50, 95),
      notificationsEnabled: notificationsEnabled,
    );
    notifyListeners();
  }

  void toggleCategoryNotifications(String categoryId) {
    final index = _categories.indexWhere((item) => item.id == categoryId);
    if (index == -1) {
      return;
    }

    final current = _categories[index];
    _categories[index] = current.copyWith(
      notificationsEnabled: !current.notificationsEnabled,
    );
    notifyListeners();
  }
}
