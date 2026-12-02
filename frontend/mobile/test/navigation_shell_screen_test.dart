import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:print_money/features/budget/controllers/budget_controller.dart';
import 'package:print_money/features/navigation/controllers/navigation_controller.dart';
import 'package:print_money/features/navigation/screens/navigation_shell_screen.dart';
import 'package:print_money/features/profile/controllers/profile_controller.dart';
import 'package:print_money/shared/themes/app_theme.dart';

void main() {
  testWidgets('Bottom Navigation Bar navigates across Perfil, Orçamento, and Estatísticas', (
    WidgetTester tester,
  ) async {
    final navController = NavigationController();
    final budgetController = BudgetController();
    final profileController = ProfileController();
    addTearDown(() {
      navController.dispose();
      budgetController.dispose();
      profileController.dispose();
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: NavigationShellScreen(
          navigationController: navController,
          budgetController: budgetController,
          profileController: profileController,
        ),
      ),
    );

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('tab_budget')), findsOneWidget);
    expect(find.text('Alimentação'), findsOneWidget);

    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('tab_profile')), findsOneWidget);
    expect(find.text('Pessoas na gestão'), findsOneWidget);

    await tester.tap(find.text('Estatísticas'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('tab_statistics')),
      findsOneWidget,
    );
    expect(find.text('Em desenvolvimento'), findsOneWidget);
  });
}
