import 'package:flutter_test/flutter_test.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/chat_service.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/emotion_analysis_service.dart';

void main() {
  group('Chat context summary helpers', () {
    test('normalizeLevel("high") returns "high"', () {
      expect(ChatService.normalizeLevelStaticForTest('high'), 'high');
    });

    test('normalizeLevel("Medium") returns "moderate"', () {
      expect(ChatService.normalizeLevelStaticForTest('Medium'), 'moderate');
    });

    test('normalizeLevel("low") returns "low"', () {
      expect(ChatService.normalizeLevelStaticForTest('low'), 'low');
    });

    test('psychoeducation snippet for anxiety is not empty', () {
      final snippet = ChatService.psychoeducationSnippetStaticForTest(
        'I feel very anxious today.',
      );
      expect(snippet.trim().isNotEmpty, isTrue);
    });

    test('psychoeducation snippet for stress is not empty', () {
      final snippet = ChatService.psychoeducationSnippetStaticForTest(
        'Work stress is overwhelming me.',
      );
      expect(snippet.trim().isNotEmpty, isTrue);
    });

    test('suggestion chips for tier1 crisis returns crisis chips', () {
      final chips = ChatService.suggestionChipsStaticForTest(
        emotion: EmotionProfile.neutral(),
        tier1: true,
        tier2: false,
      );

      expect(chips, contains('Call crisis hotline'));
      expect(chips, contains('Emergency support'));
      expect(chips.length, 4);
    });
  });
}
