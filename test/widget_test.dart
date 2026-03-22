import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Basic material widget renders expected text', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: Center(child: Text('MindCare Test Harness'))),
      ),
    );

    expect(find.text('MindCare Test Harness'), findsOneWidget);
  });
}
