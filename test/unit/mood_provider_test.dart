import 'package:flutter_test/flutter_test.dart';
import 'package:mindcare_ai_powered_mental_health_companion/providers/mood_provider.dart';

void main() {
  group('MoodProvider analytics helpers', () {
    test('Average of [1,2,3,4,5] = 3.0', () {
      final avg = MoodProvider.averageMoodForRatings([1, 2, 3, 4, 5]);
      expect(avg, 3.0);
    });

    test('Trend: second half higher = improving', () {
      final trend = MoodProvider.moodTrendForRatings([1, 2, 3, 4, 5]);
      expect(trend, 'improving');
    });

    test('Trend: first half higher = declining', () {
      final trend = MoodProvider.moodTrendForRatings([5, 4, 3, 2, 1]);
      expect(trend, 'declining');
    });

    test('Drop of 2+ in 2 days = moodSuddenDrop true', () {
      final dates = [DateTime(2026, 3, 1), DateTime(2026, 3, 2)];
      final ratings = [4, 2];

      final dropped = MoodProvider.moodSuddenDropDetected(dates, ratings);
      expect(dropped, isTrue);
    });

    test('shouldShowQuestionnaireCard 2-day rule works', () {
      final now = DateTime(2026, 3, 22, 12);
      final oneDayAgo = now.subtract(const Duration(days: 1));
      final twoDaysAgo = now.subtract(const Duration(days: 2));

      expect(
        MoodProvider.shouldShowQuestionnaireCardForDate(oneDayAgo, now),
        isFalse,
      );
      expect(
        MoodProvider.shouldShowQuestionnaireCardForDate(twoDaysAgo, now),
        isTrue,
      );
      expect(
        MoodProvider.shouldShowQuestionnaireCardForDate(null, now),
        isTrue,
      );
    });
  });
}
