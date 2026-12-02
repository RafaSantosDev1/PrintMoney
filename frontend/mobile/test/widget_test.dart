import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:print_money/core/config/app_config.dart';
import 'package:print_money/main.dart';

void main() {
  testWidgets('PrintMoneyApp boots with Bottom Navigation Bar', (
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

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('section_home')), findsOneWidget);

    await tester.tap(find.text('Portfolio'));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey<String>('section_portfolio')),
      findsOneWidget,
    );
  });
}
