import 'package:material_ui/material_ui.dart';
import 'package:print_money/shared/themes/app_theme.dart';

/// Clean rounded card adapting cleanly to both light and dark themes.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
    this.borderColor,
    this.backgroundColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? borderColor;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final radius = BorderRadius.circular(18);

    return Container(
      decoration: BoxDecoration(
        color: backgroundColor ?? tokens.surface,
        borderRadius: radius,
        border: Border.all(color: borderColor ?? tokens.border),
        boxShadow: tokens.isDark
            ? const []
            : const [
                BoxShadow(
                  color: Color(0x0A142B4A),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
