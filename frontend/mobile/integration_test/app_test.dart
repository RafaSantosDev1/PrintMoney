import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:print_money/core/config/app_config.dart';
import 'package:print_money/main.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('App navigates across all bottom navigation sections', (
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

    expect(find.byKey(const ValueKey<String>('section_home')), findsOneWidget);

    await tester.tap(find.text('Activity'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('section_activity')),
      findsOneWidget,
    );

    await tester.tap(find.text('Portfolio'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('section_portfolio')),
      findsOneWidget,
    );

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('section_profile')),
      findsOneWidget,
    );
  });
}
