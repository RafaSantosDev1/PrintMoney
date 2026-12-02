import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:print_money/core/config/app_config.dart';
import 'package:print_money/core/storage/local_preferences_storage.dart';
import 'package:print_money/features/budget/controllers/budget_controller.dart';
import 'package:print_money/features/profile/controllers/profile_controller.dart';
import 'package:print_money/main.dart';

void main() {
  testWidgets('PrintMoneyApp boots on Budget and supports manual expense entry', (
    WidgetTester tester,
  ) async {
    final budgetController = BudgetController();
    final profileController = ProfileController(
      localStorage: MemoryPreferencesStorage(),
    );
    addTearDown(() {
      budgetController.dispose();
      profileController.dispose();
    });

    await tester.pumpWidget(
      PrintMoneyApp(
        config: AppConfig(
          apiBaseUrl: 'http://localhost:3000/api',
          environment: 'development',
        ),
        budgetController: budgetController,
        profileController: profileController,
        autoLoadFromBackend: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Gestão financeira'), findsOneWidget);
    expect(find.text('Categorias (10)'), findsOneWidget);

    // Open Add Expense sheet and record a real expense
    await tester.tap(find.text('Registar despesa'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'Café e pão');
    await tester.enterText(find.byType(TextFormField).at(1), '12.50');
    await tester.tap(find.text('Adicionar'));
    await tester.pumpAndSettle();

    expect(budgetController.expenses.length, 1);
    expect(budgetController.totalSpent, 12.5);

    // Navigate to Statistics and confirm real recorded expense appears
    await tester.tap(find.text('Estatísticas'));
    await tester.pumpAndSettle();
    expect(find.text('Resumo financeiro'), findsOneWidget);
    expect(find.text('1 Registos'), findsOneWidget);
  });
}
