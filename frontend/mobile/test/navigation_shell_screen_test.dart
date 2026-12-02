import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:print_money/core/config/app_config.dart';
import 'package:print_money/core/storage/local_preferences_storage.dart';
import 'package:print_money/features/budget/controllers/budget_controller.dart';
import 'package:print_money/features/navigation/controllers/navigation_controller.dart';
import 'package:print_money/features/profile/controllers/profile_controller.dart';
import 'package:print_money/features/statistics/controllers/statistics_controller.dart';
import 'package:print_money/main.dart';

void main() {
  testWidgets(
    'Navigates across tabs, switches language/theme, and opens Privacy & FAQ',
    (WidgetTester tester) async {
      final navController = NavigationController();
      final budgetController = BudgetController();
      final profileController = ProfileController(
        localStorage: MemoryPreferencesStorage(),
      );
      final statsController = StatisticsController();
      addTearDown(() {
        navController.dispose();
        budgetController.dispose();
        profileController.dispose();
        statsController.dispose();
      });

      await tester.pumpWidget(
        PrintMoneyApp(
          config: AppConfig(
            apiBaseUrl: 'http://localhost:3000/api',
            environment: 'development',
          ),
          navigationController: navController,
          budgetController: budgetController,
          profileController: profileController,
          statisticsController: statsController,
          autoLoadFromBackend: false,
        ),
      );
      await tester.pumpAndSettle();

      // Starts on Orçamento
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byKey(const ValueKey<String>('tab_budget')), findsOneWidget);
      expect(find.text('Alimentação'), findsOneWidget);

      // Navigate to Estatísticas
      await tester.tap(find.text('Estatísticas'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('tab_statistics')),
        findsOneWidget,
      );
      expect(find.text('Resumo financeiro'), findsOneWidget);

      // Navigate to Perfil
      await tester.tap(find.text('Perfil'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey<String>('tab_profile')), findsOneWidget);
      expect(find.text('Pessoas na gestão'), findsOneWidget);

      // Scroll Profile list so menu cards are well above the bottom bar
      await tester.drag(find.byType(ListView), const Offset(0, -450));
      await tester.pumpAndSettle();

      // Open Questões Frequentes and expand a question
      await tester.tap(find.text('Questões Frequentes'));
      await tester.pumpAndSettle();
      expect(find.text('Qual é o objetivo desta aplicação?'), findsOneWidget);
      await tester.tap(find.text('Qual é o objetivo desta aplicação?'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('compreender como os gastos estão distribuídos'),
        findsOneWidget,
      );
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      // Open Privacidade e Dados
      await tester.tap(find.text('Privacidade e Dados'));
      await tester.pumpAndSettle();
      expect(find.text('Transparência e controlo total'), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, -450));
      await tester.pumpAndSettle();
      expect(find.text('Eliminar todos os meus dados'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      // Open Opções, switch theme to Dark and language to English
      await tester.tap(find.text('Opções'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Escuro'));
      await tester.pumpAndSettle();
      expect(profileController.preferences.themeMode, ThemeMode.dark);

      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      expect(profileController.preferences.languageCode, 'en');
      expect(find.text('Options'), findsOneWidget);
      expect(find.text('Appearance'), findsOneWidget);
    },
  );
}
