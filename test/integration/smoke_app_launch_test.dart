import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindcare_ai_powered_mental_health_companion/components/shared/custom_navbar.dart';
import 'package:mindcare_ai_powered_mental_health_companion/l10n/app_localizations.dart';

void main() {
  testWidgets('custom nav bar shows five core tabs', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          bottomNavigationBar: CustomNavBar(currentIndex: 0, onTap: (_) {}),
        ),
      ),
    );

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Chatbot'), findsOneWidget);
    expect(find.text('Booking'), findsOneWidget);
    expect(find.text('Resources'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });
}
