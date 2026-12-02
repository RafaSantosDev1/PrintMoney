import 'package:flutter_test/flutter_test.dart';
import 'package:print_money/features/navigation/controllers/navigation_controller.dart';

void main() {
  group('NavigationController', () {
    test('starts at index 0 with 4 default sections', () {
      final controller = NavigationController();

      expect(controller.currentIndex, 0);
      expect(controller.sections.length, 4);
      expect(controller.currentSection.label, 'Home');

      controller.dispose();
    });

    test('updates currentIndex and notifies listeners when selecting a new tab', () {
      final controller = NavigationController();
      var notifications = 0;
      controller.addListener(() => notifications++);

      controller.selectIndex(3);

      expect(controller.currentIndex, 3);
      expect(controller.currentSection.label, 'Profile');
      expect(notifications, 1);

      controller.dispose();
    });

    test('ignores out-of-range and duplicate index selections', () {
      final controller = NavigationController();
      var notifications = 0;
      controller.addListener(() => notifications++);

      controller.selectIndex(0);
      controller.selectIndex(-1);
      controller.selectIndex(99);

      expect(controller.currentIndex, 0);
      expect(notifications, 0);

      controller.dispose();
    });
  });
}
