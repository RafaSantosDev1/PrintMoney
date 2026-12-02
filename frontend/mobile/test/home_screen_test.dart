import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:print_money/data/models/health_status.dart';
import 'package:print_money/data/repositories/health_repository.dart';
import 'package:print_money/features/home/controllers/home_controller.dart';
import 'package:print_money/features/home/screens/home_screen.dart';

class _FakeHealthRepository implements HealthRepository {
  @override
  Future<HealthStatus> checkBackendHealth() async {
    return HealthStatus(
      status: 'ok',
      service: 'print-money-api',
      environment: 'test',
      databaseStatus: 'up',
      timestamp: DateTime.utc(2026, 12, 2),
    );
  }
}

void main() {
  testWidgets('HomeScreen counter increments and checks API health', (
    WidgetTester tester,
  ) async {
    final controller = HomeController(
      healthRepository: _FakeHealthRepository(),
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: HomeScreen(
          title: 'PrintMoney',
          apiBaseUrl: 'http://localhost:3000/api/v1',
          controller: controller,
        ),
      ),
    );

    expect(find.text('0'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    expect(find.text('1'), findsOneWidget);

    await tester.tap(find.text('Check API connection'));
    await tester.pumpAndSettle();
    expect(find.text('Status: OK (test)'), findsOneWidget);
  });
}
