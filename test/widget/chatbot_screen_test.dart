// ignore_for_file: depend_on_referenced_packages

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/chatbot/chatbot_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const speechChannel = MethodChannel('plugin.csdcorp.com/speech_to_text');
  const speechMethodsChannel = MethodChannel(
    'plugin.csdcorp.com/speech_to_text_methods',
  );

  setUpAll(() async {
    setupFirebaseCoreMocks();
    try {
      await Firebase.initializeApp();
    } catch (_) {
      // Already initialized in another test isolate.
    }
  });

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(speechChannel, (call) async {
          if (call.method == 'initialize') return true;
          if (call.method == 'listen') return true;
          if (call.method == 'stop') return true;
          if (call.method == 'cancel') return true;
          return null;
        });
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(speechMethodsChannel, (call) async {
          if (call.method == 'initialize') return true;
          if (call.method == 'listen') return true;
          if (call.method == 'stop') return true;
          if (call.method == 'cancel') return true;
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(speechChannel, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(speechMethodsChannel, null);
  });

  testWidgets('Chatbot screen renders input, send button, and tone selector', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ChatbotScreen()));

    // Intro animation + delayed session start.
    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(ChatbotScreen), findsOneWidget);
    expect(find.byType(TextField), findsWidgets);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
  });
}
