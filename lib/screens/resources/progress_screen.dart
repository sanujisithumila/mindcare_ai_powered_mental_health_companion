import 'package:flutter/material.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/video_service.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  static const Color _primaryBlue = Color(0xFF1F6E5A);
  static const Color _accentGreen = Color(0xFF4DAA8A);

  Map<String, dynamic> _stats = {};
  bool _isLoading = true;

  List<_Milestone> _milestones() => [
    _Milestone(
      _t('First Step', 'පළමු පියවර', 'முதல் படி'),
      1,
      Icons.emoji_events_rounded,
      const Color(0xFF00BFA5),
    ),
    _Milestone(
      _t('Getting Started', 'ආරම්භය', 'தொடக்கம்'),
      3,
      Icons.local_fire_department_rounded,
      const Color(0xFF26A69A),
    ),
    _Milestone(
      _t('Halfway There', 'අඩක් සම්පූර්ණයි', 'அரைநிலை முடிந்தது'),
      5,
      Icons.military_tech_rounded,
      const Color(0xFF1976D2),
    ),
    _Milestone(
      _t('Almost Done', 'ආසන්නව සම්පූර්ණයි', 'கிட்டத்தட்ட முடிந்தது'),
      8,
      Icons.stars_rounded,
      const Color(0xFF7B1FA2),
    ),
    _Milestone(
      _t('Master', 'ප්‍රවීණ', 'மாஸ்டர்'),
      10,
      Icons.workspace_premium_rounded,
      const Color(0xFFE65100),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  String _t(String en, String si, String ta) {
    final code = Localizations.localeOf(context).languageCode;
    if (code == 'si') return si;
    if (code == 'ta') return ta;
    return en;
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
      backgroundColor: const Color(0xFFFFFCF5),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [_primaryBlue, Color(0xFF4A90E2)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(22)),
          ),
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(22)),
        ),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _t('Your Progress', 'ඔබගේ ප්‍රගතිය', 'உங்கள் முன்னேற்றம்'),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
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
        Text(
          _t('Your Statistics', 'ඔබගේ සංඛ්‍යාත', 'உங்கள் புள்ளிவிவரங்கள்'),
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
              _t('Total Plays', 'මුළු වාදන', 'மொத்த இயக்கங்கள்'),
              '${_stats['totalWatchCount'] ?? 0}',
              Icons.play_circle_outline,
              const Color(0xFF4A90E2),
            ),
            const SizedBox(width: 12),
            _buildStatCard(
              _t('Completed', 'සම්පූර්ණයි', 'முடிந்தது'),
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
              _t('In Progress', 'දැනට සිදුවෙයි', 'நடைபெறுகிறது'),
              '${_stats['inProgressVideos'] ?? 0}',
              Icons.pending_actions_rounded,
              const Color(0xFF26A69A),
            ),
            const SizedBox(width: 12),
            _buildStatCard(
              _t('Watch Time', 'නැරඹූ කාලය', 'பார்வை நேரம்'),
              '${_stats['totalWatchTimeMinutes'] ?? 0} ${_t('min', 'මිනි', 'நிமி')}',
              Icons.timer_outlined,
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
      title = _t(
        'Start your journey!',
        'ඔබගේ ගමන ආරම්භ කරන්න!',
        'உங்கள் பயணத்தை தொடங்குங்கள்!',
      );
      subtitle = _t(
        'Watch your first video to begin your wellness path.',
        'ඔබගේ සුවය ගමන ආරම්භ කිරීමට පළමු වීඩියෝව නරඹන්න.',
        'உங்கள் நலப்பயணத்தை தொடங்க முதல் வீடியோவை பார்க்கவும்.',
      );
    } else if (watched < 3) {
      title = _t('Great start!', 'හොඳ ආරම්භයක්!', 'சிறந்த தொடக்கம்!');
      subtitle = _t(
        'Keep going - you are building a healthy habit!',
        'දිගටම කරගෙන යන්න - ඔබ සෞඛ්‍ය සම්පන්න පුරුද්දක් ගොඩනගනවා!',
        'தொடருங்கள் - நீங்கள் நல்ல பழக்கத்தை உருவாக்குகிறீர்கள்!',
      );
    } else if (watched < 8) {
      title = _t(
        'You are on a roll!',
        'ඔබ හොඳ ගමනක!',
        'நீங்கள் சிறப்பாக செல்கிறீர்கள்!',
      );
      subtitle = _t(
        'Watch more videos to unlock the next milestone.',
        'ඊළඟ සන්ධිස්ථානය අගුලු ඇරීමට තවත් වීඩියෝ නරඹන්න.',
        'அடுத்த இலக்கை திறக்க மேலும் வீடியோக்களை பார்க்கவும்.',
      );
    } else {
      title = _t(
        'Outstanding progress!',
        'විශිෂ්ට ප්‍රගතියක්!',
        'அற்புதமான முன்னேற்றம்!',
      );
      subtitle = _t(
        'You are a true MindCare wellness champion!',
        'ඔබ සැබෑ MindCare සුවතා වීරයෙක්!',
        'நீங்கள் உண்மையான MindCare நல சாம்பியன்!',
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_primaryBlue, Color(0xFF4A90E2)],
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
        Text(
          _t('Milestones', 'සන්ධිස්ථාන', 'இலக்குகள்'),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: _primaryBlue,
          ),
        ),
        const SizedBox(height: 14),
        ..._milestones().asMap().entries.map((entry) {
          final idx = entry.key;
          final m = entry.value;
          final isUnlocked = watched >= m.required;
          final isNext =
              !isUnlocked &&
              (idx == 0 || watched >= _milestones()[idx - 1].required);
          return _buildMilestoneRow(
            m,
            isUnlocked,
            isNext,
            watched,
            idx == _milestones().length - 1,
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
              ? Border.all(
                  color: milestone.color.withValues(alpha: 0.4),
                  width: 1.5,
                )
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
                            _t('Unlocked', 'අගුලු ඇරී ඇත', 'திறக்கப்பட்டது'),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: milestone.color,
                            ),
                          ),
                        )
                      else
                        Text(
                          '${milestone.required} ${_t('videos', 'වීඩියෝ', 'வீடியோக்கள்')}',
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
                          ? '$watched/${milestone.required} ${_t('videos watched', 'වීඩියෝ නැරඹූවා', 'வீடியோக்கள் பார்க்கப்பட்டது')}'
                          : _t(
                              'Complete previous milestone first',
                              'පළමුව පෙර සන්ධිස්ථානය සම්පූර්ණ කරන්න',
                              'முதலில் முந்தைய இலக்கை முடிக்கவும்',
                            ),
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
