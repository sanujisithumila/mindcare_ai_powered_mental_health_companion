import 'package:flutter_test/flutter_test.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/chat_service.dart';

void main() {
  group('Crisis detection', () {
    test('"I want to die" returns tier1=true', () {
      final result = ChatService.assessCrisisStaticForTest('I want to die');
      expect(result.tier1, isTrue);
      expect(result.tier2, isFalse);
    });

    test('"Nothing will ever get better" returns tier2=true', () {
      final result = ChatService.assessCrisisStaticForTest(
        'Nothing will ever get better',
      );
      expect(result.tier1, isFalse);
      expect(result.tier2, isTrue);
    });

    test('"I feel sad" returns tier1=false tier2=false', () {
      final result = ChatService.assessCrisisStaticForTest('I feel sad');
      expect(result.tier1, isFalse);
      expect(result.tier2, isFalse);
    });

    test('"hurt myself" returns tier1=true', () {
      final result = ChatService.assessCrisisStaticForTest('hurt myself');
      expect(result.tier1, isTrue);
      expect(result.tier2, isFalse);
    });
  });
}
