import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindcare_ai_powered_mental_health_companion/models/video_model.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/resources/video_player_screen.dart';

void main() {
  testWidgets('VideoPlayerScreen shows fallback for invalid video id', (
    WidgetTester tester,
  ) async {
    final video = VideoModel(
      id: 'invalid_video',
      title: 'Broken Video',
      description: 'This should fail in-app playback',
      youtubeUrl: 'https://youtube.com/watch?v=bad',
      thumbnailUrl: '',
      category: 'Meditation',
      durationSeconds: 60,
      createdAt: DateTime(2025, 1, 1),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: VideoPlayerScreen(video: video),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Cannot Play In-App'), findsOneWidget);
    expect(find.text('Open in YouTube'), findsOneWidget);
  });
}
