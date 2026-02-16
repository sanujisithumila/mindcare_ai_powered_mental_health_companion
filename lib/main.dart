import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:mindcare_ai_powered_mental_health_companion/app.dart';
import 'package:mindcare_ai_powered_mental_health_companion/providers/user_provider.dart';
import 'package:mindcare_ai_powered_mental_health_companion/providers/mood_provider.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/language_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();
  print("Firebase initialized successfully");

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
        ChangeNotifierProvider.value(value: languageService),
      ],
      child: const MindCareApp(),
    );
  }
}
