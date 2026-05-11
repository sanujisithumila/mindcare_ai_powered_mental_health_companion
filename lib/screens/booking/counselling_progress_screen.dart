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
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:open_filex/open_filex.dart';
import '../../services/booking_service.dart';
import '../../utils/localized_entities.dart';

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
  static const Color _sky = Color(0xFF4DD0E1);

  Map<String, dynamic> _stats = {};
  bool _loading = true;

  String _t(String en, String si, String ta) {
    final code = Localizations.localeOf(context).languageCode;
    if (code == 'si') return si;
    if (code == 'ta') return ta;
    return en;
  }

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
      final reportLines = _buildReportLines(bookings, now);

      Directory dir;
      final downloadsDir = await getDownloadsDirectory();
      if (downloadsDir != null) {
        dir = downloadsDir;
      } else if (Platform.isAndroid) {
        dir = Directory('/storage/emulated/0/Download');
      } else {
        dir = await getApplicationDocumentsDirectory();
      }
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      final filename =
          'mindcare_counselling_report_${DateFormat('yyyyMMdd_HHmm').format(now)}.pdf';
      final file = File('${dir.path}/$filename');

      final doc = pw.Document();
      doc.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          build: (_) => [
            pw.Text(
              'MindCare Counselling Progress Report',
              style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 8),
            pw.Text('Generated: ${DateFormat('yyyy-MM-dd HH:mm').format(now)}'),
            pw.SizedBox(height: 16),
            ...reportLines.map(
              (line) => pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 6),
                child: pw.Text(line, style: const pw.TextStyle(fontSize: 11)),
              ),
            ),
          ],
        ),
      );

      await file.writeAsBytes(await doc.save());

      if (!mounted) return;
      await showModalBottomSheet<void>(
        context: context,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
        ),
        builder: (sheetCtx) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _t(
                    'Report Ready',
                    'වාර්තාව සූදානම්',
                    'அறிக்கை தயாராக உள்ளது',
                  ),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: _navy,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  file.path,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          final opened = await _openPdfFile(file.path);
                          if (opened && mounted) {
                            Navigator.pop(sheetCtx);
                          }
                        },
                        child: Text(
                          _t('Open PDF', 'PDF විවෘත කරන්න', 'PDF-ஐ திற'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(sheetCtx),
                        child: Text(_t('Done', 'හරි', 'முடிந்தது')),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _t(
              'Could not download report: $e',
              'වාර්තාව බාගත කළ නොහැක: $e',
              'அறிக்கையை பதிவிறக்க முடியவில்லை: $e',
            ),
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Future<bool> _openPdfFile(String path) async {
    try {
      final result = await OpenFilex.open(path);
      if (result.type == ResultType.done) return true;
      if (!mounted) return false;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _t(
              'Could not open PDF. Please install a PDF viewer app.',
              'PDF විවෘත කළ නොහැක. කරුණාකර PDF viewer app එකක් ස්ථාපනය කරන්න.',
              'PDF-ஐ திறக்க முடியவில்லை. தயவுசெய்து PDF viewer app-ஐ நிறுவவும்.',
            ),
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
      return false;
    } catch (_) {
      if (!mounted) return false;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _t(
              'Could not open PDF file.',
              'PDF ගොනුව විවෘත කළ නොහැක.',
              'PDF கோப்பைத் திறக்க முடியவில்லை.',
            ),
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
      return false;
    }
  }

  List<String> _buildReportLines(
    List<Map<String, dynamic>> bookings,
    DateTime now,
  ) {
    final total = (_stats['totalSessions'] as int?) ?? 0;
    final completed = (_stats['completed'] as int?) ?? 0;
    final upcoming = (_stats['upcoming'] as int?) ?? 0;
    final cancelled = (_stats['cancelled'] as int?) ?? 0;
    final spent = (_stats['totalSpent'] as double?) ?? 0;

    final lines = <String>[
      'Summary',
      '-------',
      'Total Sessions: $total',
      'Completed: $completed',
      'Upcoming: $upcoming',
      'Cancelled: $cancelled',
      'Total Invested: LKR ${spent.toInt()}',
      '',
      'Counselor-wise Session Analysis',
      '-----------------------------',
    ];

    if (bookings.isEmpty) {
      lines.add('No sessions found.');
    } else {
      DateTime parseDate(dynamic rawDate) {
        if (rawDate is Timestamp) return rawDate.toDate();
        if (rawDate is DateTime) return rawDate;
        return DateTime.now();
      }

      final grouped = <String, List<Map<String, dynamic>>>{};
      for (final booking in bookings) {
        final counselor = localizePersonName(
          context,
          (booking['counselorName'] as String?) ?? 'Counselor',
        );
        grouped
            .putIfAbsent(counselor, () => <Map<String, dynamic>>[])
            .add(booking);
      }

      final counselorNames = grouped.keys.toList()..sort();
      final counselorTotals = <String, int>{};

      for (final counselor in counselorNames) {
        final counselorBookings = grouped[counselor]!
          ..sort((a, b) {
            return parseDate(
              a['sessionDate'],
            ).compareTo(parseDate(b['sessionDate']));
          });

        final totalForCounselor = counselorBookings.length;
        final completedForCounselor = counselorBookings
            .where(
              (b) =>
                  ((b['status'] as String?) ?? '').toLowerCase() == 'completed',
            )
            .length;
        final confirmedForCounselor = counselorBookings
            .where(
              (b) =>
                  ((b['status'] as String?) ?? '').toLowerCase() == 'confirmed',
            )
            .length;
        final cancelledForCounselor = counselorBookings
            .where(
              (b) =>
                  ((b['status'] as String?) ?? '').toLowerCase() == 'cancelled',
            )
            .length;

        counselorTotals[counselor] = totalForCounselor;

        final ratings = counselorBookings
            .map((b) => b['rating'])
            .where((r) => r is num)
            .cast<num>()
            .toList();
        final avgRating = ratings.isEmpty
            ? null
            : ratings.fold<double>(0, (sum, r) => sum + r.toDouble()) /
                  ratings.length;

        final firstSpec = counselorBookings
            .map(
              (booking) => localizeCounselorSpecialization(
                context,
                (booking['counselorSpecialisation'] as String?) ??
                    (booking['counselorSpecialization'] as String?) ??
                    'N/A',
              ),
            )
            .firstWhere(
              (value) => value.trim().isNotEmpty,
              orElse: () => 'N/A',
            );

        lines.add('Counselor: $counselor');
        lines.add('Specialization: $firstSpec');
        lines.add('Total Sessions: $totalForCounselor');
        lines.add('Completed: $completedForCounselor');
        lines.add('Confirmed: $confirmedForCounselor');
        lines.add('Cancelled: $cancelledForCounselor');
        lines.add(
          'Average Rating: ${avgRating == null ? '-' : avgRating.toStringAsFixed(1)}/5',
        );
        lines.add('Sessions:');

        for (final booking in counselorBookings) {
          final date = parseDate(booking['sessionDate']);
          final status = ((booking['status'] as String?) ?? 'unknown')
              .toUpperCase();
          final time = (booking['sessionTime'] as String?) ?? '-';
          final rating = booking['rating'];
          final review =
              (booking['reviews'] as String?) ??
              (booking['review'] as String?) ??
              '';

          lines.add(
            '- ${DateFormat('yyyy-MM-dd').format(date)} at $time | $status',
          );
          lines.add('  Rating: ${rating == null ? '' : '$rating/5'}');
          lines.add('  Review: ${review.trim()}');
        }

        lines.add('');
      }

      final preferredCounselor = counselorTotals.entries.isEmpty
          ? null
          : (counselorTotals.entries.toList()
                  ..sort((a, b) => b.value.compareTo(a.value)))
                .first;

      lines.add('Counselor Selection Summary');
      lines.add('--------------------------');
      lines.add(
        preferredCounselor == null
            ? 'Most selected counselor: -'
            : 'Most selected counselor: ${preferredCounselor.key} (${preferredCounselor.value} sessions)',
      );
      lines.add('Active upcoming sessions: $upcoming');
      lines.add('Completed sessions so far: $completed');
      lines.add('');
      lines.add('Future Plan');
      lines.add('-----------');
      if (upcoming > 0) {
        lines.add(
          '- You already have $upcoming upcoming session${upcoming == 1 ? '' : 's'}. Keep the same pace and continue tracking your progress.',
        );
      } else {
        lines.add(
          '- Consider booking your next follow-up session to maintain therapy continuity.',
        );
      }
      if (cancelled > 0) {
        lines.add(
          '- You have $cancelled cancelled session${cancelled == 1 ? '' : 's'}. Try rescheduling missed sessions to improve consistency.',
        );
      }
      if (completed > 0) {
        lines.add(
          '- Continue sharing ratings and reviews after sessions for more personalized recommendations.',
        );
      }
    }
    lines.add('End of report.');
    return lines;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFCF5),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [_teal, _midBlue, _sky],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
            size: 18,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _t('Counselling Progress', 'උපදේශන ප්‍රගතිය', 'ஆலோசனை முன்னேற்றம்'),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 17,
          ),
        ),
        actions: [
          IconButton(
            tooltip: _t(
              'Download report',
              'වාර්තාව බාගන්න',
              'அறிக்கையை பதிவிறக்கு',
            ),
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
      message = _t(
        'Your counselling journey starts here!',
        'ඔබගේ උපදේශන ගමන මෙතැනින් ආරම්භ වේ!',
        'உங்கள் ஆலோசனை பயணம் இங்கே தொடங்குகிறது!',
      );
    } else if (completed < 3) {
      message = _t(
        'Great start! Keep going on your wellness journey.',
        'හොඳ ආරම්භයක්! ඔබගේ සුවතා ගමන දිගටම ගෙනයන්න.',
        'சிறந்த தொடக்கம்! உங்கள் நலப்பயணத்தை தொடருங்கள்.',
      );
    } else if (completed < 7) {
      message = _t(
        'You\'re making steady progress. Keep it up!',
        'ඔබ ස්ථාවර ප්‍රගතියක් දක්වයි. දිගටම කරගෙන යන්න!',
        'நீங்கள் நிலையான முன்னேற்றம் காண்கிறீர்கள். தொடருங்கள்!',
      );
    } else {
      message = _t(
        'Remarkable commitment to your mental wellbeing!',
        'ඔබගේ මානසික සුවතාවයට විශිෂ්ට කැපවීමක්!',
        'உங்கள் மனநலத்திற்கு சிறப்பான அர்ப்பணிப்பு!',
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0FA3B1), Color(0xFF4D9078), Color(0xFF2C7FB8)],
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
                    fontSize: 20,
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
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              completed > 0
                  ? Icons.emoji_events_rounded
                  : Icons.trending_up_rounded,
              color: Colors.white,
              size: 26,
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _t('Your Statistics', 'ඔබගේ සංඛ්‍යාලේඛන', 'உங்கள் புள்ளிவிவரங்கள்'),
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
              label: _t('Total Sessions', 'මුළු සැසි', 'மொத்த அமர்வுகள்'),
              value: '$total',
              icon: Icons.calendar_month_rounded,
              color: _navy,
            ),
            const SizedBox(width: 12),
            _StatCard(
              label: _t('Completed', 'සම්පූර්ණ කළ', 'முடிந்தது'),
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
              label: _t('Upcoming', 'එන්න ඇති', 'வரவிருக்கும்'),
              value: '$upcoming',
              icon: Icons.event_rounded,
              color: const Color(0xFF1976D2),
            ),
            const SizedBox(width: 12),
            _StatCard(
              label: _t('Cancelled', 'අවලංගු කළ', 'ரத்து செய்யப்பட்டது'),
              value: '$cancelled',
              icon: Icons.cancel_rounded,
              color: const Color(0xFFE53935),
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
            children: [
              Expanded(
                child: Row(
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
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _t(
                              'Invested in Wellbeing',
                              'සුවතාවයට ආයෝජනය',
                              'நலனில் முதலீடு',
                            ),
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'LKR ${totalSpent.toInt()}',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: _navy,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (cancelled > 0)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _t('Cancelled', 'අවලංගු කළ', 'ரத்து செய்யப்பட்டது'),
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
          Text(
            _t('Session Journey', 'සැසි ගමන', 'அமர்வு பயணம்'),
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
          Text(
            _t('Session Ratings', 'සැසි ඇගයීම්', 'அமர்வு மதிப்பீடுகள்'),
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
            final name = localizePersonName(
              context,
              (s['counselorName'] as String?) ?? 'Counselor',
            );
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
      if (sp != null && sp.isNotEmpty) {
        specs.add(localizeCounselorSpecialization(context, sp));
      }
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
              Text(
                _t('Insights', 'දැනුම්', 'நுண்ணறிவுகள்'),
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
            label: _t(
              'Completion Rate',
              'සම්පූර්ණතා අනුපාතය',
              'நிறைவு விகிதம்',
            ),
            value: '$completionRate%',
          ),
          if (specs.isNotEmpty)
            _InsightTile(
              icon: Icons.category_rounded,
              label: _t(
                'Topics Explored',
                'සාකච්ඡා කළ මාතෘකා',
                'ஆராய்ந்த தலைப்புகள்',
              ),
              value: specs.join(', '),
            ),
          _InsightTile(
            icon: Icons.favorite_rounded,
            label: _t(
              'Wellbeing Commitment',
              'සුවතාවයට කැපවීම',
              'நலன் பற்றிய அர்ப்பணிப்பு',
            ),
            value: total > 0
                ? _t('Active', 'සක්‍රීය', 'செயலில்')
                : _t('Getting started', 'ආරම්භ වෙමින්', 'தொடங்குகிறது'),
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
    final name = localizePersonName(
      context,
      (session['counselorName'] as String?) ?? 'Counselor',
    );
    final spec = localizeCounselorSpecialization(
      context,
      (session['counselorSpecialisation'] as String?) ??
          (session['counselorSpecialization'] as String?) ??
          '',
    );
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
