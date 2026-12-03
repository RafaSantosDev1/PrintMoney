import 'package:material_ui/material_ui.dart';
import 'package:print_money/core/config/app_config.dart';
import 'package:print_money/core/l10n/app_localizations.dart';
import 'package:print_money/core/network/api_client.dart';
import 'package:print_money/data/repositories/finance_repository.dart';
import 'package:print_money/data/repositories/local_finance_repository.dart';
import 'package:print_money/data/services/finance_api_service.dart';
import 'package:print_money/features/budget/controllers/budget_controller.dart';
import 'package:print_money/features/navigation/controllers/navigation_controller.dart';
import 'package:print_money/features/navigation/screens/navigation_shell_screen.dart';
import 'package:print_money/features/profile/controllers/profile_controller.dart';
import 'package:print_money/features/statistics/controllers/statistics_controller.dart';
import 'package:print_money/features/tutorial/controllers/tutorial_controller.dart';
import 'package:print_money/shared/themes/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final config = AppConfig.fromEnvironment();
  runApp(PrintMoneyApp(config: config));
}

class PrintMoneyApp extends StatefulWidget {
  const PrintMoneyApp({
    super.key,
    this.config,
    this.financeRepository,
    this.navigationController,
    this.budgetController,
    this.profileController,
    this.statisticsController,
    this.tutorialController,
    this.autoLoadFromBackend = true,
    this.showTutorialOnFirstLaunch,
  });

  final AppConfig? config;
  final FinanceRepository? financeRepository;
  final NavigationController? navigationController;
  final BudgetController? budgetController;
  final ProfileController? profileController;
  final StatisticsController? statisticsController;
  final TutorialController? tutorialController;
  final bool autoLoadFromBackend;
  final bool? showTutorialOnFirstLaunch;

  @override
  State<PrintMoneyApp> createState() => _PrintMoneyAppState();
}

class _PrintMoneyAppState extends State<PrintMoneyApp> {
  late final AppConfig _config;
  ApiClient? _ownedApiClient;
  late final FinanceRepository? _financeRepository;

  late final NavigationController _navigationController;
  late final BudgetController _budgetController;
  late final ProfileController _profileController;
  late final StatisticsController _statisticsController;
  late final TutorialController _tutorialController;

  late final bool _ownsNavigationController;
  late final bool _ownsBudgetController;
  late final bool _ownsProfileController;
  late final bool _ownsStatisticsController;
  late final bool _ownsTutorialController;

  @override
  void initState() {
    super.initState();
    _config = widget.config ?? AppConfig.fromEnvironment();

    if (widget.financeRepository != null) {
      _financeRepository = widget.financeRepository;
    } else if (_config.offlineMode) {
      _financeRepository = LocalFinanceRepository();
    } else if (widget.autoLoadFromBackend) {
      _ownedApiClient = ApiClient(config: _config);
      _financeRepository = RemoteFinanceRepository(
        FinanceApiService(_ownedApiClient!),
      );
    } else {
      _financeRepository = null;
    }

    if (widget.navigationController != null) {
      _navigationController = widget.navigationController!;
      _ownsNavigationController = false;
    } else {
      _navigationController = NavigationController();
      _ownsNavigationController = true;
    }

    if (widget.budgetController != null) {
      _budgetController = widget.budgetController!;
      _ownsBudgetController = false;
    } else {
      _budgetController = BudgetController(repository: _financeRepository);
      _ownsBudgetController = true;
    }

    if (widget.profileController != null) {
      _profileController = widget.profileController!;
      _ownsProfileController = false;
    } else {
      _profileController = ProfileController(repository: _financeRepository);
      _ownsProfileController = true;
    }

    if (widget.statisticsController != null) {
      _statisticsController = widget.statisticsController!;
      _ownsStatisticsController = false;
    } else {
      _statisticsController = StatisticsController(
        repository: _financeRepository,
      );
      _ownsStatisticsController = true;
    }

    if (widget.tutorialController != null) {
      _tutorialController = widget.tutorialController!;
      _ownsTutorialController = false;
    } else {
      _tutorialController = TutorialController();
      _ownsTutorialController = true;
    }

    if (widget.autoLoadFromBackend) {
      _bootstrapData();
    }

    final shouldAutoTutorial =
        widget.showTutorialOnFirstLaunch ?? widget.autoLoadFromBackend;
    if (shouldAutoTutorial) {
      _tutorialController.initializeAndShowIfFirstLaunch();
    }
  }

  Future<void> _bootstrapData() async {
    await Future.wait([
      _profileController.initialize(),
      _budgetController.refreshAll(),
      _statisticsController.refresh(),
    ]);
  }

  @override
  void dispose() {
    if (_ownsNavigationController) {
      _navigationController.dispose();
    }
    if (_ownsBudgetController) {
      _budgetController.dispose();
    }
    if (_ownsProfileController) {
      _profileController.dispose();
    }
    if (_ownsStatisticsController) {
      _statisticsController.dispose();
    }
    if (_ownsTutorialController) {
      _tutorialController.dispose();
    }
    _ownedApiClient?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    assert(_config.apiBaseUrl.isNotEmpty);

    return ListenableBuilder(
      listenable: _profileController,
      builder: (context, _) {
        final prefs = _profileController.preferences;

        return MaterialApp(
          title: 'PrintMoney',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: prefs.themeMode,
          locale: prefs.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: NavigationShellScreen(
            navigationController: _navigationController,
            budgetController: _budgetController,
            profileController: _profileController,
            statisticsController: _statisticsController,
            tutorialController: _tutorialController,
          ),
        );
      },
    );
  }
}
