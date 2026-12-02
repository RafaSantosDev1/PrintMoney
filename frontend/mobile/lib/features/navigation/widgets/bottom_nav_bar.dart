import 'package:material_ui/material_ui.dart';
import 'package:print_money/features/navigation/controllers/navigation_controller.dart';
import 'package:print_money/shared/themes/app_theme.dart';

/// Material Design 3 Bottom Navigation Bar styled with a subtle top divider.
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

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(
          top: BorderSide(color: AppColors.border),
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
              label: section.label,
            ),
        ],
      ),
    );
  }
}
