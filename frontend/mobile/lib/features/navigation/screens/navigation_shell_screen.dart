import 'package:material_ui/material_ui.dart';
import 'package:print_money/features/budget/controllers/budget_controller.dart';
import 'package:print_money/features/budget/screens/budget_screen.dart';
import 'package:print_money/features/navigation/controllers/navigation_controller.dart';
import 'package:print_money/features/navigation/widgets/bottom_nav_bar.dart';
import 'package:print_money/features/profile/controllers/profile_controller.dart';
import 'package:print_money/features/profile/screens/profile_screen.dart';
import 'package:print_money/features/statistics/controllers/statistics_controller.dart';
import 'package:print_money/features/statistics/screens/statistics_screen.dart';
import 'package:print_money/features/tutorial/controllers/tutorial_controller.dart';
import 'package:print_money/features/tutorial/widgets/tutorial_cloud_overlay.dart';
import 'package:print_money/shared/themes/app_theme.dart';

/// Root navigation shell switching between Profile, Budget, and Statistics
/// with subtle Material Design 3 transitions, synchronized controllers, and
/// the first-launch interactive cloud tutorial overlay.
class NavigationShellScreen extends StatefulWidget {
  const NavigationShellScreen({
    super.key,
    required this.navigationController,
    required this.budgetController,
    required this.profileController,
    this.statisticsController,
    this.tutorialController,
  });

  final NavigationController navigationController;
  final BudgetController budgetController;
  final ProfileController profileController;
  final StatisticsController? statisticsController;
  final TutorialController? tutorialController;

  @override
  State<NavigationShellScreen> createState() => _NavigationShellScreenState();
}

class _NavigationShellScreenState extends State<NavigationShellScreen> {
  late final StatisticsController _statisticsController;
  late final bool _ownsStatisticsController;
  late final TutorialController _tutorialController;
  late final bool _ownsTutorialController;

  final Map<TutorialTargetId, GlobalKey> _tutorialTargetKeys = {
    TutorialTargetId.budgetSummary: GlobalKey(debugLabel: 'tut_budget_summary'),
    TutorialTargetId.budgetActions: GlobalKey(debugLabel: 'tut_budget_actions'),
    TutorialTargetId.budgetCategories: GlobalKey(
      debugLabel: 'tut_budget_categories',
    ),
    TutorialTargetId.statisticsOverview: GlobalKey(
      debugLabel: 'tut_stats_summary',
    ),
    TutorialTargetId.profileOverview: GlobalKey(
      debugLabel: 'tut_profile_overview',
    ),
    TutorialTargetId.bottomNavigation: GlobalKey(
      debugLabel: 'tut_bottom_nav',
    ),
  };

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

    if (widget.tutorialController != null) {
      _tutorialController = widget.tutorialController!;
      _ownsTutorialController = false;
    } else {
      _tutorialController = TutorialController();
      _ownsTutorialController = true;
    }
  }

  @override
  void dispose() {
    if (_ownsStatisticsController) {
      _statisticsController.dispose();
    }
    if (_ownsTutorialController) {
      _tutorialController.dispose();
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
          overviewTutorialKey:
              _tutorialTargetKeys[TutorialTargetId.profileOverview],
          onReplayTutorial: _tutorialController.startTutorial,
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
          summaryTutorialKey:
              _tutorialTargetKeys[TutorialTargetId.budgetSummary],
          actionsTutorialKey:
              _tutorialTargetKeys[TutorialTargetId.budgetActions],
          categoriesTutorialKey:
              _tutorialTargetKeys[TutorialTargetId.budgetCategories],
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
          summaryTutorialKey:
              _tutorialTargetKeys[TutorialTargetId.statisticsOverview],
        ),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);

    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.navigationController,
        _tutorialController,
      ]),
      builder: (context, _) {
        return Stack(
          children: [
            Scaffold(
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
                key: _tutorialTargetKeys[TutorialTargetId.bottomNavigation],
                sections: widget.navigationController.sections,
                selectedIndex: widget.navigationController.currentIndex,
                onDestinationSelected: _handleDestinationSelected,
              ),
            ),
            if (_tutorialController.isVisible)
              Positioned.fill(
                child: TutorialCloudOverlay(
                  tutorialController: _tutorialController,
                  profileController: widget.profileController,
                  targetKeys: _tutorialTargetKeys,
                  onEnsureTab: _handleDestinationSelected,
                ),
              ),
          ],
        );
      },
    );
  }
}
