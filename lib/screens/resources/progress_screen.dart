import 'package:flutter/material.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/video_service.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  static const Color _primaryBlue = Color(0xFF0E365E);
  static const Color _accentGreen = Color(0xFF00BFA5);
  static const Color _midBlue = Color(0xFF0D4F6B);

  Map<String, dynamic> _stats = {};
  bool _isLoading = true;

  /// Milestone definitions: (label, requiredCount, icon)
  static const List<_Milestone> _milestones = [
    _Milestone('First Step', 1, Icons.emoji_events_rounded, Color(0xFF00BFA5)),
    _Milestone(
      'Getting Started',
      3,
      Icons.local_fire_department_rounded,
      Color(0xFF26A69A),
    ),
    _Milestone(
      'Halfway There',
      5,
      Icons.military_tech_rounded,
      Color(0xFF1976D2),
    ),
    _Milestone('Almost Done', 8, Icons.stars_rounded, Color(0xFF7B1FA2)),
    _Milestone(
      'Master',
      10,
      Icons.workspace_premium_rounded,
      Color(0xFFE65100),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final stats = await VideoService().getWatchStats();
    if (mounted) {
      setState(() {
        _stats = stats;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final int watched = _stats['totalVideosWatched'] ?? 0;

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      appBar: AppBar(
        backgroundColor: _primaryBlue,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Your Progress',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: _accentGreen))
          : RefreshIndicator(
              onRefresh: _loadData,
              color: _accentGreen,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildStatsCards(),
                    const SizedBox(height: 24),
                    _buildJourneyBanner(watched),
                    const SizedBox(height: 24),
                    _buildMilestonesSection(watched),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
    );
  }

  // ──────────────────────────────────────────────────────────────────────────
  // Stats Cards (2 × 2)
  // ──────────────────────────────────────────────────────────────────────────
  Widget _buildStatsCards() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Your Statistics',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: _primaryBlue,
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            _buildStatCard(
              'Videos Watched',
              '${_stats['totalVideosWatched'] ?? 0}',
              Icons.play_circle_outline,
              const Color(0xFF4A90E2),
            ),
            const SizedBox(width: 12),
            _buildStatCard(
              'Completed',
              '${_stats['totalCompleted'] ?? 0}',
              Icons.check_circle_outline,
              _accentGreen,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _buildStatCard(
              'Watch Time',
              '${_stats['totalWatchTimeMinutes'] ?? 0} min',
              Icons.timer_outlined,
              const Color(0xFF26A69A),
            ),
            const SizedBox(width: 12),
            _buildStatCard(
              'Completion Rate',
              '${_stats['completionRate'] ?? 0}%',
              Icons.trending_up,
              const Color(0xFFFF6B6B),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.12),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(fontSize: 11, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────────────────────────────────
  // Journey Banner
  // ──────────────────────────────────────────────────────────────────────────
  Widget _buildJourneyBanner(int watched) {
    final String title;
    final String subtitle;

    if (watched == 0) {
      title = '🔥 Start your journey!';
      subtitle = 'Watch your first video to begin your wellness path.';
    } else if (watched < 3) {
      title = '💪 Great start!';
      subtitle = 'Keep going — you\'re building a healthy habit!';
    } else if (watched < 8) {
      title = '🚀 You\'re on a roll!';
      subtitle = 'Watch more videos to unlock the next milestone.';
    } else {
      title = '🏆 Outstanding progress!';
      subtitle = 'You\'re a true MindCare wellness champion!';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_primaryBlue, _midBlue, Color(0xFF00897B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: _primaryBlue.withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withValues(alpha: 0.88),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.local_fire_department_rounded,
              color: Colors.white,
              size: 30,
            ),
          ),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────────────────────────────────────
  // Milestones
  // ──────────────────────────────────────────────────────────────────────────
  Widget _buildMilestonesSection(int watched) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Milestones',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: _primaryBlue,
          ),
        ),
        const SizedBox(height: 14),
        ..._milestones.asMap().entries.map((entry) {
          final idx = entry.key;
          final m = entry.value;
          final isUnlocked = watched >= m.required;
          final isNext =
              !isUnlocked &&
              (idx == 0 || watched >= _milestones[idx - 1].required);
          return _buildMilestoneRow(
            m,
            isUnlocked,
            isNext,
            watched,
            idx == _milestones.length - 1,
          );
        }),
      ],
    );
  }

  Widget _buildMilestoneRow(
    _Milestone milestone,
    bool isUnlocked,
    bool isNext,
    int watched,
    bool isLast,
  ) {
    final progress = isUnlocked
        ? 1.0
        : isNext
        ? (watched / milestone.required).clamp(0.0, 1.0)
        : 0.0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
          border: isUnlocked
              ? Border.all(color: milestone.color.withValues(alpha: 0.4), width: 1.5)
              : isNext
              ? Border.all(color: _accentGreen.withValues(alpha: 0.3))
              : Border.all(color: Colors.grey.withValues(alpha: 0.15)),
        ),
        child: Row(
          children: [
            // Icon badge
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: isUnlocked
                    ? milestone.color.withValues(alpha: 0.14)
                    : Colors.grey.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: isUnlocked
                    ? Icon(milestone.icon, color: milestone.color, size: 28)
                    : Icon(
                        Icons.lock_outline_rounded,
                        color: Colors.grey[400],
                        size: 26,
                      ),
              ),
            ),
            const SizedBox(width: 14),
            // Text + progress
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        milestone.label,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isUnlocked ? _primaryBlue : Colors.grey[600],
                        ),
                      ),
                      if (isUnlocked)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: milestone.color.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Unlocked',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: milestone.color,
                            ),
                          ),
                        )
                      else
                        Text(
                          '${milestone.required} videos',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[500],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      backgroundColor: Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isUnlocked ? milestone.color : _accentGreen,
                      ),
                    ),
                  ),
                  if (!isUnlocked) ...[
                    const SizedBox(height: 4),
                    Text(
                      isNext
                          ? '$watched/${milestone.required} videos watched'
                          : 'Complete previous milestone first',
                      style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────
// Data class
// ──────────────────────────────────────────────────────────────────────────
class _Milestone {
  final String label;
  final int required;
  final IconData icon;
  final Color color;
  const _Milestone(this.label, this.required, this.icon, this.color);
}
