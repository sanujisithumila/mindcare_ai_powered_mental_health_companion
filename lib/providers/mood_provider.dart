import 'package:flutter/material.dart';
import 'package:mindcare_ai_powered_mental_health_companion/models/mood_model.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/mood_service.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/notification_service.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/questionnaire_service.dart';

class MoodProvider with ChangeNotifier {
  final MoodService _moodService = MoodService();
  final QuestionnaireService _questionnaireService = QuestionnaireService();

  MoodModel? _todayMood;
  bool _isLoading = false;
  bool _hasMoodToday = false;
  int _consecutiveDays = 0;
  DateTime? _lastCompletionDate;
  bool _questionnaireNotificationSent = false;

  MoodModel? get todayMood => _todayMood;
  bool get isLoading => _isLoading;
  bool get hasMoodToday => _hasMoodToday;
  int get consecutiveDays => _consecutiveDays;

  /// Show the wellbeing questionnaire card every 2 days after the last completion.
  /// If never completed, always show it.
  bool get shouldShowQuestionnaireCard {
    // Keep legacy behavior for visibility checks elsewhere.
    return shouldShowQuestionnaireCardForDate(
      _lastCompletionDate,
      DateTime.now(),
    );
  }

  /// Whether the questionnaire is currently enabled (clickable).
  /// After completing the questionnaire it remains disabled for that same day.
  /// It becomes enabled again on the next calendar day.
  bool get isQuestionnaireEnabled {
    if (_lastCompletionDate == null) return true;
    final now = DateTime.now();
    final completionDay = DateTime(
      _lastCompletionDate!.year,
      _lastCompletionDate!.month,
      _lastCompletionDate!.day,
    );
    final today = DateTime(now.year, now.month, now.day);
    return !today.isAtSameMomentAs(completionDay);
  }

  @visibleForTesting
  static bool shouldShowQuestionnaireCardForDate(
    DateTime? lastCompletionDate,
    DateTime now,
  ) {
    if (lastCompletionDate == null) return true;
    return now.difference(lastCompletionDate).inDays >= 2;
  }

  @visibleForTesting
  static double averageMoodForRatings(List<int> ratings) {
    if (ratings.isEmpty) return 0.0;
    final total = ratings.fold<int>(0, (sum, value) => sum + value);
    return total / ratings.length;
  }

  @visibleForTesting
  static String moodTrendForRatings(List<int> ratings) {
    if (ratings.length < 2) return 'stable';
    final split = (ratings.length / 2).floor().clamp(1, ratings.length);
    final first = ratings.take(split).toList();
    final second = ratings.skip(split).toList();

    final firstAvg = averageMoodForRatings(first);
    final secondAvg = second.isEmpty ? firstAvg : averageMoodForRatings(second);

    if (secondAvg - firstAvg >= 0.35) return 'improving';
    if (firstAvg - secondAvg >= 0.35) return 'declining';
    return 'stable';
  }

  @visibleForTesting
  static bool moodSuddenDropDetected(List<DateTime> dates, List<int> ratings) {
    if (dates.length != ratings.length || dates.length < 2) return false;
    for (int i = 1; i < dates.length; i++) {
      final dayGap = dates[i].difference(dates[i - 1]).inDays.abs();
      final drop = ratings[i - 1] - ratings[i];
      if (dayGap <= 2 && drop >= 2) return true;
    }
    return false;
  }

  /// Kept for backward compatibility.
  bool get canShowDailyCheckIn => _consecutiveDays >= 2;

  Future<void> loadTodayMood() async {
    _isLoading = true;
    notifyListeners();

    try {
      _todayMood = await _moodService.getTodayMood();
      _hasMoodToday = _todayMood != null;
      _consecutiveDays = await _moodService.getConsecutiveMoodDays();
      _lastCompletionDate = await _questionnaireService.getLastCompletionDate();

      // Send a push notification the first time the questionnaire becomes due
      // this session (every 2 days), but only once per app session.
      if (shouldShowQuestionnaireCard && !_questionnaireNotificationSent) {
        _questionnaireNotificationSent = true;
        NotificationService().showLocalNotification(
          title: 'Wellbeing Check-In Ready',
          body:
              'Your check-in questionnaire is ready. Please complete it to track your progress.',
          type: 'questionnaire_reminder',
          payload: '/home',
        );
      }
    } catch (e) {
      debugPrint('Error loading mood: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Call after the user completes the questionnaire to reset the 2-day timer.
  void markQuestionnaireCompleted() {
    _lastCompletionDate = DateTime.now();
    notifyListeners();
  }

  Future<void> saveMood({
    required int moodRating,
    required String moodLabel,
  }) async {
    try {
      await _moodService.saveMood(moodRating: moodRating, moodLabel: moodLabel);

      _todayMood = MoodModel(
        rating: moodRating,
        label: moodLabel,
        date: _formatDate(DateTime.now()),
        timestamp: DateTime.now(),
      );
      _hasMoodToday = true;
      // Increment streak optimistically (today just got logged)
      if (_consecutiveDays == 0 || _todayMood != null) {
        _consecutiveDays = await _moodService.getConsecutiveMoodDays();
      }
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  void checkAndResetForNewDay() {
    if (_todayMood != null) {
      final today = _formatDate(DateTime.now());
      if (_todayMood!.date != today) {
        _todayMood = null;
        _hasMoodToday = false;
        notifyListeners();
      }
    }
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
