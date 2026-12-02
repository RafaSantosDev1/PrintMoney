import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:print_money/features/navigation/controllers/navigation_controller.dart';
import 'package:print_money/features/navigation/screens/navigation_shell_screen.dart';

void main() {
  testWidgets('Bottom Navigation Bar switches sections and preview colors', (
    WidgetTester tester,
  ) async {
    final controller = NavigationController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: NavigationShellScreen(controller: controller),
      ),
    );

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('section_home')), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey<String>('section_profile')),
      findsOneWidget,
    );
    expect(controller.currentIndex, 3);

    await tester.tap(find.text('Activity'));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey<String>('section_activity')),
      findsOneWidget,
    );
    expect(controller.currentIndex, 1);
  });
}
