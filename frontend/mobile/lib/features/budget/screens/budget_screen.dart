import 'package:material_ui/material_ui.dart';
import 'package:print_money/core/l10n/app_localizations.dart';
import 'package:print_money/data/models/budget_category.dart';
import 'package:print_money/data/models/expense.dart';
import 'package:print_money/features/budget/controllers/budget_controller.dart';
import 'package:print_money/features/budget/widgets/budget_alert_banner.dart';
import 'package:print_money/features/budget/widgets/budget_summary_card.dart';
import 'package:print_money/features/budget/widgets/category_budget_card.dart';
import 'package:print_money/features/budget/widgets/edit_category_sheet.dart';
import 'package:print_money/features/budget/widgets/expense_form_sheet.dart';
import 'package:print_money/features/budget/widgets/expense_list_section.dart';
import 'package:print_money/features/profile/controllers/profile_controller.dart';
import 'package:print_money/shared/themes/app_theme.dart';
import 'package:print_money/shared/widgets/app_card.dart';
import 'package:print_money/shared/widgets/section_header.dart';
import 'package:print_money/shared/widgets/status_badge.dart';

/// Main Budget screen displaying overall budget summary, informative limit alerts,
/// editable categories, and manual expense management.
class BudgetScreen extends StatelessWidget {
  const BudgetScreen({
    super.key,
    required this.budgetController,
    required this.profileController,
    this.onBudgetChanged,
    this.summaryTutorialKey,
    this.actionsTutorialKey,
    this.categoriesTutorialKey,
  });

  final BudgetController budgetController;
  final ProfileController profileController;
  final VoidCallback? onBudgetChanged;
  final Key? summaryTutorialKey;
  final Key? actionsTutorialKey;
  final Key? categoriesTutorialKey;

