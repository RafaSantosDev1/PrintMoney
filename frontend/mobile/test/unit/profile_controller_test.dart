import 'package:flutter_test/flutter_test.dart';
import 'package:print_money/features/profile/controllers/profile_controller.dart';

void main() {
  group('ProfileController', () {
    test('updates profile details and clamps monthly reference day', () {
      final controller = ProfileController();

      controller.updateProfileInfo(
        name: 'Maria Costa',
        subtitle: 'Orçamento individual',
        monthlyReferenceDay: 35,
      );

      expect(controller.profile.name, 'Maria Costa');
      expect(controller.profile.subtitle, 'Orçamento individual');
      expect(controller.profile.monthlyReferenceDay, 28);

      controller.dispose();
    });

    test('adds and removes household members while keeping at least one person', () {
      final controller = ProfileController();
      expect(controller.profile.householdCount, 2);

      controller.addHouseholdMember(name: 'João', role: 'Filho');
      expect(controller.profile.householdCount, 3);

      final lastId = controller.profile.members.last.id;
      controller.removeHouseholdMember(lastId);
      expect(controller.profile.householdCount, 2);

      // Remove down to 1, then ensure the last member cannot be removed.
      controller.removeHouseholdMember(controller.profile.members.last.id);
      expect(controller.profile.householdCount, 1);

      controller.removeHouseholdMember(controller.profile.members.first.id);
      expect(controller.profile.householdCount, 1);

      controller.dispose();
    });

    test('updates preferences and currency', () {
      final controller = ProfileController();

      controller.setCurrency(code: 'USD', symbol: '\$');
      controller.toggleGlobalLimitAlerts(false);
      controller.toggleShowPercentages(false);
      controller.toggleCompactCategoryCards(true);

      final prefs = controller.profile.preferences;
      expect(prefs.currencyCode, 'USD');
      expect(prefs.currencySymbol, '\$');
      expect(prefs.globalLimitAlerts, isFalse);
      expect(prefs.showPercentages, isFalse);
      expect(prefs.compactCategoryCards, isTrue);

      controller.dispose();
    });
  });
}
