import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:print_money/core/storage/local_preferences_storage.dart';
import 'package:print_money/data/models/user_profile.dart';
import 'package:print_money/features/profile/controllers/profile_controller.dart';

void main() {
  group('ProfileController', () {
    test('updates profile details and clamps monthly reference day', () async {
      final controller = ProfileController(
        localStorage: MemoryPreferencesStorage(),
      );

      await controller.updateProfileInfo(
        name: 'Maria Costa',
        subtitle: 'Orçamento individual',
        monthlyReferenceDay: 35,
      );

      expect(controller.profile.name, 'Maria Costa');
      expect(controller.profile.subtitle, 'Orçamento individual');
      expect(controller.profile.monthlyReferenceDay, 28);

      controller.dispose();
    });

    test('adds, edits, and removes household members while keeping at least one', () async {
      final controller = ProfileController(
        localStorage: MemoryPreferencesStorage(),
      );
      expect(controller.profile.householdCount, 1);

      await controller.addHouseholdMember(name: 'João', role: 'Filho');
      expect(controller.profile.householdCount, 2);

      final addedId = controller.profile.members.last.id;
      await controller.updateHouseholdMember(
        id: addedId,
        name: 'João Pedro',
        role: 'Familiar',
      );
      expect(controller.profile.members.last.name, 'João Pedro');

      await controller.removeHouseholdMember(addedId);
      expect(controller.profile.householdCount, 1);

      // Ensure the last remaining person cannot be deleted
      final deletedLast = await controller.removeHouseholdMember(
        controller.profile.members.first.id,
      );
      expect(deletedLast, isFalse);
      expect(controller.profile.householdCount, 1);

      controller.dispose();
    });

    test('persists language and theme preferences across controller restarts', () async {
      final storage = MemoryPreferencesStorage();
      final firstController = ProfileController(localStorage: storage);

      await firstController.setLanguage('en');
      await firstController.setThemeMode(ThemeMode.dark);
      await firstController.setCurrency(code: 'USD', symbol: '\$');
      await firstController.updateNotifications(
        const NotificationPreferences(
          enabled: false,
          notifyOnApproach: true,
          notifyOnReach: false,
          notifyOnExceed: true,
          defaultWarningThreshold: 75,
        ),
      );
      await firstController.toggleShowPercentages(false);
      await firstController.toggleCompactCategoryCards(true);

      expect(firstController.preferences.languageCode, 'en');
      expect(firstController.preferences.themeMode, ThemeMode.dark);
      expect(firstController.preferences.currencyCode, 'USD');
      expect(firstController.preferences.notifications.enabled, isFalse);
      expect(firstController.preferences.showPercentages, isFalse);
      expect(firstController.preferences.compactCategoryCards, isTrue);
      firstController.dispose();

      // Simulate restarting the app with the same persistent storage
      final restartedController = ProfileController(localStorage: storage);
      await restartedController.initialize();
      expect(restartedController.preferences.languageCode, 'en');
      expect(restartedController.preferences.themeMode, ThemeMode.dark);
      restartedController.dispose();
    });

    test('preserves selected themeMode when deleting all user data', () async {
      final storage = MemoryPreferencesStorage();
      final controller = ProfileController(localStorage: storage);

      await controller.updateProfileInfo(
        name: 'Maria',
        subtitle: 'Teste',
        monthlyReferenceDay: 10,
      );
      await controller.setThemeMode(ThemeMode.dark);

      final deleted = await controller.deleteAllUserData();
      expect(deleted, isTrue);
      expect(controller.profile.name, 'Utilizador');
      expect(controller.preferences.themeMode, ThemeMode.dark);

      controller.dispose();
    });
  });
}
