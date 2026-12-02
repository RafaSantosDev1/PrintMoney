import 'package:material_ui/material_ui.dart';
import 'package:print_money/features/navigation/controllers/navigation_controller.dart';
import 'package:print_money/features/navigation/widgets/bottom_nav_bar.dart';
import 'package:print_money/features/navigation/widgets/section_color_placeholder.dart';
import 'package:print_money/shared/widgets/app_scaffold.dart';

/// Main shell hosting the Bottom Navigation Bar and the active colored section.
class NavigationShellScreen extends StatelessWidget {
  const NavigationShellScreen({
    super.key,
    required this.controller,
  });

  final NavigationController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final activeSection = controller.currentSection;

        return AppScaffold(
          title: activeSection.label,
          body: SectionColorPlaceholder(section: activeSection),
          bottomNavigationBar: BottomNavBar(
            sections: controller.sections,
            selectedIndex: controller.currentIndex,
            onDestinationSelected: controller.selectIndex,
          ),
        );
      },
    );
  }
}
