import 'package:flutter_test/flutter_test.dart';
import 'package:print_money/features/navigation/controllers/navigation_controller.dart';

void main() {
  group('NavigationController', () {
    test('starts on Orçamento (index 1) with 3 main sections', () {
      final controller = NavigationController();

      expect(controller.currentIndex, 1);
      expect(controller.sections.length, 3);
      expect(controller.sections.map((s) => s.label).toList(), [
        'Perfil',
        'Orçamento',
        'Estatísticas',
      ]);
      expect(controller.currentSection.label, 'Orçamento');

      controller.dispose();
    });

    test('updates currentIndex and notifies listeners when switching tabs', () {
      final controller = NavigationController();
      var notifications = 0;
      controller.addListener(() => notifications++);

      controller.selectIndex(0);
      expect(controller.currentIndex, 0);
      expect(controller.currentSection.label, 'Perfil');

      controller.selectIndex(2);
      expect(controller.currentIndex, 2);
      expect(controller.currentSection.label, 'Estatísticas');
      expect(notifications, 2);

      controller.dispose();
    });

    test('ignores out-of-range and duplicate index selections', () {
      final controller = NavigationController();
      var notifications = 0;
      controller.addListener(() => notifications++);

      controller.selectIndex(1);
      controller.selectIndex(-1);
      controller.selectIndex(99);

      expect(controller.currentIndex, 1);
      expect(notifications, 0);

      controller.dispose();
    });
  });
}
