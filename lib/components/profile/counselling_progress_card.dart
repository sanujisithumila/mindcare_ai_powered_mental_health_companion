import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:mindcare_ai_powered_mental_health_companion/l10n/app_localizations.dart';
import '../../services/booking_service.dart';
import '../../screens/booking/counselling_progress_screen.dart';
import '../../utils/localized_entities.dart';

/// Counselling Progress card shown on the Profile screen.
/// Tapping "View Full Report" opens CounsellingProgressScreen.
class CounsellingProgressCard extends StatefulWidget {
  final Color calmPurple;
  final Color accentGreen;

  const CounsellingProgressCard({
    super.key,
    required this.calmPurple,
    required this.accentGreen,
  });

  @override
  State<CounsellingProgressCard> createState() =>
      _CounsellingProgressCardState();
}

class _CounsellingProgressCardState extends State<CounsellingProgressCard> {
  static const Color _navy = Color(0xFF0E365E);
  static const Color _teal = Color(0xFF00BFA5);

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

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: _teal.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.trending_up_rounded,
                          color: _teal,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l.counsellingProgress,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: widget.calmPurple,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CounsellingProgressScreen(),
                    ),
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: _teal.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      l.fullReport,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _teal,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          if (_loading)
            const Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                children: [
                  // Stats row
                  Row(
                    children: [
                      _StatBox(
                        value: '${_stats['completed'] ?? 0}',
                        label: l.completed,
                        color: _teal,
                        icon: Icons.check_circle_outline_rounded,
                      ),
                      const SizedBox(width: 10),
                      _StatBox(
                        value: '${_stats['upcoming'] ?? 0}',
                        label: l.upcomingTab,
                        color: const Color(0xFF1976D2),
                        icon: Icons.event_outlined,
                      ),
                      const SizedBox(width: 10),
                      _StatBox(
                        value: '${_stats['cancelled'] ?? 0}',
                        label: l.cancelledTab,
                        color: const Color(0xFFFF5A5F),
                        icon: Icons.cancel_outlined,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Total spent row
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0F4F8),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.account_balance_wallet_outlined,
                          size: 16,
                          color: _navy,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l.totalInvestedInWellbeing,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[600],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'LKR ${(_stats['totalSpent'] as double? ?? 0).toInt()}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: _navy,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Recent sessions mini-timeline
                  if ((_stats['recentSessions'] as List?)?.isNotEmpty ==
                      true) ...[
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        l.recentSessions,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _navy,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    ...[
                      for (final s in (_stats['recentSessions'] as List).take(
                        3,
                      ))
                        _MiniSessionRow(session: s as Map<String, dynamic>),
                    ],
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  final IconData icon;

  const _StatBox({
    required this.value,
    required this.label,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: lang == 'en' ? 10 : 9,
                color: Colors.grey[600],
                height: 1.1,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniSessionRow extends StatelessWidget {
  final Map<String, dynamic> session;
  const _MiniSessionRow({required this.session});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final status = (session['status'] as String?) ?? 'confirmed';
    final rawName = (session['counselorName'] as String?) ?? 'Counselor';
    final name = _localizedCounselorName(context, rawName);
    final rawDate = session['sessionDate'];
    final date = rawDate is Timestamp
        ? rawDate.toDate()
        : rawDate is DateTime
        ? rawDate
        : null;
    final dateText = date == null
        ? ''
        : DateFormat(
            'MMM d',
            Localizations.localeOf(context).toLanguageTag(),
          ).format(date);
    Color dot;
    switch (status) {
      case 'completed':
        dot = const Color(0xFF00BFA5);
        break;
      case 'confirmed':
        dot = const Color(0xFF1976D2);
        break;
      default:
        dot = Colors.grey;
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF0E365E),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                if (dateText.isNotEmpty)
                  Text(
                    dateText,
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                  ),
              ],
            ),
          ),
          Text(
            status == 'completed'
                ? l.doneLabel
                : status == 'confirmed'
                ? l.upcomingTab
                : l.cancelledTab,
            style: TextStyle(fontSize: 11, color: dot),
          ),
        ],
      ),
    );
  }
}

String _localizedCounselorName(BuildContext context, String name) {
  return localizePersonName(context, name);
}
