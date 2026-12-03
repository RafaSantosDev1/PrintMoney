import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:print_money/core/config/app_config.dart';
import 'package:print_money/core/storage/local_preferences_storage.dart';
import 'package:print_money/features/budget/controllers/budget_controller.dart';
import 'package:print_money/features/navigation/controllers/navigation_controller.dart';
import 'package:print_money/features/profile/controllers/profile_controller.dart';
import 'package:print_money/features/statistics/controllers/statistics_controller.dart';
import 'package:print_money/features/tutorial/controllers/tutorial_controller.dart';
import 'package:print_money/main.dart';

void main() {
  testWidgets(
    'Shows cloud tutorial on first launch, switches language live, walks all tabs, and replays from Profile',
    (WidgetTester tester) async {
      final storage = MemoryPreferencesStorage();
      final navController = NavigationController();
      final budgetController = BudgetController();
      final profileController = ProfileController(localStorage: storage);
      final statsController = StatisticsController();
      final tutorialController = TutorialController(localStorage: storage);

      addTearDown(() {
        navController.dispose();
        budgetController.dispose();
        profileController.dispose();
        statsController.dispose();
        tutorialController.dispose();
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
          tutorialController: tutorialController,
          autoLoadFromBackend: false,
          showTutorialOnFirstLaunch: true,
        ),
      );
      await tester.pumpAndSettle();

      // Step 1: Welcome cloud appears automatically in Portuguese
      expect(
        find.byKey(const ValueKey<String>('tutorial_cloud_overlay')),
        findsOneWidget,
      );
      expect(find.text('Bem-vindo ao PrintMoney!'), findsOneWidget);

      // Switch language directly inside the cloud tutorial to English
      await tester.tap(find.byKey(const ValueKey<String>('tutorial_lang_en')));
      await tester.pumpAndSettle();
      expect(profileController.preferences.languageCode, 'en');
      expect(find.text('Welcome to PrintMoney!'), findsOneWidget);

      // Walk through all remaining steps and confirm tab switches occur
      final nextBtn = find.byKey(const ValueKey<String>('tutorial_next_button'));

      // Step 2: Overall budget summary (tab 1)
      await tester.tap(nextBtn);
      await tester.pumpAndSettle();
      expect(find.text('Overall budget summary'), findsOneWidget);
      expect(navController.currentIndex, 1);

      // Step 3: Record expenses & categories (tab 1)
      await tester.tap(nextBtn);
      await tester.pumpAndSettle();
      expect(find.text('Record expenses & categories'), findsOneWidget);

      // Step 4: Categories & limit alerts (tab 1)
      await tester.tap(nextBtn);
      await tester.pumpAndSettle();
      expect(find.text('Categories & limit alerts'), findsOneWidget);

      // Step 5: Real statistics (auto-switches to tab 2)
      await tester.tap(nextBtn);
      await tester.pumpAndSettle();
      expect(find.text('Real statistics'), findsOneWidget);
      expect(navController.currentIndex, 2);

      // Step 6: Profile, household & options (auto-switches to tab 0)
      await tester.tap(nextBtn);
      await tester.pumpAndSettle();
      expect(find.text('Profile, household & options'), findsOneWidget);
      expect(navController.currentIndex, 0);

      // Step 7: Navigation bar (auto-switches back to tab 1)
      await tester.tap(nextBtn);
      await tester.pumpAndSettle();
      expect(find.text('Navigation bar'), findsOneWidget);
      expect(navController.currentIndex, 1);
      expect(find.text('Get started'), findsOneWidget);

      // Complete tutorial
      await tester.tap(nextBtn);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('tutorial_cloud_overlay')),
        findsNothing,
      );
      expect(tutorialController.hasCompleted, isTrue);

      // Navigate to Profile and replay the tutorial
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, -500));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey<String>('replay_tutorial_tile')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('tutorial_cloud_overlay')),
        findsOneWidget,
      );
      expect(find.text('Welcome to PrintMoney!'), findsOneWidget);

      // Skip closes cleanly
      await tester.tap(find.byKey(const ValueKey<String>('tutorial_skip_button')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('tutorial_cloud_overlay')),
        findsNothing,
      );
    },
  );
}
