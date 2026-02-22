// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:mindcare_ai_powered_mental_health_companion/main.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/language_service.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Initialize language service
    final languageService = LanguageService();

    // Build our app and trigger a frame.
    await tester.pumpWidget(MyApp(languageService: languageService));

    // Verify that app loads without crashing
    expect(find.byType(MyApp), findsOneWidget);
  });
}
