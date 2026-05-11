import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mindcare_ai_powered_mental_health_companion/l10n/app_localizations.dart';
import 'package:mindcare_ai_powered_mental_health_companion/models/mood_model.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/mood_service.dart';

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
  final MoodService _moodService = MoodService();
  bool _loaded = false;
  bool _showThisWeek = false;
  int _weekOffset = 0;
  List<MoodModel> _moods = const [];

  @override
  void initState() {
    super.initState();
    _loadMoods();
  }

  Future<void> _loadMoods() async {
    final moods = await _moodService.getAllMoods();
    if (!mounted) return;
    setState(() {
      _moods = moods..sort((a, b) => a.timestamp.compareTo(b.timestamp));
      _loaded = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final weekMoods = _moodsForWeek(_weekOffset);
    final visible = _showThisWeek ? weekMoods : _recentMoods();
    final avg = _averageRating(visible);
    final distribution = _distributionFor(visible);
    final totalEntries = visible.length;

    return Card(
      elevation: 2,
      shadowColor: widget.calmPurple.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: const LinearGradient(
            colors: [Colors.white, Color(0xFFE8F5F3)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: widget.calmPurple.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.insights_rounded,
                      color: widget.calmPurple,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _t(
                        context,
                        'Mood Distribution',
                        'මනෝභාව ව්‍යාප්තිය',
                        'மனநிலை பகிர்வு',
                      ),
                      style: TextStyle(
                        color: widget.calmPurple,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 10),
                  _periodToggle(context),
                ],
              ),
              const SizedBox(height: 12),
              if (!_loaded)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 26),
                  child: Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              else if (totalEntries == 0)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      l.noDataYet,
                      style: const TextStyle(
                        color: Color(0xFF8FA2B5),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                )
              else
                Column(
                  children: [
                    SizedBox(
                      height: 160,
                      child: Row(
                        children: [
                          Expanded(
                            child: _showThisWeek
                                ? TweenAnimationBuilder<double>(
                                    tween: Tween<double>(begin: 0, end: 1),
                                    duration: const Duration(milliseconds: 700),
                                    curve: Curves.easeOutCubic,
                                    builder: (context, progress, _) {
                                      return _MoodLineChart(
                                        moods: visible,
                                        average: avg,
                                        progress: progress,
                                      );
                                    },
                                  )
                                : _MoodDonut(
                                    distribution: distribution,
                                    centerLabel: avg.toStringAsFixed(1),
                                    centerSubLabel: l.avgMood,
                                  ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(child: _legend(distribution, l)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF4F8FC),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Text(
                            l.entriesLabel,
                            style: const TextStyle(
                              color: Color(0xFF607D8B),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '$totalEntries',
                            style: TextStyle(
                              color: widget.calmPurple,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _t(BuildContext context, String en, String si, String ta) {
    final code = Localizations.localeOf(context).languageCode;
    if (code == 'si') return si;
    if (code == 'ta') return ta;
    return en;
  }

  Widget _periodToggle(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final lang = Localizations.localeOf(context).languageCode;

    String weekLabel(int offset) {
      if (offset == 0) return l.thisWeek;
      if (offset == 1) {
        if (lang == 'si') return 'පසුගිය සතිය';
        if (lang == 'ta') return 'கடந்த வாரம்';
        return 'Last Week';
      }
      if (lang == 'si') return 'සති 2කට පෙර';
      if (lang == 'ta') return '2 வாரங்களுக்கு முன்';
      return '2 Weeks Ago';
    }

    final weekOptions = <int, String>{
      0: weekLabel(0),
      1: weekLabel(1),
      2: weekLabel(2),
    };

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF3F8),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _toggleChip(
              label: l.moodOverall,
              selected: !_showThisWeek,
              onTap: () => setState(() {
                _showThisWeek = false;
              }),
            ),
            Container(
              margin: const EdgeInsets.only(left: 1),
              padding: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: _showThisWeek ? Colors.white : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<int>(
                  value: _weekOffset,
                  icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 16),
                  isDense: true,
                  padding: EdgeInsets.zero,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: Color(0xFF0E365E),
                    fontWeight: FontWeight.w700,
                  ),
                  items: weekOptions.entries
                      .map(
                        (e) => DropdownMenuItem<int>(
                          value: e.key,
                          child: Text(e.value, overflow: TextOverflow.ellipsis),
                        ),
                      )
                      .toList(),
                  selectedItemBuilder: (context) => weekOptions.entries
                      .map(
                        (_) => Text(
                          weekOptions[_weekOffset] ?? '',
                          overflow: TextOverflow.ellipsis,
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() {
                      _showThisWeek = true;
                      _weekOffset = value;
                    });
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _toggleChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: const Color(0xFF0E365E).withValues(alpha: 0.08),
                    blurRadius: 6,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? const Color(0xFF0E365E) : const Color(0xFF637789),
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _legend(Map<int, int> distribution, AppLocalizations l) {
    final labels = <int, String>{
      1: l.veryLow,
      2: l.low,
      3: l.neutral,
      4: l.good,
      5: l.excellent,
    };

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (i) {
        final rating = i + 1;
        final color = _MoodDonut.segmentColor(rating);
        final count = distribution[rating] ?? 0;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  labels[rating]!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF486173),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '$count',
                style: const TextStyle(
                  color: Color(0xFF0E365E),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  List<MoodModel> _recentMoods() {
    final items = [..._moods];
    if (items.length > 7) {
      return items.sublist(items.length - 7);
    }
    return items;
  }

  List<MoodModel> _moodsForWeek(int offset) {
    final reference = DateTime.now().subtract(Duration(days: offset * 7));
    final weekStart = DateTime(
      reference.year,
      reference.month,
      reference.day,
    ).subtract(Duration(days: reference.weekday - 1));
    final weekEnd = weekStart.add(
      const Duration(days: 6, hours: 23, minutes: 59),
    );

    return _moods
        .where(
          (mood) =>
              !mood.timestamp.isBefore(weekStart) &&
              !mood.timestamp.isAfter(weekEnd),
        )
        .toList();
  }

  double _averageRating(List<MoodModel> moods) {
    if (moods.isEmpty) return 0;
    final total = moods.fold<int>(0, (sum, mood) => sum + mood.rating);
    return total / moods.length;
  }

  Map<int, int> _distributionFor(List<MoodModel> moods) {
    final distribution = <int, int>{for (var i = 1; i <= 5; i++) i: 0};
    for (final mood in moods) {
      final rating = mood.rating.clamp(1, 5);
      distribution[rating] = (distribution[rating] ?? 0) + 1;
    }
    return distribution;
  }
}

class _MoodDonut extends StatelessWidget {
  final Map<int, int> distribution;
  final String centerLabel;
  final String centerSubLabel;

  const _MoodDonut({
    required this.distribution,
    required this.centerLabel,
    required this.centerSubLabel,
  });

  static Color segmentColor(int rating) {
    switch (rating) {
      case 1:
        return const Color(0xFFE57373);
      case 2:
        return const Color(0xFFFFB74D);
      case 3:
        return const Color(0xFFFFEE58);
      case 4:
        return const Color(0xFF81C784);
      case 5:
      default:
        return const Color(0xFF26A69A);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size.square(120),
            painter: _DonutPainter(distribution: distribution),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                centerLabel,
                style: const TextStyle(
                  color: Color(0xFF0E365E),
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                centerSubLabel,
                style: const TextStyle(
                  color: Color(0xFF607D8B),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MoodLineChart extends StatelessWidget {
  final List<MoodModel> moods;
  final double average;
  final double progress;

  const _MoodLineChart({
    required this.moods,
    required this.average,
    required this.progress,
  });

  List<int?> _valuesFromVisibleDays() {
    final map = <String, int>{};
    for (final mood in moods) {
      final key =
          '${mood.timestamp.year}-${mood.timestamp.month}-${mood.timestamp.day}';
      map[key] = mood.rating;
    }

    final days = map.keys.toList()..sort();
    if (days.isEmpty) return const [null];
    return days.map((key) => map[key]).toList();
  }

  @override
  Widget build(BuildContext context) {
    final values = _valuesFromVisibleDays();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: CustomPaint(
              size: const Size(double.infinity, double.infinity),
              painter: _LineChartPainter(values, progress),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          average == 0 ? '—' : average.toStringAsFixed(1),
          style: const TextStyle(
            color: Color(0xFF0E365E),
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          AppLocalizations.of(context)!.avgMood,
          style: const TextStyle(color: Color(0xFF607D8B), fontSize: 11),
        ),
      ],
    );
  }
}

class _LineChartPainter extends CustomPainter {
  final List<int?> values;
  final double progress;

  _LineChartPainter(this.values, this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = const Color(0xFFF4F8FC);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(6)),
      bg,
    );

    final linePaint = Paint()
      ..color = const Color(0xFF2A5A7A)
      ..strokeWidth = 2.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final dotPaint = Paint()..color = const Color(0xFF0E365E);
    final stepX = values.length <= 1
        ? size.width
        : size.width / (values.length - 1);

    final points = <Offset>[];
    for (var i = 0; i < values.length; i++) {
      final value = values[i];
      final x = i * stepX;
      final y = value == null
          ? size.height * 0.65
          : size.height - ((value - 1) / 4) * (size.height - 24) - 12;
      points.add(Offset(x, y));
    }

    for (var i = 0; i < points.length - 1; i++) {
      if (values[i] != null && values[i + 1] != null) {
        final p1 = points[i];
        final p2 = points[i + 1];
        final segmentStart = i / (points.length - 1);
        final segmentEnd = (i + 1) / (points.length - 1);

        if (progress <= segmentStart) continue;
        if (progress >= segmentEnd) {
          canvas.drawLine(p1, p2, linePaint);
          continue;
        }

        final localT = (progress - segmentStart) / (segmentEnd - segmentStart);
        final partial = Offset(
          p1.dx + (p2.dx - p1.dx) * localT,
          p1.dy + (p2.dy - p1.dy) * localT,
        );
        canvas.drawLine(p1, partial, linePaint);
      }
    }

    for (var i = 0; i < points.length; i++) {
      if (values[i] != null && progress >= i / math.max(1, points.length - 1)) {
        canvas.drawCircle(points[i], 3.5, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) {
    return oldDelegate.values != values || oldDelegate.progress != progress;
  }
}

class _DonutPainter extends CustomPainter {
  final Map<int, int> distribution;

  const _DonutPainter({required this.distribution});

  @override
  void paint(Canvas canvas, Size size) {
    final total = distribution.values.fold<int>(0, (sum, value) => sum + value);
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;
    final strokeWidth = radius * 0.34;

    final trackPaint = Paint()
      ..color = const Color(0xFFE9EEF5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius - strokeWidth / 2, trackPaint);
    if (total == 0) return;

    var startAngle = -math.pi / 2;
    const gap = 0.06;

    for (var rating = 1; rating <= 5; rating++) {
      final count = distribution[rating] ?? 0;
      if (count <= 0) continue;
      final sweep = (count / total) * (math.pi * 2);
      final adjustedSweep = math.max(0.0, sweep - gap).toDouble();
      final paint = Paint()
        ..color = _MoodDonut.segmentColor(rating)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - strokeWidth / 2),
        startAngle,
        adjustedSweep,
        false,
        paint,
      );
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) {
    return oldDelegate.distribution != distribution;
  }
}
