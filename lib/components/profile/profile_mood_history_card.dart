import 'package:flutter/material.dart';
import '../../models/mood_model.dart';
import '../../services/mood_service.dart';

class MoodHistoryCard extends StatefulWidget {
  final Color calmPurple;
  final Color accentGreen;

  const MoodHistoryCard({
    super.key,
    required this.calmPurple,
    required this.accentGreen,
  });

  @override
  State<MoodHistoryCard> createState() => _MoodHistoryCardState();
}

class _MoodHistoryCardState extends State<MoodHistoryCard> {
  bool _loaded = false;
  late List<int?> _weeklyRatings;

  @override
  void initState() {
    super.initState();
    _weeklyRatings = List<int?>.filled(7, null);
    _loadMoods();
  }

  Future<void> _loadMoods() async {
    final moods = await MoodService().getWeeklyMoods();
    if (!mounted) return;

    final data = List<int?>.filled(7, null);
    for (final MoodModel m in moods) {
      final idx = m.timestamp.weekday - 1; // Mon=0 ... Sun=6
      if (idx >= 0 && idx < 7) {
        data[idx] = m.rating;
      }
    }

    setState(() {
      _weeklyRatings = data;
      _loaded = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final labels = const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final entries = _weeklyRatings.whereType<int>().length;
    final avg = entries == 0
        ? 0.0
        : _weeklyRatings.whereType<int>().reduce((a, b) => a + b) / entries;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Mood Distribution',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: widget.calmPurple,
                    fontSize: 15,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: widget.accentGreen.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    'This Week',
                    style: TextStyle(
                      color: widget.accentGreen,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (!_loaded)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 26),
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              )
            else
              Column(
                children: [
                  Container(
                    padding: const EdgeInsets.fromLTRB(10, 12, 10, 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7FAFC),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: List.generate(labels.length, (i) {
                        final value = _weeklyRatings[i];
                        final barHeight = value == null
                            ? 8.0
                            : 18.0 + value * 14;
                        final color = value == null
                            ? Colors.grey.shade300
                            : _moodColor(value);

                        return Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                value?.toString() ?? '-',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: value == null
                                      ? Colors.grey.shade500
                                      : const Color(0xFF455A64),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                width: 16,
                                height: barHeight,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  gradient: LinearGradient(
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.topCenter,
                                    colors: [
                                      color,
                                      color.withValues(alpha: 0.55),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                labels[i],
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Color(0xFF607D8B),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _summaryTile('Entries', '$entries', widget.calmPurple),
                      const SizedBox(width: 8),
                      _summaryTile(
                        'Average',
                        avg == 0 ? '-' : avg.toStringAsFixed(1),
                        widget.accentGreen,
                      ),
                    ],
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _summaryTile(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.09),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: Color(0xFF607D8B)),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _moodColor(int value) {
    if (value >= 4) return const Color(0xFF26A69A);
    if (value == 3) return const Color(0xFFFFB300);
    return const Color(0xFFEF5350);
  }
}
