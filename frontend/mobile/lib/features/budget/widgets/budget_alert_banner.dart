import 'package:material_ui/material_ui.dart';
import 'package:print_money/data/models/budget_category.dart';
import 'package:print_money/shared/themes/app_theme.dart';
import 'package:print_money/shared/widgets/app_card.dart';

/// Informative banner surfacing categories approaching or exceeding their limits.
class BudgetAlertBanner extends StatelessWidget {
  const BudgetAlertBanner({
    super.key,
    required this.exceededCategories,
    required this.warningCategories,
  });

  final List<BudgetCategory> exceededCategories;
  final List<BudgetCategory> warningCategories;

  @override
  Widget build(BuildContext context) {
    if (exceededCategories.isEmpty && warningCategories.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        if (exceededCategories.isNotEmpty)
          _AlertItem(
            icon: Icons.error_outline,
            color: AppColors.danger,
            title: 'Limite ultrapassado',
            message:
                '${exceededCategories.map((c) => c.name).join(', ')} '
                'ultrapassou o valor definido.',
          ),
        if (exceededCategories.isNotEmpty && warningCategories.isNotEmpty)
          const SizedBox(height: 10),
        if (warningCategories.isNotEmpty)
          _AlertItem(
            icon: Icons.notifications_active_outlined,
            color: AppColors.warning,
            title: 'Aproximação do limite',
            message:
                '${warningCategories.map((c) => c.name).join(', ')} '
                'está perto do limite configurado.',
          ),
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
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      backgroundColor: color.withValues(alpha: 0.08),
      borderColor: color.withValues(alpha: 0.30),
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
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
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
