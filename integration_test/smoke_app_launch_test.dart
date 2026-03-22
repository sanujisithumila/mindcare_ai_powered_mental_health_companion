import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('smoke placeholder', (tester) async {
    expect(find.byType(Object), findsNothing);
  });
}
