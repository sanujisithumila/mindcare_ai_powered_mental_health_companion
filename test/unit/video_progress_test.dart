import 'package:flutter_test/flutter_test.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/video_service.dart';

void main() {
  group('Video progress logic', () {
    test('Session 1 always unlocked', () {
      final unlocked = VideoService.isSessionUnlocked(
        sessionOrder: 1,
        completedSessionOrders: <int>{},
      );
      expect(unlocked, isTrue);
    });

    test('Session 2 locked if session 1 not watched', () {
      final unlocked = VideoService.isSessionUnlocked(
        sessionOrder: 2,
        completedSessionOrders: <int>{},
      );
      expect(unlocked, isFalse);
    });

    test('Session 2 unlocked if session 1 watched 80%+', () {
      final unlocked = VideoService.isSessionUnlocked(
        sessionOrder: 2,
        completedSessionOrders: <int>{1},
      );
      expect(unlocked, isTrue);
    });

    test('Completion percentage = watched/total x 100', () {
      final percentage = VideoService.completionPercentage(
        watchedSeconds: 80,
        totalDurationSeconds: 100,
      );
      expect(percentage, 80.0);
    });
  });
}
