// ignore_for_file: depend_on_referenced_packages

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindcare_ai_powered_mental_health_companion/l10n/app_localizations.dart';
import 'package:mindcare_ai_powered_mental_health_companion/models/video_model.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/resources/dynamic_playlist_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/resources/resources_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    setupFirebaseCoreMocks();
    try {
      await Firebase.initializeApp();
    } catch (_) {
      // Already initialized in another test isolate.
    }
  });

  testWidgets('Resources screen renders and filter chips are visible', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const ResourcesScreen(),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(ResourcesScreen), findsOneWidget);
    expect(find.text('Wellness Resources'), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
  });

  testWidgets('Heart icon toggles only tapped video', (tester) async {
    final videos = [
      VideoModel(
        id: 'v1',
        title: 'Meditation 1',
        description: 'Desc 1',
        youtubeUrl: 'https://youtu.be/dQw4w9WgXcQ',
        thumbnailUrl: '',
        category: 'Meditation',
        durationSeconds: 300,
        createdAt: DateTime(2026, 3, 1),
      ),
      VideoModel(
        id: 'v2',
        title: 'Meditation 2',
        description: 'Desc 2',
        youtubeUrl: 'https://youtu.be/oHg5SJYRHA0',
        thumbnailUrl: '',
        category: 'Meditation',
        durationSeconds: 360,
        createdAt: DateTime(2026, 3, 2),
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: DynamicPlaylistScreen(
          title: 'My List',
          icon: Icons.play_circle_outline,
          gradientColors: const [Color(0xFF0E365E), Color(0xFF00BFA5)],
          loader: () async => videos,
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.favorite_border), findsNWidgets(2));

    await tester.tap(find.byIcon(Icons.favorite_border).first);
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.favorite), findsOneWidget);
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
  });
}
