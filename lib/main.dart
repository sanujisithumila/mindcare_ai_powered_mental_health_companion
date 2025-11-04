import 'package:flutter/material.dart';
import 'package:mindcare_ai_powered_mental_health_companion/app.dart';
import 'package:firebase_core/firebase_core.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  print("✅ Firebase is initialized"); // <-- check in console
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext contextgit) {
    return const MindCareApp();
  }
}
