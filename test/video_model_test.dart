import 'package:flutter_test/flutter_test.dart';
import 'package:mindcare_ai_powered_mental_health_companion/models/video_model.dart';

void main() {
  group('VideoModel', () {
    test('extractVideoIdFromUrl handles direct id and youtube links', () {
      expect(VideoModel.extractVideoIdFromUrl('dQw4w9WgXcQ'), 'dQw4w9WgXcQ');
      expect(
        VideoModel.extractVideoIdFromUrl(
          'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
        ),
        'dQw4w9WgXcQ',
      );
      expect(
        VideoModel.extractVideoIdFromUrl('https://youtu.be/dQw4w9WgXcQ'),
        'dQw4w9WgXcQ',
      );
    });

    test('formattedDuration supports mm:ss and hh:mm:ss', () {
      final shortVideo = VideoModel(
        id: '1',
        title: 'Short',
        description: 'desc',
        youtubeUrl: 'dQw4w9WgXcQ',
        thumbnailUrl: '',
        category: 'Meditation',
        durationSeconds: 125,
        createdAt: DateTime(2025, 1, 1),
      );

      final longVideo = shortVideo.copyWith(durationSeconds: 3665);

      expect(shortVideo.formattedDuration, '2:05');
      expect(longVideo.formattedDuration, '1:01:05');
    });
  });
}
