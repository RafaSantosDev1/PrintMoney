import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:print_money/core/config/app_config.dart';
import 'package:print_money/main.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('App navigates across Perfil, Orçamento, and Estatísticas', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      PrintMoneyApp(
        config: AppConfig(
          apiBaseUrl: 'http://localhost:3000/api/v1',
          environment: 'development',
        ),
      ),
    );

    expect(find.byKey(const ValueKey<String>('tab_budget')), findsOneWidget);

    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('tab_profile')), findsOneWidget);

    await tester.tap(find.text('Estatísticas'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('tab_statistics')),
      findsOneWidget,
    );
  });
}
