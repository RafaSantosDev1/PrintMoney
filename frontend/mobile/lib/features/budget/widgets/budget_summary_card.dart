import 'package:material_ui/material_ui.dart';
import 'package:print_money/core/l10n/app_localizations.dart';
import 'package:print_money/core/utils/currency_formatter.dart';
import 'package:print_money/shared/themes/app_theme.dart';
import 'package:print_money/shared/widgets/app_card.dart';

/// Top summary card showing overall budget limit, real recorded spending,
/// and remaining balance with an edit action.
class BudgetSummaryCard extends StatelessWidget {
  const BudgetSummaryCard({
    super.key,
    required this.totalBudget,
    required this.totalSpent,
    required this.totalRemaining,
    required this.overallRatio,
    required this.currencySymbol,
    required this.showPercentages,
    required this.onEditGeneralBudget,
  });

  final double totalBudget;
  final double totalSpent;
  final double totalRemaining;
  final double overallRatio;
  final String currencySymbol;
  final bool showPercentages;
  final VoidCallback onEditGeneralBudget;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final l10n = AppLocalizations.of(context);
    final hasBudget = totalBudget > 0;
    final isOverBudget = hasBudget && totalRemaining < 0;
    final statusColor = isOverBudget
        ? AppColors.danger
        : overallRatio >= 0.85
        ? AppColors.warning
        : AppColors.positive;
    final usedPercent = hasBudget ? (overallRatio * 100).round() : 0;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.positive.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_outlined,
                  color: AppColors.positive,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      !hasBudget
                          ? l10n.generalBudget
                          : isOverBudget
                          ? l10n.exceededBy
                          : l10n.remaining,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: tokens.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hasBudget
                          ? CurrencyFormatter.format(
                              totalRemaining.abs(),
                              symbol: currencySymbol,
                            )
                          : l10n.noLimitSet,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: !hasBudget
                                ? tokens.textPrimary
                                : isOverBudget
                                ? AppColors.danger
                                : AppColors.positive,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: l10n.editGeneralBudget,
                onPressed: onEditGeneralBudget,
                icon: Icon(Icons.edit_outlined, color: tokens.accent),
              ),
              if (showPercentages && hasBudget)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$usedPercent%',
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: hasBudget ? overallRatio : 0,
              minHeight: 8,
              backgroundColor: tokens.surfaceAlt,
              valueColor: AlwaysStoppedAnimation<Color>(statusColor),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _MetricTile(
                  label: l10n.definedBudget,
                  value: CurrencyFormatter.format(
                    totalBudget,
                    symbol: currencySymbol,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MetricTile(
                  label: l10n.totalSpent,
                  value: CurrencyFormatter.format(
                    totalSpent,
                    symbol: currencySymbol,
                  ),
                  alignEnd: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    this.alignEnd = false,
  });

  final String label;
  final String value;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: tokens.textSecondary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: tokens.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