  void _showFeedback(BuildContext context, bool success, String successMsg) {
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? successMsg
              : (budgetController.errorMessage ?? l10n.backendOfflineBanner),
        ),
      ),
    );
  }

  Future<void> _openGeneralBudgetDialog(
    BuildContext context,
    String currencySymbol,
  ) async {
    final l10n = AppLocalizations.of(context);
    final formKey = GlobalKey<FormState>();
    final currentLimit = budgetController.generalBudget.totalLimit;
    final limitController = TextEditingController(
      text: currentLimit > 0 ? currentLimit.toStringAsFixed(2) : '',
    );

    final submitted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.editGeneralBudget),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: limitController,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: '${l10n.generalBudget} ($currencySymbol)',
              hintText: '0.00',
            ),
            validator: (value) {
              final raw = (value ?? '').trim();
              if (raw.isEmpty) {
                return null;
              }
              final parsed = double.tryParse(raw.replaceAll(',', '.'));
              if (parsed == null || parsed < 0) {
                return l10n.invalidAmount;
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.of(dialogContext).pop(true);
              }
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );

    if (submitted == true && context.mounted) {
      final raw = limitController.text.trim();
      final parsed = raw.isEmpty
          ? 0.0
          : (double.tryParse(raw.replaceAll(',', '.')) ?? 0.0);
      final ok = await budgetController.saveGeneralBudget(totalLimit: parsed);
      if (ok) {
        onBudgetChanged?.call();
      }
      if (context.mounted) {
        _showFeedback(context, ok, l10n.savedSuccessfully);
      }
    }

    limitController.dispose();
  }

  void _openCategorySheet(
    BuildContext context, {
    BudgetCategory? existing,
    required String currencySymbol,
    required int defaultWarningThreshold,
  }) {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => EditCategorySheet(
        category: existing,
        currencySymbol: currencySymbol,
        defaultWarningThreshold: defaultWarningThreshold,
        onSave:
            ({
              required name,
              required description,
              required iconKey,
              required colorHex,
              required budgetLimit,
              required warningThresholdPercent,
              required notificationsEnabled,
            }) async {
              final ok = existing == null
                  ? await budgetController.createCategory(
                      name: name,
                      description: description,
                      iconKey: iconKey,
                      colorHex: colorHex,
                      budgetLimit: budgetLimit,
                      warningThresholdPercent: warningThresholdPercent,
                      notificationsEnabled: notificationsEnabled,
                    )
                  : await budgetController.updateCategory(
                      categoryId: existing.id,
                      name: name,
                      description: description,
                      iconKey: iconKey,
                      colorHex: colorHex,
                      budgetLimit: budgetLimit,
                      warningThresholdPercent: warningThresholdPercent,
                      notificationsEnabled: notificationsEnabled,
                    );
              if (ok) {
                onBudgetChanged?.call();
              }
              if (context.mounted) {
                _showFeedback(
                  context,
                  ok,
                  existing == null
                      ? l10n.addedSuccessfully
                      : l10n.savedSuccessfully,
                );
              }
            },
        onDelete: existing == null
            ? null
            : () async {
                final ok = await budgetController.deleteCategory(existing.id);
                if (ok) {
                  onBudgetChanged?.call();
                }
                if (context.mounted) {
                  _showFeedback(context, ok, l10n.deletedSuccessfully);
                }
              },
      ),
    );
  }

  void _openExpenseSheet(
    BuildContext context, {
    Expense? existing,
    required String currencySymbol,
  }) {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => ExpenseFormSheet(
        existing: existing,
        categories: budgetController.categories,
        members: profileController.profile.members,
        currencySymbol: currencySymbol,
        onSave:
            ({
              required description,
              required amount,
              required categoryId,
              required date,
              personId,
              personName,
              notes,
            }) async {
              final ok = existing == null
                  ? await budgetController.addExpense(
                      description: description,
                      amount: amount,
                      categoryId: categoryId,
                      date: date,
                      personId: personId,
                      personName: personName,
                      notes: notes,
                    )
                  : await budgetController.updateExpense(
                      id: existing.id,
                      description: description,
                      amount: amount,
                      categoryId: categoryId,
                      date: date,
                      personId: personId,
                      personName: personName,
                      notes: notes,
                    );
              if (ok) {
                onBudgetChanged?.call();
              }
              if (context.mounted) {
                _showFeedback(
                  context,
                  ok,
                  existing == null
                      ? l10n.addedSuccessfully
                      : l10n.savedSuccessfully,
                );
              }
            },
        onDelete: existing == null
            ? null
            : () async {
                final ok = await budgetController.deleteExpense(existing.id);
                if (ok) {
                  onBudgetChanged?.call();
                }
                if (context.mounted) {
                  _showFeedback(context, ok, l10n.deletedSuccessfully);
                }
              },
      ),
    );
  }

  Future<void> _confirmDeleteExpense(
    BuildContext context,
    Expense expense,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.confirmDeleteExpenseTitle),
        content: Text(l10n.confirmDeleteExpenseBody(expense.description)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final ok = await budgetController.deleteExpense(expense.id);
      if (ok) {
        onBudgetChanged?.call();
      }
      if (context.mounted) {
        _showFeedback(context, ok, l10n.deletedSuccessfully);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final l10n = AppLocalizations.of(context);

    return ListenableBuilder(
      listenable: Listenable.merge([budgetController, profileController]),
      builder: (context, _) {
        final profile = profileController.profile;
        final prefs = profile.preferences;
        final notif = prefs.notifications;
        final categories = budgetController.categories;
        final expenses = budgetController.expenses;

        final exceeded = budgetController.exceededAlertCategories(notif);
        final reached = budgetController.reachedAlertCategories(notif);
        final approaching = budgetController.approachingAlertCategories(notif);
        final hasAlerts =
            exceeded.isNotEmpty || reached.isNotEmpty || approaching.isNotEmpty;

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
                      title: l10n.budgetHeaderTitle,
                      subtitle: l10n.budgetHeaderSubtitle,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          StatusBadge(
                            label: l10n.peopleCount(profile.householdCount),
                            icon: Icons.group_outlined,
                            foregroundColor: tokens.accent,
                            backgroundColor: tokens.surface,
                          ),
                          const SizedBox(width: 4),
                          IconButton(
                            tooltip: l10n.refresh,
                            onPressed: budgetController.isLoading
                                ? null
                                : budgetController.refreshAll,
                            icon: Icon(
                              Icons.refresh,
                              color: tokens.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (budgetController.isLoading ||
                        budgetController.isSaving) ...[
                      const SizedBox(height: 12),
                      const LinearProgressIndicator(),
                    ],
                    if (budgetController.errorMessage != null) ...[
                      const SizedBox(height: 12),
                      AppCard(
                        padding: const EdgeInsets.all(12),
                        backgroundColor: AppColors.warning.withValues(
                          alpha: 0.12,
                        ),
                        borderColor: AppColors.warning.withValues(alpha: 0.4),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.cloud_off_outlined,
                              color: AppColors.warning,
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                l10n.backendOfflineBanner,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                            TextButton(
                              onPressed: budgetController.refreshAll,
                              child: Text(l10n.retry),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    BudgetSummaryCard(
                      key: summaryTutorialKey,
                      totalBudget: budgetController.effectiveTotalBudget,
                      totalSpent: budgetController.totalSpent,
                      totalRemaining: budgetController.totalRemaining,
                      overallRatio: budgetController.overallRatio,
                      currencySymbol: prefs.currencySymbol,
                      showPercentages: prefs.showPercentages,
                      onEditGeneralBudget: () => _openGeneralBudgetDialog(
                        context,
                        prefs.currencySymbol,
                      ),
                    ),
                    if (hasAlerts) ...[
                      const SizedBox(height: 14),
                      BudgetAlertBanner(
                        exceededCategories: exceeded,
                        reachedCategories: reached,
                        approachingCategories: approaching,
                      ),
                    ],
                    const SizedBox(height: 16),
                    Wrap(
                      key: actionsTutorialKey,
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        FilledButton.icon(
                          onPressed: categories.isEmpty
                              ? null
                              : () => _openExpenseSheet(
                                  context,
                                  currencySymbol: prefs.currencySymbol,
                                ),
                          icon: const Icon(Icons.add, size: 18),
                          label: Text(l10n.addExpense),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => _openCategorySheet(
                            context,
                            currencySymbol: prefs.currencySymbol,
                            defaultWarningThreshold:
                                notif.defaultWarningThreshold,
                          ),
                          icon: const Icon(Icons.create_new_folder_outlined,
                              size: 18),
                          label: Text(l10n.addCategory),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Row(
                      key: categoriesTutorialKey,
                      children: [
                        Text(
                          '${l10n.categoriesTitle} (${categories.length})',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: tokens.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const Spacer(),
                        Text(
                          l10n.edit,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: tokens.textSecondary),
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
                          notifications: notif,
                          onTap: () => _openCategorySheet(
                            context,
                            existing: category,
                            currencySymbol: prefs.currencySymbol,
                            defaultWarningThreshold:
                                notif.defaultWarningThreshold,
                          ),
                          onToggleNotifications: () async {
                            final ok = await budgetController
                                .toggleCategoryNotifications(category.id);
                            if (ok) {
                              onBudgetChanged?.call();
                            }
                          },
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
                              notifications: notif,
                              onTap: () => _openCategorySheet(
                                context,
                                existing: categories[i],
                                currencySymbol: prefs.currencySymbol,
                                defaultWarningThreshold:
                                    notif.defaultWarningThreshold,
                              ),
                              onToggleNotifications: () async {
                                final ok = await budgetController
                                    .toggleCategoryNotifications(
                                      categories[i].id,
                                    );
                                if (ok) {
                                  onBudgetChanged?.call();
                                }
                              },
                            ),
                            if (i < categories.length - 1)
                              const SizedBox(height: 12),
                          ],
                        ],
                      ),
                    const SizedBox(height: 26),
                    Text(
                      '${l10n.recentExpensesTitle} (${expenses.length})',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: tokens.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ExpenseListSection(
                      expenses: expenses,
                      currencySymbol: prefs.currencySymbol,
                      onEditExpense: (expense) => _openExpenseSheet(
                        context,
                        existing: expense,
                        currencySymbol: prefs.currencySymbol,
                      ),
                      onDeleteExpense: (expense) =>
                          _confirmDeleteExpense(context, expense),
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
