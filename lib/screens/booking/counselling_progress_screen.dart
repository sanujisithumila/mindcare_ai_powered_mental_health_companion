// ============================================================================
// CounsellingProgressScreen
// Shows the user's counselling journey: stats, session timeline,
// ratings history, and insights.
// ============================================================================

import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import '../../services/booking_service.dart';

class CounsellingProgressScreen extends StatefulWidget {
  const CounsellingProgressScreen({super.key});

  @override
  State<CounsellingProgressScreen> createState() =>
      _CounsellingProgressScreenState();
}

class _CounsellingProgressScreenState extends State<CounsellingProgressScreen> {
  static const Color _navy = Color(0xFF0E365E);
  static const Color _teal = Color(0xFF00BFA5);
  static const Color _midBlue = Color(0xFF0D4F6B);

  Map<String, dynamic> _stats = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final stats = await BookingService().getCounsellingStats();
    if (mounted) {
      setState(() {
        _stats = stats;
        _loading = false;
      });
    }
  }

  Future<void> _downloadReport() async {
    try {
      final bookings = await BookingService().getUserBookings();
      final now = DateTime.now();
      final report = _buildReportContent(bookings, now);

      final dir = await getApplicationDocumentsDirectory();
      final filename =
          'mindcare_counselling_report_${DateFormat('yyyyMMdd_HHmm').format(now)}.txt';
      final file = File('${dir.path}/$filename');
      await file.writeAsString(report);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Report downloaded: ${file.path}'),
          backgroundColor: const Color(0xFF2E7D32),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not download report: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  String _buildReportContent(
    List<Map<String, dynamic>> bookings,
    DateTime now,
  ) {
    final total = (_stats['totalSessions'] as int?) ?? 0;
    final completed = (_stats['completed'] as int?) ?? 0;
    final upcoming = (_stats['upcoming'] as int?) ?? 0;
    final cancelled = (_stats['cancelled'] as int?) ?? 0;
    final avgRating = (_stats['avgRating'] as double?) ?? 0;
    final spent = (_stats['totalSpent'] as double?) ?? 0;

    final lines = <String>[
      'MindCare Counselling Progress Report',
      'Generated: ${DateFormat('yyyy-MM-dd HH:mm').format(now)}',
      '',
      'Summary',
      '-------',
      'Total Sessions: $total',
      'Completed: $completed',
      'Upcoming: $upcoming',
      'Cancelled: $cancelled',
      'Average Rating: ${avgRating > 0 ? avgRating.toStringAsFixed(1) : 'N/A'}',
      'Total Invested: LKR ${spent.toInt()}',
      '',
      'Session Details',
      '---------------',
    ];

    if (bookings.isEmpty) {
      lines.add('No sessions found.');
    } else {
      for (final booking in bookings) {
        final rawDate = booking['sessionDate'];
        DateTime date;
        if (rawDate is Timestamp) {
          date = rawDate.toDate();
        } else if (rawDate is DateTime) {
          date = rawDate;
        } else {
          date = DateTime.now();
        }

        final counselor = (booking['counselorName'] as String?) ?? 'Counselor';
        final specialization =
            (booking['counselorSpecialisation'] as String?) ??
            (booking['counselorSpecialization'] as String?) ??
            'N/A';
        final status = (booking['status'] as String?) ?? 'unknown';
        final time = (booking['sessionTime'] as String?) ?? 'N/A';
        final rating = booking['rating'];
        final review =
            (booking['reviews'] as String?) ??
            (booking['review'] as String?) ??
            '';

        lines.add(
          '- ${DateFormat('yyyy-MM-dd').format(date)} at $time | $counselor | $specialization | ${status.toUpperCase()}',
        );
        if (rating != null) {
          lines.add('  Rating: $rating/5');
        }
        if (review.trim().isNotEmpty) {
          lines.add('  Note: ${review.trim()}');
        }
      }
    }

    lines.add('');
    lines.add('End of report.');
    return lines.join('\n');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      appBar: AppBar(
        backgroundColor: _navy,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
            size: 18,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Counselling Progress',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 17,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Download report',
            onPressed: _loading ? null : _downloadReport,
            icon: const Icon(Icons.download_rounded, color: Colors.white),
          ),
        ],
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: _teal))
          : RefreshIndicator(
              onRefresh: _load,
              color: _teal,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeroBanner(),
                    const SizedBox(height: 20),
                    _buildStatsGrid(),
                    const SizedBox(height: 20),
                    _buildJourneyCard(),
                    const SizedBox(height: 20),
                    _buildRatingsSection(),
                    const SizedBox(height: 20),
                    _buildInsightsCard(),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
    );
  }

  // ── Hero Banner ────────────────────────────────────────────────────────────
  Widget _buildHeroBanner() {
    final completed = (_stats['completed'] as int?) ?? 0;
    String message;
    if (completed == 0) {
      message = 'Your counselling journey starts here!';
    } else if (completed < 3) {
      message = 'Great start! Keep going on your wellness journey.';
    } else if (completed < 7) {
      message = 'You\'re making steady progress. Keep it up!';
    } else {
      message = 'Remarkable commitment to your mental wellbeing!';
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_navy, _midBlue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$completed Session${completed != 1 ? 's' : ''} Completed',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  message,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                completed > 0 ? '🌟' : '🌱',
                style: const TextStyle(fontSize: 28),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Stats Grid ─────────────────────────────────────────────────────────────
  Widget _buildStatsGrid() {
    final total = (_stats['totalSessions'] as int?) ?? 0;
    final completed = (_stats['completed'] as int?) ?? 0;
    final upcoming = (_stats['upcoming'] as int?) ?? 0;
    final cancelled = (_stats['cancelled'] as int?) ?? 0;
    final totalSpent = (_stats['totalSpent'] as double?) ?? 0;
    final avgRating = (_stats['avgRating'] as double?) ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Your Statistics',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: _navy,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _StatCard(
              label: 'Total Sessions',
              value: '$total',
              icon: Icons.calendar_month_rounded,
              color: _navy,
            ),
            const SizedBox(width: 12),
            _StatCard(
              label: 'Completed',
              value: '$completed',
              icon: Icons.check_circle_rounded,
              color: _teal,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _StatCard(
              label: 'Upcoming',
              value: '$upcoming',
              icon: Icons.event_rounded,
              color: const Color(0xFF1976D2),
            ),
            const SizedBox(width: 12),
            _StatCard(
              label: 'Avg Rating',
              value: avgRating > 0 ? avgRating.toStringAsFixed(1) : '—',
              icon: Icons.star_rounded,
              color: const Color(0xFFFFB300),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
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
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _teal.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.account_balance_wallet_rounded,
                      color: _teal,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Invested in Wellbeing',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      Text(
                        'LKR ${totalSpent.toInt()}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: _navy,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (cancelled > 0)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'Cancelled',
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                    Text(
                      '$cancelled',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.redAccent,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Journey Timeline ───────────────────────────────────────────────────────
  Widget _buildJourneyCard() {
    final recent =
        (_stats['recentSessions'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    if (recent.isEmpty) return const SizedBox.shrink();

    return Container(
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
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Session Journey',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: _navy,
            ),
          ),
          const SizedBox(height: 16),
          ...List.generate(recent.length, (i) {
            final s = recent[i];
            final isLast = i == recent.length - 1;
            return _TimelineItem(session: s, isLast: isLast);
          }),
        ],
      ),
    );
  }

  // ── Ratings Section ────────────────────────────────────────────────────────
  Widget _buildRatingsSection() {
    final recent =
        (_stats['recentSessions'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    final rated = recent.where((s) => s['rated'] == true).toList();
    if (rated.isEmpty) return const SizedBox.shrink();

    return Container(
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
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Session Ratings',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: _navy,
            ),
          ),
          const SizedBox(height: 12),
          // Simple bar chart
          ...rated.map((s) {
            final rating = (s['rating'] as num?)?.toInt() ?? 0;
            final name = (s['counselorName'] as String?) ?? 'Counselor';
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Text(
                      name,
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  ...List.generate(
                    5,
                    (i) => Icon(
                      i < rating
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      size: 16,
                      color: i < rating
                          ? const Color(0xFFFFB300)
                          : const Color(0xFFE0E0E0),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '$rating/5',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _navy,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // ── Insights Card ──────────────────────────────────────────────────────────
  Widget _buildInsightsCard() {
    final recent =
        (_stats['recentSessions'] as List?)?.cast<Map<String, dynamic>>() ?? [];

    // Unique specializations attended
    final specs = <String>{};
    for (final s in recent) {
      final sp =
          (s['counselorSpecialisation'] as String?) ??
          (s['counselorSpecialization'] as String?);
      if (sp != null && sp.isNotEmpty) specs.add(sp);
    }

    final completed = (_stats['completed'] as int?) ?? 0;
    final total = (_stats['totalSessions'] as int?) ?? 0;
    final completionRate = total > 0 ? (completed / total * 100).round() : 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _teal.withValues(alpha: 0.08),
            _navy.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _teal.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.psychology_rounded, color: _teal, size: 20),
              const SizedBox(width: 8),
              const Text(
                'Insights',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: _navy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _InsightTile(
            icon: Icons.pie_chart_rounded,
            label: 'Completion Rate',
            value: '$completionRate%',
          ),
          if (specs.isNotEmpty)
            _InsightTile(
              icon: Icons.category_rounded,
              label: 'Topics Explored',
              value: specs.join(', '),
            ),
          _InsightTile(
            icon: Icons.favorite_rounded,
            label: 'Wellbeing Commitment',
            value: total > 0 ? 'Active' : 'Getting started',
          ),
        ],
      ),
    );
  }
}

// ── Supporting Widgets ─────────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(color: color.withValues(alpha: 0.15)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(fontSize: 11, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  final Map<String, dynamic> session;
  final bool isLast;

  const _TimelineItem({required this.session, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final status = (session['status'] as String?) ?? 'confirmed';
    final name = (session['counselorName'] as String?) ?? 'Counselor';
    final spec =
        (session['counselorSpecialisation'] as String?) ??
        (session['counselorSpecialization'] as String?) ??
        '';
    final time = (session['sessionTime'] as String?) ?? '';
    final raw = session['sessionDate'];
    DateTime date;
    if (raw is Timestamp) {
      date = raw.toDate();
    } else if (raw is DateTime) {
      date = raw;
    } else {
      date = DateTime.now();
    }
    final dateStr = DateFormat('MMM d, yyyy').format(date);

    Color dotColor;
    IconData dotIcon;
    switch (status) {
      case 'completed':
        dotColor = const Color(0xFF00BFA5);
        dotIcon = Icons.check_circle_rounded;
        break;
      case 'confirmed':
        dotColor = const Color(0xFF1976D2);
        dotIcon = Icons.schedule_rounded;
        break;
      default:
        dotColor = Colors.grey;
        dotIcon = Icons.cancel_outlined;
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline dot + line
          SizedBox(
            width: 32,
            child: Column(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: dotColor.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                    border: Border.all(color: dotColor, width: 1.5),
                  ),
                  child: Icon(dotIcon, size: 14, color: dotColor),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(width: 2, color: const Color(0xFFE0E0E0)),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Content
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFF),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: dotColor.withValues(alpha: 0.2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0E365E),
                      ),
                    ),
                    if (spec.isNotEmpty)
                      Text(
                        spec,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF00BFA5),
                        ),
                      ),
                    const SizedBox(height: 4),
                    Text(
                      '$dateStr  •  $time',
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                    // Rating if available
                    if (session['rated'] == true &&
                        session['rating'] != null) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: List.generate(
                          5,
                          (i) => Icon(
                            i < (session['rating'] as num).toInt()
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            size: 13,
                            color: i < (session['rating'] as num).toInt()
                                ? const Color(0xFFFFB300)
                                : const Color(0xFFE0E0E0),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InsightTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InsightTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(icon, size: 16, color: const Color(0xFF00BFA5)),
          const SizedBox(width: 10),
          Text(
            '$label: ',
            style: const TextStyle(fontSize: 13, color: Colors.grey),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF0E365E),
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
