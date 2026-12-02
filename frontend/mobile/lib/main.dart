import 'package:material_ui/material_ui.dart';
import 'package:print_money/core/config/app_config.dart';
import 'package:print_money/features/navigation/controllers/navigation_controller.dart';
import 'package:print_money/features/navigation/screens/navigation_shell_screen.dart';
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
  });

  final AppConfig? config;
  final NavigationController? navigationController;

  @override
  State<PrintMoneyApp> createState() => _PrintMoneyAppState();
}

class _PrintMoneyAppState extends State<PrintMoneyApp> {
  late final AppConfig _config;
  late final NavigationController _navigationController;
  late final bool _ownsNavigationController;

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
  }

  @override
  void dispose() {
    if (_ownsNavigationController) {
      _navigationController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    assert(_config.apiBaseUrl.isNotEmpty);

    return MaterialApp(
      title: 'PrintMoney',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: NavigationShellScreen(controller: _navigationController),
    );
  }
}
