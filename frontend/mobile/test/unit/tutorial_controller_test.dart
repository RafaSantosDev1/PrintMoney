import 'package:flutter_test/flutter_test.dart';
import 'package:print_money/core/storage/local_preferences_storage.dart';
import 'package:print_money/features/tutorial/controllers/tutorial_controller.dart';

void main() {
  group('TutorialController', () {
    test('opens automatically on first launch and persists completion', () async {
      final storage = MemoryPreferencesStorage();
      final controller = TutorialController(localStorage: storage);
      addTearDown(controller.dispose);

      expect(controller.isVisible, isFalse);
      await controller.initializeAndShowIfFirstLaunch();

      expect(controller.hasInitialized, isTrue);
      expect(controller.hasCompleted, isFalse);
      expect(controller.isVisible, isTrue);
      expect(controller.currentStepIndex, 0);

      // Step through all steps until completion
      for (var i = 0; i < controller.totalSteps; i++) {
        await controller.nextStep();
      }

      expect(controller.isVisible, isFalse);
      expect(controller.hasCompleted, isTrue);
      expect(
        await storage.readString(TutorialController.completionStorageKey),
        'true',
      );

      // Subsequent app launches do not auto-open the tutorial
      final restarted = TutorialController(localStorage: storage);
      addTearDown(restarted.dispose);
      await restarted.initializeAndShowIfFirstLaunch();

      expect(restarted.hasCompleted, isTrue);
      expect(restarted.isVisible, isFalse);
    });

    test('supports back navigation, skip persistence, and manual replay', () async {
      final storage = MemoryPreferencesStorage();
      final controller = TutorialController(localStorage: storage);
      addTearDown(controller.dispose);

      await controller.initializeAndShowIfFirstLaunch();
      await controller.nextStep();
      expect(controller.currentStepIndex, 1);

      controller.previousStep();
      expect(controller.currentStepIndex, 0);

      await controller.skipTutorial();
      expect(controller.isVisible, isFalse);
      expect(controller.hasCompleted, isTrue);

      // Manual replay reopens at step 0
      controller.startTutorial();
      expect(controller.isVisible, isTrue);
      expect(controller.currentStepIndex, 0);
    });
  });
}
