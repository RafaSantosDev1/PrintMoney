import 'package:material_ui/material_ui.dart';
import 'package:print_money/core/l10n/app_localizations.dart';
import 'package:print_money/core/utils/currency_formatter.dart';
import 'package:print_money/data/models/statistics_models.dart';
import 'package:print_money/shared/themes/app_theme.dart';
import 'package:print_money/shared/widgets/app_card.dart';

/// Displays the monthly analytics cards:
/// 1. Média diária de gastos (Daily spending average)
/// 2. Taxa de poupança (Savings rate)
class MonthlyInsightsSection extends StatelessWidget {
  const MonthlyInsightsSection({
    super.key,
    required this.summary,
    required this.currencySymbol,
    required this.onEditMonthlyIncome,
  });

  final StatisticsSummary summary;
  final String currencySymbol;
  final VoidCallback onEditMonthlyIncome;

  @override
  Widget build(BuildContext context) {
    final dailyAverageCard = _DailyAverageCard(
      summary: summary,
      currencySymbol: currencySymbol,
    );
    final savingsCard = _SavingsRateCard(
      summary: summary,
      currencySymbol: currencySymbol,
      onEditIncome: onEditMonthlyIncome,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final useTwoColumns = constraints.maxWidth >= 600;
        if (useTwoColumns) {
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: dailyAverageCard),
                const SizedBox(width: 12),
                Expanded(child: savingsCard),
              ],
            ),
          );
        }

        return Column(
          children: [
            dailyAverageCard,
            const SizedBox(height: 12),
            savingsCard,
          ],
        );
      },
    );
  }
}

class _DailyAverageCard extends StatelessWidget {
  const _DailyAverageCard({
    required this.summary,
    required this.currencySymbol,
  });

  final StatisticsSummary summary;
  final String currencySymbol;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final l10n = AppLocalizations.of(context);

    return AppCard(
      key: const ValueKey<String>('stat_card_daily_average'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _MetricIconBadge(
                icon: Icons.today_outlined,
                color: tokens.accent,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.dailyAverageTitle,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: tokens.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    CurrencyFormatter.format(
                      summary.dailyAverageSpending,
                      symbol: currencySymbol,
                    ),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: tokens.textPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                l10n.perDaySuffix,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: tokens.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            l10n.dailyAverageSubtitle(
              summary.daysElapsed,
              CurrencyFormatter.format(
                summary.currentMonthExpenses,
                symbol: currencySymbol,
              ),
            ),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: tokens.textSecondary,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _SavingsRateCard extends StatelessWidget {
  const _SavingsRateCard({
    required this.summary,
    required this.currencySymbol,
    required this.onEditIncome,
  });

  final StatisticsSummary summary;
  final String currencySymbol;
  final VoidCallback onEditIncome;

  String _formatPercent(double value) {
    final fixed = value.toStringAsFixed(1);
    return fixed.endsWith('.0') ? '${value.round()}%' : '$fixed%';
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final l10n = AppLocalizations.of(context);
    final rate = summary.savingsRatePercent;
    final hasBase = rate != null && summary.savingsBaseAmount > 0;
    final isPositive = summary.savedAmount >= 0;

    final accentColor = !hasBase
        ? tokens.textSecondary
        : isPositive
        ? AppColors.positive
        : AppColors.danger;

    final detailText = !hasBase
        ? l10n.savingsRateHintUnconfigured
        : summary.usesIncomeBase
        ? l10n.savingsRateIncomeDetail(
            CurrencyFormatter.format(
              summary.savedAmount.abs(),
              symbol: currencySymbol,
            ),
            isPositive,
          )
        : l10n.savingsRateBudgetFallbackDetail(
            CurrencyFormatter.format(
              summary.savedAmount.abs(),
              symbol: currencySymbol,
            ),
            isPositive,
          );

    return AppCard(
      key: const ValueKey<String>('stat_card_savings_rate'),
      onTap: onEditIncome,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _MetricIconBadge(
                icon: Icons.savings_outlined,
                color: accentColor,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.savingsRateTitle,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: tokens.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                key: const ValueKey<String>('edit_monthly_income_button'),
                tooltip: l10n.editMonthlyIncomeTitle,
                visualDensity: VisualDensity.compact,
                onPressed: onEditIncome,
                icon: Icon(
                  Icons.edit_outlined,
                  size: 18,
                  color: tokens.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            hasBase ? _formatPercent(rate) : '—',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: accentColor,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            detailText,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: tokens.textSecondary,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricIconBadge extends StatelessWidget {
  const _MetricIconBadge({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Icon(icon, color: color, size: 18),
    );
  }
}
