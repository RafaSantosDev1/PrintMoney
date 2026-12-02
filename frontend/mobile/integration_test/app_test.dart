import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:print_money/core/config/app_config.dart';
import 'package:print_money/core/storage/local_preferences_storage.dart';
import 'package:print_money/features/budget/controllers/budget_controller.dart';
import 'package:print_money/features/profile/controllers/profile_controller.dart';
import 'package:print_money/features/statistics/controllers/statistics_controller.dart';
import 'package:print_money/main.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('App navigates across Perfil, Orçamento, and Estatísticas', (
    WidgetTester tester,
  ) async {
    final budgetController = BudgetController();
    final profileController = ProfileController(
      localStorage: MemoryPreferencesStorage(),
    );
    final statisticsController = StatisticsController();
    addTearDown(() {
      budgetController.dispose();
      profileController.dispose();
      statisticsController.dispose();
    });

    await tester.pumpWidget(
      PrintMoneyApp(
        config: AppConfig(
          apiBaseUrl: 'http://localhost:3000/api',
          environment: 'development',
        ),
        budgetController: budgetController,
        profileController: profileController,
        statisticsController: statisticsController,
        autoLoadFromBackend: false,
      ),
    );
    await tester.pumpAndSettle();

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
