import 'package:flutter_test/flutter_test.dart';
import 'package:mindcare_ai_powered_mental_health_companion/routes/routes.dart';

void main() {
  testWidgets('app route table exposes core routes', (tester) async {
    final routes = AppRoutes.getRoutes();

    expect(routes.containsKey(AppRoutes.main), isTrue);
    expect(routes.containsKey(AppRoutes.chatbot), isTrue);
    expect(routes.containsKey(AppRoutes.notificationCenter), isTrue);

    expect(routes[AppRoutes.main], isNotNull);
    expect(routes[AppRoutes.login], isNotNull);
  });
}
