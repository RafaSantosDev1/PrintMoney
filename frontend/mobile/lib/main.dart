import 'package:material_ui/material_ui.dart';
import 'package:print_money/core/config/app_config.dart';
import 'package:print_money/core/network/api_client.dart';
import 'package:print_money/data/repositories/health_repository.dart';
import 'package:print_money/data/services/health_api_service.dart';
import 'package:print_money/features/home/controllers/home_controller.dart';
import 'package:print_money/features/home/screens/home_screen.dart';
import 'package:print_money/shared/themes/app_theme.dart';

void main() {
  final config = AppConfig.fromEnvironment();
  runApp(PrintMoneyApp(config: config));
}

class PrintMoneyApp extends StatefulWidget {
  const PrintMoneyApp({
    super.key,
    this.config,
    this.healthRepository,
  });

  final AppConfig? config;
  final HealthRepository? healthRepository;

  @override
  State<PrintMoneyApp> createState() => _PrintMoneyAppState();
}

class _PrintMoneyAppState extends State<PrintMoneyApp> {
  late final AppConfig _config;
  ApiClient? _ownedApiClient;
  late final HomeController _homeController;

  @override
  void initState() {
    super.initState();
    _config = widget.config ?? AppConfig.fromEnvironment();

    final HealthRepository repository;
    if (widget.healthRepository != null) {
      repository = widget.healthRepository!;
    } else {
      final apiClient = ApiClient(config: _config);
      _ownedApiClient = apiClient;
      repository = RemoteHealthRepository(HealthApiService(apiClient));
    }

    _homeController = HomeController(healthRepository: repository);
  }

  @override
  void dispose() {
    _homeController.dispose();
    _ownedApiClient?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PrintMoney',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: HomeScreen(
        title: 'PrintMoney',
        apiBaseUrl: _config.apiBaseUrl,
        controller: _homeController,
      ),
    );
  }
}
