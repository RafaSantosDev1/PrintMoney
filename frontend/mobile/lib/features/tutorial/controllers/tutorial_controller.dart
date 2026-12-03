import 'package:material_ui/material_ui.dart';
import 'package:print_money/core/l10n/app_localizations.dart';
import 'package:print_money/core/storage/local_preferences_storage.dart';

/// Identifies the visual target highlighted by each step of the first-launch
/// cloud tutorial.
enum TutorialTargetId {
  welcome,
  budgetSummary,
  budgetActions,
  budgetCategories,
  statisticsOverview,
  profileOverview,
  bottomNavigation,
}

/// Immutable descriptor for a single step in the cloud tutorial.
class TutorialStepConfig {
  const TutorialStepConfig({
    required this.targetId,
    required this.tabIndex,
    required this.icon,
    required this.titleBuilder,
    required this.bodyBuilder,
    this.highlightTarget = true,
  });

  final TutorialTargetId targetId;
  final int tabIndex;
  final IconData icon;
  final String Function(AppLocalizations l10n) titleBuilder;
  final String Function(AppLocalizations l10n) bodyBuilder;
  final bool highlightTarget;
}

/// Manages visibility, active step progression, and first-launch persistence
/// for the multi-language PrintMoney cloud tutorial.
class TutorialController extends ChangeNotifier {
  TutorialController({
    LocalPreferencesStorage? localStorage,
    List<TutorialStepConfig>? steps,
  }) : _localStorage = localStorage ?? const SharedPreferencesStorage(),
       steps = List.unmodifiable(steps ?? defaultSteps) {
    if (this.steps.isEmpty) {
      throw ArgumentError('TutorialController requires at least one step.');
    }
  }

  static const String completionStorageKey = 'print_money_tutorial_completed_v1';

  static final List<TutorialStepConfig> defaultSteps = [
    TutorialStepConfig(
      targetId: TutorialTargetId.welcome,
      tabIndex: 1,
      icon: Icons.cloud_outlined,
      titleBuilder: (l10n) => l10n.tutorialWelcomeTitle,
      bodyBuilder: (l10n) => l10n.tutorialWelcomeBody,
      highlightTarget: false,
    ),
    TutorialStepConfig(
      targetId: TutorialTargetId.budgetSummary,
      tabIndex: 1,
      icon: Icons.account_balance_wallet_outlined,
      titleBuilder: (l10n) => l10n.tutorialBudgetSummaryTitle,
      bodyBuilder: (l10n) => l10n.tutorialBudgetSummaryBody,
    ),
    TutorialStepConfig(
      targetId: TutorialTargetId.budgetActions,
      tabIndex: 1,
      icon: Icons.add_circle_outline,
      titleBuilder: (l10n) => l10n.tutorialBudgetActionsTitle,
      bodyBuilder: (l10n) => l10n.tutorialBudgetActionsBody,
    ),
    TutorialStepConfig(
      targetId: TutorialTargetId.budgetCategories,
      tabIndex: 1,
      icon: Icons.category_outlined,
      titleBuilder: (l10n) => l10n.tutorialCategoriesTitle,
      bodyBuilder: (l10n) => l10n.tutorialCategoriesBody,
    ),
    TutorialStepConfig(
      targetId: TutorialTargetId.statisticsOverview,
      tabIndex: 2,
      icon: Icons.pie_chart_outline,
      titleBuilder: (l10n) => l10n.tutorialStatisticsTitle,
      bodyBuilder: (l10n) => l10n.tutorialStatisticsBody,
    ),
    TutorialStepConfig(
      targetId: TutorialTargetId.profileOverview,
      tabIndex: 0,
      icon: Icons.person_outline,
      titleBuilder: (l10n) => l10n.tutorialProfileTitle,
      bodyBuilder: (l10n) => l10n.tutorialProfileBody,
    ),
    TutorialStepConfig(
      targetId: TutorialTargetId.bottomNavigation,
      tabIndex: 1,
      icon: Icons.explore_outlined,
      titleBuilder: (l10n) => l10n.tutorialNavigationTitle,
      bodyBuilder: (l10n) => l10n.tutorialNavigationBody,
    ),
  ];

  final LocalPreferencesStorage _localStorage;
  final List<TutorialStepConfig> steps;

  bool _isVisible = false;
  bool _hasCompleted = false;
  bool _hasInitialized = false;
  int _currentStepIndex = 0;

  bool get isVisible => _isVisible;
  bool get hasCompleted => _hasCompleted;
  bool get hasInitialized => _hasInitialized;
  int get currentStepIndex => _currentStepIndex;
  int get totalSteps => steps.length;
  TutorialStepConfig get currentStep => steps[_currentStepIndex];
  bool get isFirstStep => _currentStepIndex == 0;
  bool get isLastStep => _currentStepIndex >= steps.length - 1;

  /// Loads completion status from local storage and opens the tutorial
  /// automatically if this is the user's first launch.
  Future<void> initializeAndShowIfFirstLaunch() async {
    if (_hasInitialized) {
      return;
    }

    var completed = false;
    try {
      final saved = await _localStorage.readString(completionStorageKey);
      completed = saved == 'true';
    } catch (_) {
      // Fall back safely if storage is unavailable in restricted environments.
    }

    _hasInitialized = true;
    _hasCompleted = completed;
    if (!completed) {
      _currentStepIndex = 0;
      _isVisible = true;
    }
    notifyListeners();
  }

  /// Opens the tutorial from the first step (used for manual replay).
  void startTutorial() {
    _currentStepIndex = 0;
    _isVisible = true;
    notifyListeners();
  }

  /// Jumps directly to a specific step index when the tutorial is open.
  void goToStep(int index) {
    if (index < 0 || index >= steps.length || index == _currentStepIndex) {
      return;
    }
    _currentStepIndex = index;
    notifyListeners();
  }

  /// Advances to the next step or completes the tutorial on the final step.
  Future<void> nextStep() async {
    if (isLastStep) {
      await completeTutorial();
      return;
    }
    _currentStepIndex++;
    notifyListeners();
  }

  /// Returns to the previous step when possible.
  void previousStep() {
    if (_currentStepIndex <= 0) {
      return;
    }
    _currentStepIndex--;
    notifyListeners();
  }

  /// Dismisses the tutorial early and marks it as completed so it does not
  /// reappear on future launches.
  Future<void> skipTutorial() => completeTutorial();

  /// Finishes the tutorial and persists completion in local storage.
  Future<void> completeTutorial() async {
    _isVisible = false;
    _hasCompleted = true;
    _currentStepIndex = 0;
    notifyListeners();

    try {
      await _localStorage.writeString(completionStorageKey, 'true');
    } catch (_) {
      // Ignore storage errors in restricted test environments.
    }
  }
}
