import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:print_money/core/l10n/app_localizations.dart';
import 'package:print_money/core/utils/currency_formatter.dart';
import 'package:print_money/data/models/budget_category.dart';
import 'package:print_money/data/models/expense.dart';
import 'package:print_money/data/models/statistics_models.dart';
import 'package:print_money/features/budget/controllers/budget_controller.dart';
import 'package:print_money/features/profile/controllers/profile_controller.dart';
import 'package:print_money/features/statistics/controllers/statistics_controller.dart';
import 'package:print_money/features/statistics/widgets/monthly_insights_section.dart';
import 'package:print_money/shared/themes/app_theme.dart';
import 'package:print_money/shared/widgets/app_card.dart';
import 'package:print_money/shared/widgets/section_header.dart';
import 'package:print_money/shared/widgets/status_badge.dart';

/// Statistics screen presenting financial summary, category distribution,
/// budget vs actual comparison, monthly evolution, and expense history
/// computed strictly from recorded expenses.
class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({
    super.key,
    required this.statisticsController,
    required this.budgetController,
    required this.profileController,
    this.summaryTutorialKey,
  });

  final StatisticsController statisticsController;
  final BudgetController budgetController;
  final ProfileController profileController;
  final Key? summaryTutorialKey;

  Future<void> _openMonthlyIncomeDialog(
    BuildContext context,
    String currencySymbol,
  ) async {
    final l10n = AppLocalizations.of(context);
    final formKey = GlobalKey<FormState>();
    final currentIncome = profileController.profile.monthlyIncome;
    final incomeController = TextEditingController(
      text: currentIncome > 0 ? currentIncome.toStringAsFixed(2) : '',
    );

    final submitted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.editMonthlyIncomeTitle),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.editMonthlyIncomeHint,
                style: Theme.of(dialogContext).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: incomeController,
                autofocus: true,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: '${l10n.monthlyIncomeLabel} ($currencySymbol)',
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
            ],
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
      final raw = incomeController.text.trim();
      final parsed = raw.isEmpty
          ? 0.0
          : (double.tryParse(raw.replaceAll(',', '.')) ?? 0.0);
      final ok = await profileController.updateMonthlyIncome(parsed);
      if (ok && statisticsController.hasBackend) {
        await statisticsController.refresh();
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              ok
                  ? l10n.savedSuccessfully
                  : (profileController.errorMessage ??
                        l10n.backendOfflineBanner),
            ),
          ),
        );
      }
    }

    incomeController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final l10n = AppLocalizations.of(context);

    return ListenableBuilder(
      listenable: Listenable.merge([
        statisticsController,
        budgetController,
        profileController,
      ]),
      builder: (context, _) {
        final profile = profileController.profile;
        final currency = profile.preferences.currencySymbol;
        final expenses = budgetController.expenses;

        // Use backend statistics when available; fall back to local calculations
        // from actual recorded expenses if running offline or in local tests.
        final useLocal =
            !statisticsController.hasBackend ||
            statisticsController.errorMessage != null;

        final summary = useLocal
            ? StatisticsController.computeLocalSummary(
                categories: budgetController.categories,
                expenses: expenses,
                generalBudgetLimit: budgetController.generalBudget.totalLimit,
                personsCount: profile.householdCount,
                monthlyIncome: profile.monthlyIncome,
              )
            : statisticsController.summary;

        final categoryStats = useLocal
            ? _buildLocalCategoryStats(budgetController)
            : statisticsController.categoryStats;

        final monthlyStats = useLocal
            ? _buildLocalMonthlyStats(expenses)
            : statisticsController.monthlyStats;

        final slugByCategoryId = <String, String?>{
          for (final c in budgetController.categories) c.id: c.slug,
        };

        return LayoutBuilder(
          builder: (context, constraints) {
            final distributionCard = _CategoryDistributionCard(
              items: categoryStats,
              slugByCategoryId: slugByCategoryId,
              currencySymbol: currency,
            );
            final comparisonCard = _BudgetComparisonCard(
              items: categoryStats,
              slugByCategoryId: slugByCategoryId,
              currencySymbol: currency,
            );
            final monthlyCard = _MonthlyEvolutionCard(
              items: monthlyStats,
              currencySymbol: currency,
            );
            final historyCard = _ExpenseHistoryCard(
              expenses: expenses,
              currencySymbol: currency,
            );

            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 920),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                  children: [
                    SectionHeader(
                      title: l10n.statsTitle,
                      subtitle: l10n.statsSubtitle,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          StatusBadge(
                            label: l10n.peopleCount(summary.personsCount),
                            icon: Icons.group_outlined,
                            foregroundColor: tokens.accent,
                            backgroundColor: tokens.surface,
                          ),
                          const SizedBox(width: 4),
                          IconButton(
                            tooltip: l10n.refresh,
                            onPressed: statisticsController.isLoading
                                ? null
                                : () async {
                                    await Future.wait([
                                      budgetController.refreshAll(),
                                      statisticsController.refresh(),
                                    ]);
                                  },
                            icon: Icon(
                              Icons.refresh,
                              color: tokens.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (statisticsController.isLoading) ...[
                      const SizedBox(height: 12),
                      const LinearProgressIndicator(),
                    ],
                    if (statisticsController.errorMessage != null) ...[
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
                              onPressed: statisticsController.refresh,
                              child: Text(l10n.retry),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    _FinancialSummaryCard(
                      key: summaryTutorialKey,
                      summary: summary,
                      currencySymbol: currency,
                    ),
                    const SizedBox(height: 16),
                    distributionCard,
                    const SizedBox(height: 14),
                    comparisonCard,
                    const SizedBox(height: 14),
                    monthlyCard,
                    const SizedBox(height: 14),
                    historyCard,
                    const SizedBox(height: 14),
                    MonthlyInsightsSection(
                      summary: summary,
                      currencySymbol: currency,
                      onEditMonthlyIncome: () =>
                          _openMonthlyIncomeDialog(context, currency),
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

  List<CategoryStatisticsItem> _buildLocalCategoryStats(
    BudgetController budgetController,
  ) {
    final totalExpenses = budgetController.expenses.fold<double>(
      0,
      (sum, e) => sum + e.amount,
    );
    final spentMap = <String, double>{};
    final countMap = <String, int>{};
    for (final exp in budgetController.expenses) {
      spentMap[exp.categoryId] = (spentMap[exp.categoryId] ?? 0) + exp.amount;
      countMap[exp.categoryId] = (countMap[exp.categoryId] ?? 0) + 1;
    }

    return budgetController.categories.map((cat) {
      final spent = spentMap[cat.id] ?? 0;
      final limit = cat.budgetLimit;
      final usage = limit > 0 ? ((spent / limit) * 100).round() : 0;
      final share = totalExpenses > 0
          ? ((spent / totalExpenses) * 100).round()
          : 0;
      return CategoryStatisticsItem(
        categoryId: cat.id,
        name: cat.name,
        iconKey: cat.iconKey,
        colorHex: cat.colorHex,
        budgetLimit: limit,
        spentAmount: spent,
        remainingAmount: limit - spent,
        usagePercent: usage,
        sharePercent: share,
        expenseCount: countMap[cat.id] ?? 0,
        limitStatus: cat.status,
      );
    }).toList(growable: false);
  }

  List<MonthlyStatisticsItem> _buildLocalMonthlyStats(List<Expense> expenses) {
    final totals = <String, double>{};
    final counts = <String, int>{};
    for (final exp in expenses) {
      final key =
          '${exp.date.year.toString().padLeft(4, '0')}-'
          '${exp.date.month.toString().padLeft(2, '0')}';
      totals[key] = (totals[key] ?? 0) + exp.amount;
      counts[key] = (counts[key] ?? 0) + 1;
    }
    final keys = totals.keys.toList()..sort();
    return keys
        .map(
          (k) => MonthlyStatisticsItem(
            month: k,
            totalExpenses: totals[k] ?? 0,
            expenseCount: counts[k] ?? 0,
          ),
        )
        .toList(growable: false);
  }
}

class _FinancialSummaryCard extends StatelessWidget {
  const _FinancialSummaryCard({
    super.key,
    required this.summary,
    required this.currencySymbol,
  });

  final StatisticsSummary summary;
  final String currencySymbol;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final l10n = AppLocalizations.of(context);
    final hasBudget = summary.effectiveBudgetLimit > 0;
    final isOver = hasBudget && summary.remainingBudget < 0;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.insights_outlined,
                color: AppColors.statisticsAccent,
                size: 22,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.financialSummary,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: tokens.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              StatusBadge(
                label: '${summary.expenseCount} ${l10n.recordedCountLabel}',
                foregroundColor: tokens.accent,
                backgroundColor: tokens.surfaceAlt,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _KpiTile(
                  label: l10n.totalExpensesLabel,
                  value: CurrencyFormatter.format(
                    summary.totalExpenses,
                    symbol: currencySymbol,
                  ),
                  valueColor: tokens.textPrimary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _KpiTile(
                  label: l10n.definedBudget,
                  value: CurrencyFormatter.format(
                    summary.effectiveBudgetLimit,
                    symbol: currencySymbol,
                  ),
                  valueColor: tokens.accent,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _KpiTile(
                  label: isOver ? l10n.exceededBy : l10n.remaining,
                  value: hasBudget
                      ? CurrencyFormatter.format(
                          summary.remainingBudget.abs(),
                          symbol: currencySymbol,
                        )
                      : '—',
                  valueColor: !hasBudget
                      ? tokens.textSecondary
                      : isOver
                      ? AppColors.danger
                      : AppColors.positive,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: tokens.surfaceAlt,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: tokens.textSecondary,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: valueColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryDistributionCard extends StatelessWidget {
  const _CategoryDistributionCard({
    required this.items,
    required this.slugByCategoryId,
    required this.currencySymbol,
  });

  final List<CategoryStatisticsItem> items;
  final Map<String, String?> slugByCategoryId;
  final String currencySymbol;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final l10n = AppLocalizations.of(context);
    final active = items.where((i) => i.spentAmount > 0).toList()
      ..sort((a, b) => b.spentAmount.compareTo(a.spentAmount));

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.pie_chart_outline,
                color: AppColors.statisticsAccent,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.categoryDistribution,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: tokens.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (active.isEmpty)
            Text(
              l10n.noStatsDataYet,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: tokens.textSecondary,
              ),
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: 112,
                  height: 112,
                  child: CustomPaint(
                    painter: _DonutChartPainter(
                      segments: active
                          .map((e) => (value: e.spentAmount, color: e.color))
                          .toList(growable: false),
                      trackColor: tokens.surfaceAlt,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    children: [
                      for (final item in active.take(6)) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: item.color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  l10n.localizedCategoryName(
                                    slugByCategoryId[item.categoryId],
                                    item.name,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: tokens.textPrimary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${item.sharePercent}%',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: tokens.textSecondary,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                CurrencyFormatter.format(
                                  item.spentAmount,
                                  symbol: currencySymbol,
                                ),
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: tokens.textPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _DonutChartPainter extends CustomPainter {
  _DonutChartPainter({required this.segments, required this.trackColor});

  final List<({double value, Color color})> segments;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final total = segments.fold<double>(0, (s, item) => s + item.value);
    final strokeWidth = 16.0;
    final rect = Rect.fromLTWH(
      strokeWidth / 2,
      strokeWidth / 2,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );

    final bgPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawOval(rect, bgPaint);

    if (total <= 0) {
      return;
    }

    var startAngle = -math.pi / 2;
    for (final seg in segments) {
      final sweep = (seg.value / total) * math.pi * 2;
      final paint = Paint()
        ..color = seg.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect, startAngle, sweep, false, paint);
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) {
    return oldDelegate.segments != segments ||
        oldDelegate.trackColor != trackColor;
  }
}

class _BudgetComparisonCard extends StatelessWidget {
  const _BudgetComparisonCard({
    required this.items,
    required this.slugByCategoryId,
    required this.currencySymbol,
  });

  final List<CategoryStatisticsItem> items;
  final Map<String, String?> slugByCategoryId;
  final String currencySymbol;

  Color _statusColor(BudgetLimitStatus status) {
    return switch (status) {
      BudgetLimitStatus.exceeded => AppColors.danger,
      BudgetLimitStatus.reached || BudgetLimitStatus.approaching =>
        AppColors.warning,
      BudgetLimitStatus.healthy => AppColors.positive,
      BudgetLimitStatus.unconfigured => AppColors.textMuted,
    };
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final l10n = AppLocalizations.of(context);
    final relevant = items
        .where((i) => i.budgetLimit > 0 || i.spentAmount > 0)
        .toList(growable: false);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.bar_chart_outlined,
                color: AppColors.positive,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.budgetVsActual,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: tokens.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (relevant.isEmpty)
            Text(
              l10n.noStatsDataYet,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: tokens.textSecondary,
              ),
            )
          else
            Column(
              children: [
                for (var i = 0; i < relevant.length; i++) ...[
                  _ComparisonRow(
                    name: l10n.localizedCategoryName(
                      slugByCategoryId[relevant[i].categoryId],
                      relevant[i].name,
                    ),
                    icon: relevant[i].icon,
                    categoryColor: relevant[i].color,
                    barColor: _statusColor(relevant[i].limitStatus),
                    spent: relevant[i].spentAmount,
                    limit: relevant[i].budgetLimit,
                    usagePercent: relevant[i].usagePercent,
                    currencySymbol: currencySymbol,
                  ),
                  if (i < relevant.length - 1) const SizedBox(height: 12),
                ],
              ],
            ),
        ],
      ),
    );
  }
}

class _ComparisonRow extends StatelessWidget {
  const _ComparisonRow({
    required this.name,
    required this.icon,
    required this.categoryColor,
    required this.barColor,
    required this.spent,
    required this.limit,
    required this.usagePercent,
    required this.currencySymbol,
  });

  final String name;
  final IconData icon;
  final Color categoryColor;
  final Color barColor;
  final double spent;
  final double limit;
  final int usagePercent;
  final String currencySymbol;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final ratio = limit > 0 ? (spent / limit).clamp(0.0, 1.0) : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: categoryColor),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: tokens.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              limit > 0
                  ? '${CurrencyFormatter.format(spent, symbol: currencySymbol)} / '
                        '${CurrencyFormatter.format(limit, symbol: currencySymbol)} ($usagePercent%)'
                  : CurrencyFormatter.format(spent, symbol: currencySymbol),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: tokens.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 7,
            backgroundColor: tokens.surfaceAlt,
            valueColor: AlwaysStoppedAnimation<Color>(barColor),
          ),
        ),
      ],
    );
  }
}

class _MonthlyEvolutionCard extends StatelessWidget {
  const _MonthlyEvolutionCard({
    required this.items,
    required this.currencySymbol,
  });

  final List<MonthlyStatisticsItem> items;
  final String currencySymbol;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final l10n = AppLocalizations.of(context);
    final maxTotal = items.fold<double>(
      0,
      (maxVal, item) => item.totalExpenses > maxVal ? item.totalExpenses : maxVal,
    );

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.show_chart_outlined,
                color: tokens.accent,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.monthlyEvolution,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: tokens.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (items.isEmpty)
            Text(
              l10n.noStatsDataYet,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: tokens.textSecondary,
              ),
            )
          else
            Container(
              padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
              decoration: BoxDecoration(
                color: tokens.surfaceAlt,
                borderRadius: BorderRadius.circular(14),
              ),
              child: SizedBox(
                height: 136,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    for (final item in items.reversed.take(6).toList().reversed)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  CurrencyFormatter.format(
                                    item.totalExpenses,
                                    symbol: currencySymbol,
                                  ),
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: tokens.textPrimary,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 10,
                                      ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 260),
                                width: 22,
                                height: maxTotal > 0
                                    ? math.max(
                                        10,
                                        (item.totalExpenses / maxTotal) * 74,
                                      )
                                    : 10,
                                decoration: BoxDecoration(
                                  color: AppColors.positive,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                l10n.formatMonth(item.month),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: tokens.textSecondary,
                                      fontSize: 10,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ExpenseHistoryCard extends StatelessWidget {
  const _ExpenseHistoryCard({
    required this.expenses,
    required this.currencySymbol,
  });

  final List<Expense> expenses;
  final String currencySymbol;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final l10n = AppLocalizations.of(context);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.history_outlined,
                color: AppColors.warning,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${l10n.expenseHistory} (${expenses.length})',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: tokens.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (expenses.isEmpty)
            Text(
              l10n.noStatsDataYet,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: tokens.textSecondary,
              ),
            )
          else
            Column(
              children: [
                for (var i = 0; i < math.min(expenses.length, 15); i++) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: expenses[i].categoryColor.withValues(
                              alpha: 0.14,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            expenses[i].categoryIcon,
                            color: expenses[i].categoryColor,
                            size: 16,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                expenses[i].description,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: tokens.textPrimary,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                              Text(
                                [
                                  if (expenses[i].categoryName.isNotEmpty)
                                    expenses[i].categoryName,
                                  l10n.formatDate(expenses[i].date),
                                  if (expenses[i].personName != null &&
                                      expenses[i].personName!.isNotEmpty)
                                    expenses[i].personName!,
                                ].join(' • '),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: tokens.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          CurrencyFormatter.format(
                            expenses[i].amount,
                            symbol: currencySymbol,
                          ),
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: tokens.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ],
                    ),
                  ),
                  if (i < math.min(expenses.length, 15) - 1)
                    Divider(height: 1, color: tokens.border),
                ],
              ],
            ),
        ],
      ),
    );
  }
}
