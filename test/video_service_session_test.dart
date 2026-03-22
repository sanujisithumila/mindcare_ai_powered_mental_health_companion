import 'package:flutter_test/flutter_test.dart';
import 'package:mindcare_ai_powered_mental_health_companion/models/video_model.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/video_service.dart';

void main() {
  group('VideoService session helpers', () {
    test('extractSessionNumber parses common labels', () {
      expect(
        VideoService.extractSessionNumber('Session 3 - Calm Breathing'),
        3,
      );
      expect(VideoService.extractSessionNumber('Part:12 sleep reset'), 12);
      expect(VideoService.extractSessionNumber('Episode #7 focus'), 7);
      expect(VideoService.extractSessionNumber('Daily grounding'), isNull);
    });

    test('resolveSessionOrder prefers explicit order field', () {
      final ordered = VideoModel(
        id: 'v1',
        title: 'Session 99 deep work',
        description: '',
        youtubeUrl: 'dQw4w9WgXcQ',
        thumbnailUrl: '',
        category: 'Focus',
        durationSeconds: 300,
        createdAt: DateTime(2025, 1, 1),
        order: 2,
      );

      expect(VideoService.resolveSessionOrder(ordered), 2);
    });
  });
}
