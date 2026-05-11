import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:mindcare_ai_powered_mental_health_companion/app.dart';
import 'package:mindcare_ai_powered_mental_health_companion/providers/user_provider.dart';
import 'package:mindcare_ai_powered_mental_health_companion/providers/mood_provider.dart';
import 'package:mindcare_ai_powered_mental_health_companion/providers/nav_controller.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/language_service.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Do not block app launch if .env is missing on a device build.
  try {
    await dotenv.load(fileName: '.env');
  } catch (e) {
    debugPrint('dotenv load skipped: $e');
  }

  try {
    await Firebase.initializeApp();
    debugPrint('Firebase initialized successfully');
  } catch (e) {
    debugPrint('Firebase initialization failed: $e');
  }

  final languageService = LanguageService();
  try {
    await languageService.initialize();
  } catch (e) {
    debugPrint('Language service initialization failed: $e');
  }

  runApp(MyApp(languageService: languageService));

  // Run heavier services after first frame so startup remains responsive.
  unawaited(
    Future<void>(() async {
      try {
        await NotificationService().initialize();
      } catch (e) {
        debugPrint('Notification service initialization failed: $e');
      }
    }),
  );
}

class MyApp extends StatelessWidget {
  final LanguageService languageService;

  const MyApp({super.key, required this.languageService});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => MoodProvider()),
        ChangeNotifierProvider(create: (_) => NavController()),
        ChangeNotifierProvider.value(value: languageService),
      ],
      child: const MindCareApp(),
    );
  }
}
