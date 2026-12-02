import 'package:material_ui/material_ui.dart';
import 'package:print_money/shared/themes/app_theme.dart';
import 'package:print_money/shared/widgets/app_card.dart';
import 'package:print_money/shared/widgets/status_badge.dart';

/// Reusable visual card prepared for progressive financial statistics modules.
class StatsPlaceholderCard extends StatelessWidget {
  const StatsPlaceholderCard({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.description,
    this.badgeLabel,
    this.preview,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String description;
  final String? badgeLabel;
  final Widget? preview;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: tokens.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (badgeLabel != null)
                StatusBadge(
                  label: badgeLabel!,
                  foregroundColor: AppColors.info,
                  backgroundColor: tokens.infoSurface,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: tokens.textSecondary,
            ),
          ),
          if (preview != null) ...[
            const SizedBox(height: 16),
            preview!,
          ],
        ],
      ),
    );
  }
}
