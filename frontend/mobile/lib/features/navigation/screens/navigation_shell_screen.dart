import 'package:material_ui/material_ui.dart';
import 'package:print_money/features/budget/controllers/budget_controller.dart';
import 'package:print_money/features/budget/screens/budget_screen.dart';
import 'package:print_money/features/navigation/controllers/navigation_controller.dart';
import 'package:print_money/features/navigation/widgets/bottom_nav_bar.dart';
import 'package:print_money/features/profile/controllers/profile_controller.dart';
import 'package:print_money/features/profile/screens/profile_screen.dart';
import 'package:print_money/features/statistics/screens/statistics_screen.dart';
import 'package:print_money/shared/themes/app_theme.dart';

/// Root navigation shell switching between Perfil, Orçamento, and Estatísticas
/// with subtle fade transitions.
class NavigationShellScreen extends StatelessWidget {
  const NavigationShellScreen({
    super.key,
    required this.navigationController,
    required this.budgetController,
    required this.profileController,
  });

  final NavigationController navigationController;
  final BudgetController budgetController;
  final ProfileController profileController;

  Widget _buildActiveScreen(int index) {
    return switch (index) {
      0 => KeyedSubtree(
        key: const ValueKey<String>('tab_profile'),
        child: ProfileScreen(controller: profileController),
      ),
      1 => KeyedSubtree(
        key: const ValueKey<String>('tab_budget'),
        child: BudgetScreen(
          budgetController: budgetController,
          profileController: profileController,
        ),
      ),
      _ => const KeyedSubtree(
        key: ValueKey<String>('tab_statistics'),
        child: StatisticsScreen(),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: navigationController,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              switchInCurve: Curves.easeOut,
              switchOutCurve: Curves.easeIn,
              child: _buildActiveScreen(navigationController.currentIndex),
            ),
          ),
          bottomNavigationBar: BottomNavBar(
            sections: navigationController.sections,
            selectedIndex: navigationController.currentIndex,
            onDestinationSelected: navigationController.selectIndex,
          ),
        );
      },
    );
  }
}
