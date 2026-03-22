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

  // Load environment variables
  await dotenv.load(fileName: '.env');
  debugPrint("GEMINI_API_KEY: ${dotenv.env['GEMINI_API_KEY']}");

  await Firebase.initializeApp();
  debugPrint("Firebase initialized successfully");

  // Initialize notification service
  await NotificationService().initialize();

  final languageService = LanguageService();
  await languageService.initialize();

  runApp(MyApp(languageService: languageService));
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
