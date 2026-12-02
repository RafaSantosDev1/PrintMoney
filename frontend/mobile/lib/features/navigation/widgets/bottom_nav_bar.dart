import 'package:material_ui/material_ui.dart';
import 'package:print_money/core/l10n/app_localizations.dart';
import 'package:print_money/features/navigation/controllers/navigation_controller.dart';
import 'package:print_money/shared/themes/app_theme.dart';

/// Material Design 3 Bottom Navigation Bar adapting cleanly to light/dark themes
/// and Portuguese/English localization.
class BottomNavBar extends StatelessWidget {
  const BottomNavBar({
    super.key,
    required this.sections,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final List<NavSection> sections;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  String _localizedLabel(AppLocalizations l10n, NavSection section) {
    return switch (section.id) {
      'profile' => l10n.navProfile,
      'budget' => l10n.navBudget,
      'statistics' => l10n.navStatistics,
      _ => section.label,
    };
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final l10n = AppLocalizations.of(context);

    return Container(
      decoration: BoxDecoration(
        color: tokens.isDark ? tokens.surface : tokens.background,
        border: Border(
          top: BorderSide(color: tokens.border),
        ),
      ),
      child: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: onDestinationSelected,
        destinations: [
          for (final section in sections)
            NavigationDestination(
              icon: Icon(section.icon),
              selectedIcon: Icon(section.selectedIcon),
              label: _localizedLabel(l10n, section),
            ),
        ],
      ),
    );
  }
}
