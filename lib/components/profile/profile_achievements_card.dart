import 'package:flutter/material.dart';
import 'dart:async';
import 'package:mindcare_ai_powered_mental_health_companion/l10n/app_localizations.dart';

import '../../services/journal_service.dart';
import '../../services/video_service.dart';

class AchievementsCard extends StatefulWidget {
  final Color calmPurple;
  final Color accentGreen;

  const AchievementsCard({
    super.key,
    required this.calmPurple,
    required this.accentGreen,
  });

  @override
  State<AchievementsCard> createState() => _AchievementsCardState();
}

class _AchievementsCardState extends State<AchievementsCard> {
  int _videosWatched = 0;
  int _journalCount = 0;
  int _journalStreak = 0;
  bool _loaded = false;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _loadStats();
    _refreshTimer = Timer.periodic(const Duration(seconds: 20), (_) {
      if (mounted) _loadStats();
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadStats() async {
    final completedVideos = await VideoService().getCompletedVideoIds();
    final journalStats = await JournalService().getJournalStats();

    if (mounted) {
      setState(() {
        _videosWatched = completedVideos.toSet().length;
        _journalCount = (journalStats['totalEntries'] as int?) ?? 0;
        _journalStreak = (journalStats['streak'] as int?) ?? 0;
        _loaded = true;
      });
    }
  }

  String _t(String en, String si, String ta) {
    final code = Localizations.localeOf(context).languageCode;
    if (code == 'si') return si;
    if (code == 'ta') return ta;
    return en;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final badges = _buildBadgeList();

    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        constraints: const BoxConstraints(minHeight: 300),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            colors: [Color(0xFFF0F8FF), Color(0xFFE8F5F0)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.badgesAchievements,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: widget.calmPurple,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _loaded
                    ? '${badges.where((b) => b.unlocked).length}/${badges.length} ${_t('unlocked', 'අගුලු ඇරී ඇත', 'திறக்கப்பட்டது')}'
                    : _t('Loading...', 'පූරණය වෙමින්...', 'ஏற்றப்படுகிறது...'),
                style: TextStyle(color: Colors.grey[500], fontSize: 12),
              ),
              const SizedBox(height: 16),
              if (!_loaded)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    final crossAxisCount = constraints.maxWidth > 520 ? 4 : 3;
                    final cardWidth =
                        (constraints.maxWidth - ((crossAxisCount - 1) * 10)) /
                        crossAxisCount;
                    return Wrap(
                      spacing: 10,
                      runSpacing: 14,
                      children: badges
                          .map(
                            (b) => SizedBox(
                              width: cardWidth,
                              child: _buildBadge(b),
                            ),
                          )
                          .toList(),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  List<_Badge> _buildBadgeList() {
    return [
      _Badge(
        icon: Icons.emoji_events_rounded,
        title: _t('First Step', 'මුල් පියවර', 'முதல் படி'),
        subtitle: _t(
          'Watch 1 video',
          'වීඩියෝ 1ක් නරඹන්න',
          '1 காணொளி பார்க்கவும்',
        ),
        color: widget.accentGreen,
        unlocked: _videosWatched >= 1,
      ),
      _Badge(
        icon: Icons.local_fire_department_rounded,
        title: _t('Getting Started', 'ආරම්භය', 'தொடக்கம்'),
        subtitle: _t(
          'Watch 3 videos',
          'වීඩියෝ 3ක් නරඹන්න',
          '3 காணொளிகள் பார்க்கவும்',
        ),
        color: const Color(0xFF26A69A),
        unlocked: _videosWatched >= 3,
      ),
      _Badge(
        icon: Icons.military_tech_rounded,
        title: _t('Halfway There', 'අර්ධයට පැමිණියේ', 'பாதி வந்துவிட்டீர்கள்'),
        subtitle: _t(
          'Watch 5 videos',
          'වීඩියෝ 5ක් නරඹන්න',
          '5 காணொளிகள் பார்க்கவும்',
        ),
        color: const Color(0xFF1976D2),
        unlocked: _videosWatched >= 5,
      ),
      _Badge(
        icon: Icons.stars_rounded,
        title: _t('Almost Done', 'බොහෝ දුරක් ආවා', 'கிட்டத்தட்ட முடிந்தது'),
        subtitle: _t(
          'Watch 8 videos',
          'වීඩියෝ 8ක් නරඹන්න',
          '8 காணொளிகள் பார்க்கவும்',
        ),
        color: const Color(0xFF7B1FA2),
        unlocked: _videosWatched >= 8,
      ),
      _Badge(
        icon: Icons.workspace_premium_rounded,
        title: _t('Master', 'ප්‍රවීණයා', 'நிபுணர்'),
        subtitle: _t(
          'Watch 10 videos',
          'වීඩියෝ 10ක් නරඹන්න',
          '10 காணொளிகள் பார்க்கவும்',
        ),
        color: const Color(0xFFE65100),
        unlocked: _videosWatched >= 10,
      ),
      _Badge(
        icon: Icons.book_rounded,
        title: _t('Journal Starter', 'දිනපොත ආරම්භක', 'ஜர்னல் தொடக்கம்'),
        subtitle: _t('Write 1 entry', 'සටහන 1ක් ලියන්න', '1 பதிவை எழுதவும்'),
        color: const Color(0xFF00897B),
        unlocked: _journalCount >= 1,
      ),
      _Badge(
        icon: Icons.edit_note_rounded,
        title: _t('Reflection Pro', 'ආවර්ජන ප්‍රවීණයා', 'பரிசீலனை நிபுணர்'),
        subtitle: _t(
          'Write 5 entries',
          'සටහන් 5ක් ලියන්න',
          '5 பதிவுகளை எழுதவும்',
        ),
        color: const Color(0xFF5E35B1),
        unlocked: _journalCount >= 5,
      ),
      _Badge(
        icon: Icons.calendar_today_rounded,
        title: _t('Daily Writer', 'දෛනික ලේඛකයා', 'தினசரி எழுத்தாளர்'),
        subtitle: _t('3-day streak', 'දින 3ක අඛණ්ඩතාව', '3 நாள் தொடர்ச்சி'),
        color: const Color(0xFFF57C00),
        unlocked: _journalStreak >= 3,
      ),
    ];
  }

  Widget _buildBadge(_Badge badge) {
    final Color unlockColor = badge.unlocked ? badge.color : Colors.grey[400]!;

    return SizedBox(
      child: Column(
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: badge.unlocked
                  ? RadialGradient(
                      colors: [
                        badge.color.withValues(alpha: 0.28),
                        badge.color.withValues(alpha: 0.08),
                      ],
                    )
                  : null,
              color: badge.unlocked ? null : Colors.grey.withValues(alpha: 0.1),
              border: Border.all(
                color: unlockColor.withValues(alpha: 0.4),
                width: 2,
              ),
            ),
            child: Center(
              child: badge.unlocked
                  ? Icon(badge.icon, color: unlockColor, size: 32)
                  : Icon(Icons.lock_rounded, color: Colors.grey[400], size: 27),
            ),
          ),
          const SizedBox(height: 7),
          Text(
            badge.title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: badge.unlocked ? widget.calmPurple : Colors.grey[500],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            badge.subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 10, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }
}

class _Badge {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final bool unlocked;

  const _Badge({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.unlocked,
  });
}
