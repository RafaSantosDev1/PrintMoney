import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:print_money/core/config/app_config.dart';
import 'package:print_money/data/models/health_status.dart';
import 'package:print_money/data/repositories/health_repository.dart';
import 'package:print_money/main.dart';

class _IntegrationFakeHealthRepository implements HealthRepository {
  @override
  Future<HealthStatus> checkBackendHealth() async {
    return HealthStatus(
      status: 'ok',
      service: 'print-money-api',
      environment: 'integration',
      databaseStatus: 'up',
      timestamp: DateTime.utc(2026, 12, 2),
    );
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('App boots cleanly and handles starter interactions', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      PrintMoneyApp(
        config: AppConfig(
          apiBaseUrl: 'http://localhost:3000/api/v1',
          environment: 'development',
        ),
        healthRepository: _IntegrationFakeHealthRepository(),
      ),
    );

    expect(find.text('PrintMoney'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);

    await tester.tap(find.text('Check API connection'));
    await tester.pumpAndSettle();
    expect(find.text('Status: OK (integration)'), findsOneWidget);
  });
}
