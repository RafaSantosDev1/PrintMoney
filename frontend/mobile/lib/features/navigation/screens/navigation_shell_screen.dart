import 'package:material_ui/material_ui.dart';
import 'package:print_money/features/budget/controllers/budget_controller.dart';
import 'package:print_money/features/budget/screens/budget_screen.dart';
import 'package:print_money/features/navigation/controllers/navigation_controller.dart';
import 'package:print_money/features/navigation/widgets/bottom_nav_bar.dart';
import 'package:print_money/features/profile/controllers/profile_controller.dart';
import 'package:print_money/features/profile/screens/profile_screen.dart';
import 'package:print_money/features/statistics/controllers/statistics_controller.dart';
import 'package:print_money/features/statistics/screens/statistics_screen.dart';
import 'package:print_money/shared/themes/app_theme.dart';

/// Root navigation shell switching between Profile, Budget, and Statistics
/// with subtle Material Design 3 transitions and synchronized controllers.
class NavigationShellScreen extends StatefulWidget {
  const NavigationShellScreen({
    super.key,
    required this.navigationController,
    required this.budgetController,
    required this.profileController,
    this.statisticsController,
  });

  final NavigationController navigationController;
  final BudgetController budgetController;
  final ProfileController profileController;
  final StatisticsController? statisticsController;

  @override
  State<NavigationShellScreen> createState() => _NavigationShellScreenState();
}

class _NavigationShellScreenState extends State<NavigationShellScreen> {
  late final StatisticsController _statisticsController;
  late final bool _ownsStatisticsController;

  @override
  void initState() {
    super.initState();
    if (widget.statisticsController != null) {
      _statisticsController = widget.statisticsController!;
      _ownsStatisticsController = false;
    } else {
      _statisticsController = StatisticsController();
      _ownsStatisticsController = true;
    }
  }

  @override
  void dispose() {
    if (_ownsStatisticsController) {
      _statisticsController.dispose();
    }
    super.dispose();
  }

  void _handleDestinationSelected(int index) {
    widget.navigationController.selectIndex(index);
    if (index == 2 &&
        _statisticsController.hasBackend &&
        !_statisticsController.isLoading) {
      _statisticsController.refresh();
    }
  }

  Widget _buildActiveScreen(int index) {
    return switch (index) {
      0 => KeyedSubtree(
        key: const ValueKey<String>('tab_profile'),
        child: ProfileScreen(
          controller: widget.profileController,
          onDataDeleted: () async {
            await widget.budgetController.refreshAll();
            await _statisticsController.refresh();
          },
        ),
      ),
      1 => KeyedSubtree(
        key: const ValueKey<String>('tab_budget'),
        child: BudgetScreen(
          budgetController: widget.budgetController,
          profileController: widget.profileController,
          onBudgetChanged: () {
            if (_statisticsController.hasBackend) {
              _statisticsController.refresh();
            }
          },
        ),
      ),
      _ => KeyedSubtree(
        key: const ValueKey<String>('tab_statistics'),
        child: StatisticsScreen(
          statisticsController: _statisticsController,
          budgetController: widget.budgetController,
          profileController: widget.profileController,
        ),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);

    return ListenableBuilder(
      listenable: widget.navigationController,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: tokens.background,
          body: SafeArea(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              switchInCurve: Curves.easeOut,
              switchOutCurve: Curves.easeIn,
              child: _buildActiveScreen(
                widget.navigationController.currentIndex,
              ),
            ),
          ),
          bottomNavigationBar: BottomNavBar(
            sections: widget.navigationController.sections,
            selectedIndex: widget.navigationController.currentIndex,
            onDestinationSelected: _handleDestinationSelected,
          ),
        );
      },
    );
  }
}
