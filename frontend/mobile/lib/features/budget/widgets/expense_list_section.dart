import 'package:material_ui/material_ui.dart';
import 'package:print_money/core/l10n/app_localizations.dart';
import 'package:print_money/core/utils/currency_formatter.dart';
import 'package:print_money/data/models/expense.dart';
import 'package:print_money/shared/themes/app_theme.dart';
import 'package:print_money/shared/widgets/app_card.dart';

/// Displays manually registered expenses with edit and delete actions.
class ExpenseListSection extends StatelessWidget {
  const ExpenseListSection({
    super.key,
    required this.expenses,
    required this.currencySymbol,
    required this.onEditExpense,
    required this.onDeleteExpense,
  });

  final List<Expense> expenses;
  final String currencySymbol;
  final ValueChanged<Expense> onEditExpense;
  final ValueChanged<Expense> onDeleteExpense;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final l10n = AppLocalizations.of(context);

    if (expenses.isEmpty) {
      return AppCard(
        child: Row(
          children: [
            Icon(
              Icons.receipt_long_outlined,
              color: tokens.textMuted,
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                l10n.noExpensesYet,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: tokens.textSecondary,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        for (var i = 0; i < expenses.length; i++) ...[
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            onTap: () => onEditExpense(expenses[i]),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: expenses[i].categoryColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    expenses[i].categoryIcon,
                    color: expenses[i].categoryColor,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        expenses[i].description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: tokens.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        [
                          expenses[i].categoryName,
                          l10n.formatDate(expenses[i].date),
                          if (expenses[i].personName != null)
                            expenses[i].personName!,
                        ].where((s) => s.isNotEmpty).join(' • '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: tokens.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      if (expenses[i].notes != null &&
                          expenses[i].notes!.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          expenses[i].notes!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: tokens.textMuted,
                                fontSize: 11,
                              ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      CurrencyFormatter.format(
                        expenses[i].amount,
                        symbol: currencySymbol,
                      ),
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: tokens.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: l10n.editExpense,
                          visualDensity: VisualDensity.compact,
                          onPressed: () => onEditExpense(expenses[i]),
                          icon: Icon(
                            Icons.edit_outlined,
                            size: 16,
                            color: tokens.textSecondary,
                          ),
                        ),
                        IconButton(
                          tooltip: l10n.delete,
                          visualDensity: VisualDensity.compact,
                          onPressed: () => onDeleteExpense(expenses[i]),
                          icon: const Icon(
                            Icons.delete_outline,
                            size: 16,
                            color: AppColors.danger,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (i < expenses.length - 1) const SizedBox(height: 10),
        ],
      ],
    );
  }
}
