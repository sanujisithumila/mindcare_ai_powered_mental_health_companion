import 'package:flutter/material.dart';
import 'package:mindcare_ai_powered_mental_health_companion/models/mood_model.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/mood_service.dart';

class MoodProvider with ChangeNotifier {
  final MoodService _moodService = MoodService();

  MoodModel? _todayMood;
  bool _isLoading = false;
  bool _hasMoodToday = false;

  MoodModel? get todayMood => _todayMood;
  bool get isLoading => _isLoading;
  bool get hasMoodToday => _hasMoodToday;

  Future<void> loadTodayMood() async {
    _isLoading = true;
    notifyListeners();

    try {
      _todayMood = await _moodService.getTodayMood();
      _hasMoodToday = _todayMood != null;
    } catch (e) {
      debugPrint('Error loading mood: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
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
