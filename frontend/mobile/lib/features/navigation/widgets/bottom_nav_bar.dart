import 'package:material_ui/material_ui.dart';
import 'package:print_money/features/navigation/controllers/navigation_controller.dart';

/// Material Design 3 Bottom Navigation Bar (`NavigationBar`).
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
    return NavigationBar(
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
    );
  }
}
