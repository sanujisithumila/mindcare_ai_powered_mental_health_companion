import 'package:flutter/material.dart';
import '../../services/video_service.dart';
import '../../services/journal_service.dart';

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

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final videoStats = await VideoService().getWatchStats();
    final journalStats = await JournalService().getJournalStats();

    if (mounted) {
      setState(() {
        _videosWatched = videoStats['totalVideosWatched'] ?? 0;
        _journalCount = (journalStats['totalEntries'] as int?) ?? 0;
        _journalStreak = (journalStats['streak'] as int?) ?? 0;
        _loaded = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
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
                'Badges & Achievements',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: widget.calmPurple,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _loaded
                    ? '${badges.where((b) => b.unlocked).length}/${badges.length} unlocked'
                    : 'Loading…',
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
                Wrap(
                  spacing: 14,
                  runSpacing: 18,
                  children: badges.map((b) => _buildBadge(b)).toList(),
                ),
            ],
          ),
        ), // Padding
      ), // Container
    );
  }

  List<_Badge> _buildBadgeList() {
    return [
      _Badge(
        icon: Icons.emoji_events_rounded,
        title: 'First Step',
        subtitle: 'Watch 1 video',
        color: widget.accentGreen,
        unlocked: _videosWatched >= 1,
      ),
      _Badge(
        icon: Icons.local_fire_department_rounded,
        title: 'Getting Started',
        subtitle: 'Watch 3 videos',
        color: const Color(0xFF26A69A),
        unlocked: _videosWatched >= 3,
      ),
      _Badge(
        icon: Icons.military_tech_rounded,
        title: 'Halfway There',
        subtitle: 'Watch 5 videos',
        color: const Color(0xFF1976D2),
        unlocked: _videosWatched >= 5,
      ),
      _Badge(
        icon: Icons.stars_rounded,
        title: 'Almost Done',
        subtitle: 'Watch 8 videos',
        color: const Color(0xFF7B1FA2),
        unlocked: _videosWatched >= 8,
      ),
      _Badge(
        icon: Icons.workspace_premium_rounded,
        title: 'Master',
        subtitle: 'Watch 10 videos',
        color: const Color(0xFFE65100),
        unlocked: _videosWatched >= 10,
      ),
      _Badge(
        icon: Icons.book_rounded,
        title: 'Journal Starter',
        subtitle: 'Write 1 entry',
        color: const Color(0xFF00897B),
        unlocked: _journalCount >= 1,
      ),
      _Badge(
        icon: Icons.edit_note_rounded,
        title: 'Reflection Pro',
        subtitle: 'Write 5 entries',
        color: const Color(0xFF5E35B1),
        unlocked: _journalCount >= 5,
      ),
      _Badge(
        icon: Icons.calendar_today_rounded,
        title: 'Daily Writer',
        subtitle: '3-day streak',
        color: const Color(0xFFF57C00),
        unlocked: _journalStreak >= 3,
      ),
    ];
  }

  Widget _buildBadge(_Badge badge) {
    final Color unlockColor = badge.unlocked ? badge.color : Colors.grey[400]!;

    return SizedBox(
      width: 96,
      child: Column(
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: badge.unlocked
                  ? badge.color.withValues(alpha: 0.12)
                  : Colors.grey.withValues(alpha: 0.1),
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
