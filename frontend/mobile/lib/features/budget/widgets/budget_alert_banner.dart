import 'package:material_ui/material_ui.dart';
import 'package:print_money/core/l10n/app_localizations.dart';
import 'package:print_money/data/models/budget_category.dart';
import 'package:print_money/shared/themes/app_theme.dart';
import 'package:print_money/shared/widgets/app_card.dart';

/// Informative banners for categories approaching, reaching, or exceeding limits.
class BudgetAlertBanner extends StatelessWidget {
  const BudgetAlertBanner({
    super.key,
    required this.exceededCategories,
    required this.reachedCategories,
    required this.approachingCategories,
  });

  final List<BudgetCategory> exceededCategories;
  final List<BudgetCategory> reachedCategories;
  final List<BudgetCategory> approachingCategories;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    String joinNames(List<BudgetCategory> items) {
      return items
          .map((c) => l10n.localizedCategoryName(c.slug, c.name))
          .join(', ');
    }

    final alerts = <Widget>[
      if (exceededCategories.isNotEmpty)
        _AlertItem(
          icon: Icons.error_outline,
          color: AppColors.danger,
          title: l10n.alertExceededTitle,
          message: joinNames(exceededCategories),
        ),
      if (reachedCategories.isNotEmpty)
        _AlertItem(
          icon: Icons.warning_amber_rounded,
          color: AppColors.warning,
          title: l10n.alertReachedTitle,
          message: joinNames(reachedCategories),
        ),
      if (approachingCategories.isNotEmpty)
        _AlertItem(
          icon: Icons.notifications_active_outlined,
          color: AppColors.warning,
          title: l10n.alertApproachingTitle,
          message: joinNames(approachingCategories),
        ),
    ];

    if (alerts.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        for (var i = 0; i < alerts.length; i++) ...[
          alerts[i],
          if (i < alerts.length - 1) const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _AlertItem extends StatelessWidget {
  const _AlertItem({
    required this.icon,
    required this.color,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      backgroundColor: color.withValues(alpha: tokens.isDark ? 0.16 : 0.10),
      borderColor: color.withValues(alpha: 0.35),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: tokens.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: tokens.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
