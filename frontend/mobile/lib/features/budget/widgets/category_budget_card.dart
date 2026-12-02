import 'package:material_ui/material_ui.dart';
import 'package:print_money/core/utils/currency_formatter.dart';
import 'package:print_money/data/models/budget_category.dart';
import 'package:print_money/shared/themes/app_theme.dart';
import 'package:print_money/shared/widgets/app_card.dart';
import 'package:print_money/shared/widgets/status_badge.dart';

/// Card representing an individual expense/savings category with budget progress.
class CategoryBudgetCard extends StatelessWidget {
  const CategoryBudgetCard({
    super.key,
    required this.category,
    required this.currencySymbol,
    required this.showPercentages,
    required this.compact,
    required this.globalAlertsEnabled,
    required this.onTap,
    required this.onToggleNotifications,
  });

  final BudgetCategory category;
  final String currencySymbol;
  final bool showPercentages;
  final bool compact;
  final bool globalAlertsEnabled;
  final VoidCallback onTap;
  final VoidCallback onToggleNotifications;

  Color get _indicatorColor {
    return switch (category.status) {
      BudgetLimitStatus.healthy => AppColors.positive,
      BudgetLimitStatus.warning => AppColors.warning,
      BudgetLimitStatus.exceeded => AppColors.danger,
    };
  }

  String? get _statusLabel {
    if (!globalAlertsEnabled || !category.notificationsEnabled) {
      return null;
    }
    return switch (category.status) {
      BudgetLimitStatus.healthy => null,
      BudgetLimitStatus.warning => 'Perto do limite',
      BudgetLimitStatus.exceeded => 'Limite excedido',
    };
  }

  @override
  Widget build(BuildContext context) {
    final isExceeded = category.status == BudgetLimitStatus.exceeded;
    final progressValue = category.usageRatio.clamp(0.0, 1.0);
    final statusBadgeLabel = _statusLabel;

    return AppCard(
      onTap: onTap,
      padding: EdgeInsets.all(compact ? 14 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: category.color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  category.icon,
                  color: category.color,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (!compact) ...[
                      const SizedBox(height: 2),
                      Text(
                        category.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                tooltip: category.notificationsEnabled
                    ? 'Desativar alertas desta categoria'
                    : 'Ativar alertas desta categoria',
                onPressed: onToggleNotifications,
                icon: Icon(
                  category.notificationsEnabled
                      ? Icons.notifications_active_outlined
                      : Icons.notifications_off_outlined,
                  size: 20,
                  color: category.notificationsEnabled && globalAlertsEnabled
                      ? AppColors.primary
                      : AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progressValue,
              minHeight: 7,
              backgroundColor: AppColors.background,
              valueColor: AlwaysStoppedAnimation<Color>(_indicatorColor),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  isExceeded
                      ? 'Excedido: ${CurrencyFormatter.format(category.remainingAmount.abs(), symbol: currencySymbol)}'
                      : 'Disponível: ${CurrencyFormatter.format(category.remainingAmount, symbol: currencySymbol)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isExceeded
                        ? AppColors.danger
                        : AppColors.positive,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Limite: ${CurrencyFormatter.format(category.budgetLimit, symbol: currencySymbol)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          if (statusBadgeLabel != null || showPercentages) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: statusBadgeLabel != null
                        ? StatusBadge(
                            label: statusBadgeLabel,
                            foregroundColor: _indicatorColor,
                            backgroundColor: _indicatorColor.withValues(
                              alpha: 0.14,
                            ),
                          )
                        : Text(
                            'Alerta a partir de ${category.warningThresholdPercent}%',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: AppColors.textMuted,
                                  fontSize: 11,
                                ),
                          ),
                  ),
                ),
                if (showPercentages) ...[
                  const SizedBox(width: 8),
                  Text(
                    '${category.usagePercent}% usado',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}
