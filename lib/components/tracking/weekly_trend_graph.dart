import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mindcare_ai_powered_mental_health_companion/l10n/app_localizations.dart';
import 'package:mindcare_ai_powered_mental_health_companion/models/mood_model.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/mood_service.dart';

class WeeklyTrendGraph extends StatefulWidget {
  const WeeklyTrendGraph({super.key});

  @override
  State<WeeklyTrendGraph> createState() => _WeeklyTrendGraphState();
}

class _WeeklyTrendGraphState extends State<WeeklyTrendGraph> {
  final MoodService _moodService = MoodService();

  List<double> _weeklyData = [];
  List<String> _dayLabels = [];
  int _todayIndex = -1; // Will be calculated based on actual day
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadWeeklyData();
  }

  Future<void> _loadWeeklyData() async {
    try {
      final moods = await _moodService.getWeeklyMoods();
      final today = DateTime.now();

      final weekData = <double>[];
      final dayLabels = <String>[];

      final monday = today.subtract(Duration(days: today.weekday - 1));

      for (int i = 0; i < 7; i++) {
        final date = monday.add(Duration(days: i));
        final dateKey = _formatDate(date);

        final dayName = _localizedShortDayName(date);
        dayLabels.add(dayName);

        final mood = moods.firstWhere(
          (m) => m.date == dateKey,
          orElse: () => MoodModel.empty(),
        );

        weekData.add(mood.rating != 0 ? (mood.rating / 5.0) : 0.0);

        if (_formatDate(date) == _formatDate(today)) {
          _todayIndex = i;
        }
      }

      if (mounted) {
        setState(() {
          _weeklyData = weekData;
          _dayLabels = dayLabels;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  String _localizedShortDayName(DateTime date) {
    final code = Localizations.localeOf(context).languageCode;
    if (code == 'si') {
      const si = ['සඳු', 'අඟ', 'බදා', 'බ්‍රහ', 'සිකු', 'සෙන', 'ඉරි'];
      return si[date.weekday - 1];
    }
    if (code == 'ta') {
      const ta = ['தி', 'செ', 'பு', 'வி', 'வெ', 'ச', 'ஞா'];
      return ta[date.weekday - 1];
    }
    return DateFormat('EEE').format(date);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Container(
        margin: const EdgeInsets.only(top: 15),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF4F7F9),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }

    if (_weeklyData.isEmpty || _dayLabels.isEmpty || _weeklyData.length != 7) {
      return Container(
        margin: const EdgeInsets.only(top: 15),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF4F7F9),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Center(
          child: Text(
            'No mood data available for this week',
            style: TextStyle(color: Colors.grey, fontSize: 14),
          ),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(top: 15),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F7F9),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context)!.thisWeek.toUpperCase(),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(7, (index) {
              if (index >= _weeklyData.length || index >= _dayLabels.length) {
                return const SizedBox.shrink();
              }

              final value = _weeklyData[index];
              final isToday = index == _todayIndex;

              return Flexible(
                child: Column(
                  children: [
                    Container(
                      height: value > 0 ? 80 * value : 10,
                      width: 25,
                      decoration: BoxDecoration(
                        gradient: value > 0
                            ? LinearGradient(
                                colors: isToday
                                    ? [
                                        const Color(0xFFF6CF58),
                                        const Color(0xFF00BFA5),
                                      ]
                                    : [
                                        const Color(0xFFF2C94C),
                                        const Color(0xFF2FAE9C),
                                      ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              )
                            : null,
                        color: value == 0 ? Colors.grey[300] : null,
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _dayLabels[index],
                      style: TextStyle(
                        fontSize: 11,
                        color: isToday ? const Color(0xFF009688) : Colors.grey,
                        fontWeight: isToday
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
