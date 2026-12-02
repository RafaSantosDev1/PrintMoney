import 'package:material_ui/material_ui.dart';
import 'package:print_money/core/config/app_config.dart';
import 'package:print_money/features/budget/controllers/budget_controller.dart';
import 'package:print_money/features/navigation/controllers/navigation_controller.dart';
import 'package:print_money/features/navigation/screens/navigation_shell_screen.dart';
import 'package:print_money/features/profile/controllers/profile_controller.dart';
import 'package:print_money/shared/themes/app_theme.dart';

void main() {
  final config = AppConfig.fromEnvironment();
  runApp(PrintMoneyApp(config: config));
}

class PrintMoneyApp extends StatefulWidget {
  const PrintMoneyApp({
    super.key,
    this.config,
    this.navigationController,
    this.budgetController,
    this.profileController,
  });

  final AppConfig? config;
  final NavigationController? navigationController;
  final BudgetController? budgetController;
  final ProfileController? profileController;

  @override
  State<PrintMoneyApp> createState() => _PrintMoneyAppState();
}

class _PrintMoneyAppState extends State<PrintMoneyApp> {
  late final AppConfig _config;
  late final NavigationController _navigationController;
  late final BudgetController _budgetController;
  late final ProfileController _profileController;

  late final bool _ownsNavigationController;
  late final bool _ownsBudgetController;
  late final bool _ownsProfileController;

  @override
  void initState() {
    super.initState();
    _config = widget.config ?? AppConfig.fromEnvironment();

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
      _budgetController = BudgetController();
      _ownsBudgetController = true;
    }

    if (widget.profileController != null) {
      _profileController = widget.profileController!;
      _ownsProfileController = false;
    } else {
      _profileController = ProfileController();
      _ownsProfileController = true;
    }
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    assert(_config.apiBaseUrl.isNotEmpty);

    return MaterialApp(
      title: 'PrintMoney',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.light,
      home: NavigationShellScreen(
        navigationController: _navigationController,
        budgetController: _budgetController,
        profileController: _profileController,
      ),
    );
  }
}
