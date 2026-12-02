import 'package:material_ui/material_ui.dart';
import 'package:print_money/data/models/budget_category.dart';
import 'package:print_money/features/budget/controllers/budget_controller.dart';
import 'package:print_money/features/budget/widgets/budget_alert_banner.dart';
import 'package:print_money/features/budget/widgets/budget_summary_card.dart';
import 'package:print_money/features/budget/widgets/category_budget_card.dart';
import 'package:print_money/features/budget/widgets/edit_category_sheet.dart';
import 'package:print_money/features/profile/controllers/profile_controller.dart';
import 'package:print_money/shared/themes/app_theme.dart';
import 'package:print_money/shared/widgets/section_header.dart';
import 'package:print_money/shared/widgets/status_badge.dart';

/// Main Budget screen displaying monthly overview, informative alerts,
/// and all editable spending/savings categories.
class BudgetScreen extends StatelessWidget {
  const BudgetScreen({
    super.key,
    required this.budgetController,
    required this.profileController,
  });

  final BudgetController budgetController;
  final ProfileController profileController;

  void _openEditCategorySheet(
    BuildContext context,
    BudgetCategory category,
    String currencySymbol,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => EditCategorySheet(
        category: category,
        currencySymbol: currencySymbol,
        onSave: ({
          required budgetLimit,
          required spentAmount,
          required warningThresholdPercent,
          required notificationsEnabled,
        }) {
          budgetController.updateCategory(
            categoryId: category.id,
            budgetLimit: budgetLimit,
            spentAmount: spentAmount,
            warningThresholdPercent: warningThresholdPercent,
            notificationsEnabled: notificationsEnabled,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([budgetController, profileController]),
      builder: (context, _) {
        final profile = profileController.profile;
        final prefs = profile.preferences;
        final categories = budgetController.categories;
        final peopleLabel = profile.householdCount == 1
            ? '1 pessoa'
            : '${profile.householdCount} pessoas';

        return LayoutBuilder(
          builder: (context, constraints) {
            final useTwoColumns = constraints.maxWidth >= 680;

            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 920),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                  children: [
                    SectionHeader(
                      title: 'Gestão financeira',
                      subtitle: 'Organiza o teu orçamento por categoria',
                      trailing: StatusBadge(
                        label: peopleLabel,
                        icon: Icons.group_outlined,
                        foregroundColor: AppColors.primary,
                        backgroundColor: AppColors.surface,
                      ),
                    ),
                    const SizedBox(height: 18),
                    BudgetSummaryCard(
                      totalBudget: budgetController.totalBudget,
                      totalSpent: budgetController.totalSpent,
                      totalRemaining: budgetController.totalRemaining,
                      overallRatio: budgetController.overallRatio,
                      currencySymbol: prefs.currencySymbol,
                      showPercentages: prefs.showPercentages,
                    ),
                    if (prefs.globalLimitAlerts &&
                        (budgetController.exceededAlertCategories.isNotEmpty ||
                            budgetController
                                .warningAlertCategories
                                .isNotEmpty)) ...[
                      const SizedBox(height: 14),
                      BudgetAlertBanner(
                        exceededCategories:
                            budgetController.exceededAlertCategories,
                        warningCategories:
                            budgetController.warningAlertCategories,
                      ),
                    ],
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        Text(
                          'Categorias (${categories.length})',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const Spacer(),
                        Text(
                          'Toca para editar',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (useTwoColumns)
                      _ResponsiveCategoryGrid(
                        categories: categories,
                        itemBuilder: (category) => CategoryBudgetCard(
                          category: category,
                          currencySymbol: prefs.currencySymbol,
                          showPercentages: prefs.showPercentages,
                          compact: prefs.compactCategoryCards,
                          globalAlertsEnabled: prefs.globalLimitAlerts,
                          onTap: () => _openEditCategorySheet(
                            context,
                            category,
                            prefs.currencySymbol,
                          ),
                          onToggleNotifications: () => budgetController
                              .toggleCategoryNotifications(category.id),
                        ),
                      )
                    else
                      Column(
                        children: [
                          for (var i = 0; i < categories.length; i++) ...[
                            CategoryBudgetCard(
                              category: categories[i],
                              currencySymbol: prefs.currencySymbol,
                              showPercentages: prefs.showPercentages,
                              compact: prefs.compactCategoryCards,
                              globalAlertsEnabled: prefs.globalLimitAlerts,
                              onTap: () => _openEditCategorySheet(
                                context,
                                categories[i],
                                prefs.currencySymbol,
                              ),
                              onToggleNotifications: () => budgetController
                                  .toggleCategoryNotifications(
                                    categories[i].id,
                                  ),
                            ),
                            if (i < categories.length - 1)
                              const SizedBox(height: 12),
                          ],
                        ],
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _ResponsiveCategoryGrid extends StatelessWidget {
  const _ResponsiveCategoryGrid({
    required this.categories,
    required this.itemBuilder,
  });

  final List<BudgetCategory> categories;
  final Widget Function(BudgetCategory category) itemBuilder;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < categories.length; i += 2) {
      final first = categories[i];
      final second = i + 1 < categories.length ? categories[i + 1] : null;
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: itemBuilder(first)),
            const SizedBox(width: 12),
            Expanded(
              child: second != null
                  ? itemBuilder(second)
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      );
      if (i + 2 < categories.length) {
        rows.add(const SizedBox(height: 12));
      }
    }
    return Column(children: rows);
  }
}
