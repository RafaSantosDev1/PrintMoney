import 'package:material_ui/material_ui.dart';
import 'package:print_money/core/l10n/app_localizations.dart';
import 'package:print_money/core/utils/currency_formatter.dart';
import 'package:print_money/data/models/budget_category.dart';
import 'package:print_money/data/models/user_profile.dart';
import 'package:print_money/shared/themes/app_theme.dart';
import 'package:print_money/shared/widgets/app_card.dart';
import 'package:print_money/shared/widgets/status_badge.dart';

/// Card displaying a single category's budget, real spent amount, remaining balance,
/// usage percentage, and limit status badge.
class CategoryBudgetCard extends StatelessWidget {
  const CategoryBudgetCard({
    super.key,
    required this.category,
    required this.currencySymbol,
    required this.showPercentages,
    required this.compact,
    required this.notifications,
    required this.onTap,
    required this.onToggleNotifications,
  });

  final BudgetCategory category;
  final String currencySymbol;
  final bool showPercentages;
  final bool compact;
  final NotificationPreferences notifications;
  final VoidCallback onTap;
  final VoidCallback onToggleNotifications;

  Color get _indicatorColor {
    return switch (category.status) {
      BudgetLimitStatus.unconfigured => AppColors.textMuted,
      BudgetLimitStatus.healthy => AppColors.positive,
      BudgetLimitStatus.approaching => AppColors.warning,
      BudgetLimitStatus.reached => AppColors.warning,
      BudgetLimitStatus.exceeded => AppColors.danger,
    };
  }

  String? _statusLabel(AppLocalizations l10n) {
    if (!notifications.enabled || !category.notificationsEnabled) {
      return null;
    }
    return switch (category.status) {
      BudgetLimitStatus.unconfigured || BudgetLimitStatus.healthy => null,
      BudgetLimitStatus.approaching =>
        notifications.notifyOnApproach ? l10n.statusApproaching : null,
      BudgetLimitStatus.reached =>
        notifications.notifyOnReach ? l10n.statusReached : null,
      BudgetLimitStatus.exceeded =>
        notifications.notifyOnExceed ? l10n.statusExceeded : null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final l10n = AppLocalizations.of(context);
    final displayName = l10n.localizedCategoryName(
      category.slug,
      category.name,
    );
    final hasLimit = category.budgetLimit > 0;
    final remaining = category.computedRemaining;
    final isExceeded = hasLimit && remaining < 0;
    final progressValue = hasLimit ? category.usageRatio.clamp(0.0, 1.0) : 0.0;
    final statusBadgeLabel = _statusLabel(l10n);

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
                      displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: tokens.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (!compact && category.description.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        category.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: tokens.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                tooltip: l10n.categoryNotifications,
                onPressed: onToggleNotifications,
                icon: Icon(
                  category.notificationsEnabled
                      ? Icons.notifications_active_outlined
                      : Icons.notifications_off_outlined,
                  size: 20,
                  color: category.notificationsEnabled && notifications.enabled
                      ? tokens.accent
                      : tokens.textMuted,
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
              backgroundColor: tokens.surfaceAlt,
              valueColor: AlwaysStoppedAnimation<Color>(_indicatorColor),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  !hasLimit
                      ? '${l10n.totalSpent}: ${CurrencyFormatter.format(category.spentAmount, symbol: currencySymbol)}'
                      : isExceeded
                      ? '${l10n.exceededBy}: ${CurrencyFormatter.format(remaining.abs(), symbol: currencySymbol)}'
                      : '${l10n.remaining}: ${CurrencyFormatter.format(remaining, symbol: currencySymbol)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: !hasLimit
                        ? tokens.textSecondary
                        : isExceeded
                        ? AppColors.danger
                        : AppColors.positive,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  hasLimit
                      ? '${l10n.limitLabel}: ${CurrencyFormatter.format(category.budgetLimit, symbol: currencySymbol)}'
                      : l10n.noLimitSet,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: tokens.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          if (statusBadgeLabel != null || (showPercentages && hasLimit)) ...[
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
                            l10n.alertFromPercent(
                              category.warningThresholdPercent,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: tokens.textMuted,
                                  fontSize: 11,
                                ),
                          ),
                  ),
                ),
                if (showPercentages && hasLimit) ...[
                  const SizedBox(width: 8),
                  Text(
                    l10n.percentUsed(category.computedUsagePercent),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: tokens.textSecondary,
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
