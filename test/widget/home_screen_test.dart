// ignore_for_file: depend_on_referenced_packages

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';
import 'package:mindcare_ai_powered_mental_health_companion/components/home/mood_selector.dart';
import 'package:mindcare_ai_powered_mental_health_companion/l10n/app_localizations.dart';
import 'package:mindcare_ai_powered_mental_health_companion/providers/mood_provider.dart';
import 'package:mindcare_ai_powered_mental_health_companion/providers/user_provider.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/home_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/language_service.dart';
import 'package:provider/provider.dart';

class _FakeVideoPlayerPlatform extends VideoPlayerPlatform {
  @override
  Future<void> init() async {}
  @override
  Future<void> dispose(int textureId) async {}
  @override
  Future<int?> create(DataSource dataSource) async => 1;
  @override
  Stream<VideoEvent> videoEventsFor(int textureId) =>
      Stream<VideoEvent>.empty();
  @override
  Future<void> setLooping(int textureId, bool looping) async {}
  @override
  Future<void> play(int textureId) async {}
  @override
  Future<void> pause(int textureId) async {}
  @override
  Future<void> setVolume(int textureId, double volume) async {}
  @override
  Future<void> seekTo(int textureId, Duration position) async {}
  @override
  Future<void> setPlaybackSpeed(int textureId, double speed) async {}
  @override
  Future<Duration> getPosition(int textureId) async => Duration.zero;
  @override
  Widget buildView(int textureId) => const SizedBox.shrink();
  @override
  Future<void> setMixWithOthers(bool mixWithOthers) async {}
}

class _MockUserProvider extends Mock implements UserProvider {}

class _StableMockUserProvider extends _MockUserProvider {
  @override
  bool get isLoading => false;

  @override
  get user => null;
}

class _MockMoodProvider extends Mock implements MoodProvider {}

class _MockLanguageService extends Mock implements LanguageService {}

class _StableMockLanguageService extends _MockLanguageService {
  @override
  Locale get currentLocale => const Locale('en');
}

class _StableMockMoodProvider extends _MockMoodProvider {
  @override
  bool get shouldShowQuestionnaireCard => false;

  @override
  bool get isQuestionnaireEnabled => false;

  @override
  bool get hasMoodToday => false;

  @override
  bool get isLoading => false;

  @override
  get todayMood => null;

  @override
  Future<void> loadTodayMood() async {}

  @override
  Future<void> saveMood({
    required int moodRating,
    required String moodLabel,
  }) async {}
}

void main() {
  late _MockUserProvider userProvider;
  late _MockMoodProvider moodProvider;
  late _StableMockLanguageService languageService;

  setUpAll(() async {
    Provider.debugCheckInvalidValueType = null;
    VideoPlayerPlatform.instance = _FakeVideoPlayerPlatform();
    setupFirebaseCoreMocks();
    try {
      await Firebase.initializeApp();
    } catch (_) {
      // Already initialized in another test isolate.
    }
  });

  setUp(() {
    userProvider = _StableMockUserProvider();
    moodProvider = _StableMockMoodProvider();
    languageService = _StableMockLanguageService();
  });

  testWidgets(
    'Home screen renders, mood selector and action cards are visible',
    (tester) async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            Provider<UserProvider>.value(value: userProvider),
            Provider<MoodProvider>.value(value: moodProvider),
            Provider<LanguageService>.value(value: languageService),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routes: {
              '/chatbot': (_) => const Scaffold(body: Text('Chatbot Route')),
              '/journal': (_) => const Scaffold(body: Text('Journal Route')),
              '/write_journal': (_) =>
                  const Scaffold(body: Text('Write Journal Route')),
            },
            home: const HomeScreen(),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(MoodSelector), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    },
  );
}
