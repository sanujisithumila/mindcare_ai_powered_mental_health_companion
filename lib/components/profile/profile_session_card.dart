import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../screens/booking/jitsi_call_screen.dart';
import '../../routes/routes.dart';
import '../../services/booking_service.dart';
import '../shared/rate_session_sheet.dart';

/// Sessions card with Upcoming / Completed / Cancelled tabs.
/// Uses Jitsi Meet for in-app video.
class SessionsCard extends StatefulWidget {
  final Color calmPurple;
  final Color accentGreen;
  final Color primaryBlue;
  final VoidCallback? onBookNew;

  const SessionsCard({
    super.key,
    required this.calmPurple,
    required this.accentGreen,
    required this.primaryBlue,
    this.onBookNew,
  });

  @override
  State<SessionsCard> createState() => _SessionsCardState();
}

class _SessionsCardState extends State<SessionsCard>
    with SingleTickerProviderStateMixin {
  static const Color _navy = Color(0xFF0E365E);
  static const Color _teal = Color(0xFF00BFA5);

  late TabController _tabController;
  Stream<List<Map<String, dynamic>>>? _stream;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      _stream = BookingService().bookingsStream();
    }
    // Refresh every 30 s so canJoinNow recalculates when session time arrives.
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _refreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          //  Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'My Sessions',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: widget.calmPurple,
                    fontSize: 16,
                  ),
                ),
                GestureDetector(
                  onTap: widget.onBookNew,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _teal.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '+ Book New',
                      style: TextStyle(
                        color: _teal,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          //  Tabs
          TabBar(
            controller: _tabController,
            labelColor: _navy,
            unselectedLabelColor: Colors.grey,
            indicatorColor: _teal,
            labelStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            tabs: const [
              Tab(text: 'Upcoming'),
              Tab(text: 'Completed'),
              Tab(text: 'Cancelled'),
            ],
          ),

          //  Tab content
          SizedBox(
            height: 320,
            child: _stream == null
                ? _emptyState('Sign in to view sessions')
                : StreamBuilder<List<Map<String, dynamic>>>(
                    stream: _stream,
                    builder: (ctx, snap) {
                      if (snap.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        );
                      }
                      final all = snap.data ?? [];
                      final now = DateTime.now();

                      // Auto-mark sessions as completed if > 90 min past
                      for (final b in all) {
                        if ((b['status'] as String?) == 'confirmed') {
                          final sessionDt = _parseSessionDateTime(
                            b['sessionDate'],
                            b['sessionTime'] as String? ?? '',
                          );
                          if (now.isAfter(
                            sessionDt.add(const Duration(minutes: 90)),
                          )) {
                            final id = (b['id'] as String?) ?? '';
                            if (id.isNotEmpty) {
                              BookingService().markCompleted(id);
                            }
                          }
                        }
                      }

                      final upcoming =
                          all.where((b) {
                            final status = (b['status'] as String?) ?? '';
                            if (status != 'confirmed') return false;
                            final sessionDt = _parseSessionDateTime(
                              b['sessionDate'],
                              b['sessionTime'] as String? ?? '',
                            );
                            final sessionEnds = sessionDt.add(
                              const Duration(minutes: 90),
                            );
                            return sessionEnds.isAfter(now);
                          }).toList()..sort((a, b) {
                            final aDt = _parseSessionDateTime(
                              a['sessionDate'],
                              a['sessionTime'] as String? ?? '',
                            );
                            final bDt = _parseSessionDateTime(
                              b['sessionDate'],
                              b['sessionTime'] as String? ?? '',
                            );
                            return aDt.compareTo(bDt);
                          });

                      final completed =
                          all.where((b) {
                            final status =
                                (b['status'] as String?) ?? 'confirmed';
                            if (status == 'completed') return true;
                            if (status != 'confirmed') return false;
                            final sessionDt = _parseSessionDateTime(
                              b['sessionDate'],
                              b['sessionTime'] as String? ?? '',
                            );
                            return now.isAfter(
                              sessionDt.add(const Duration(minutes: 90)),
                            );
                          }).toList()..sort((a, b) {
                            final aDt = _parseSessionDateTime(
                              a['sessionDate'],
                              a['sessionTime'] as String? ?? '',
                            );
                            final bDt = _parseSessionDateTime(
                              b['sessionDate'],
                              b['sessionTime'] as String? ?? '',
                            );
                            return bDt.compareTo(aDt);
                          });

                      final cancelled =
                          all
                              .where(
                                (b) => (b['status'] as String?) == 'cancelled',
                              )
                              .toList()
                            ..sort(
                              (a, b) => _toDate(
                                b['sessionDate'],
                              ).compareTo(_toDate(a['sessionDate'])),
                            );

                      return TabBarView(
                        controller: _tabController,
                        children: [
                          _buildList(upcoming, 'upcoming', context),
                          _buildList(completed, 'completed', context),
                          _buildList(cancelled, 'cancelled', context),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  /// Combines sessionDate Timestamp + sessionTime String (e.g. "10:30 AM")
  /// to get a proper DateTime for join-window checks.
  static DateTime _parseSessionDateTime(dynamic dateRaw, String timeStr) {
    DateTime date;
    if (dateRaw is Timestamp) {
      date = dateRaw.toDate();
    } else if (dateRaw is DateTime) {
      date = dateRaw;
    } else {
      date = DateTime.now();
    }
    try {
      final parsed = DateFormat('hh:mm a').parse(timeStr);
      return DateTime(
        date.year,
        date.month,
        date.day,
        parsed.hour,
        parsed.minute,
      );
    } catch (_) {
      return date;
    }
  }

  Widget _buildList(
    List<Map<String, dynamic>> sessions,
    String tabType,
    BuildContext ctx,
  ) {
    if (sessions.isEmpty) {
      return _emptyState(
        tabType == 'upcoming'
            ? 'No upcoming sessions'
            : tabType == 'completed'
            ? 'No completed sessions yet'
            : 'No cancelled sessions',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      itemCount: sessions.length,
      itemBuilder: (context, i) {
        final s = sessions[i];
        final now = DateTime.now();

        // Compute joinable window: 30 min before -> 90 min after session start.
        final sessionDt = _parseSessionDateTime(
          s['sessionDate'],
          s['sessionTime'] as String? ?? '',
        );
        final joinStart = sessionDt.subtract(const Duration(minutes: 30));
        final joinEnd = sessionDt.add(const Duration(minutes: 90));
        final canJoinNow =
            tabType == 'upcoming' &&
            now.isAfter(joinStart) &&
            now.isBefore(joinEnd);
        final sessionIsFuture = now.isBefore(joinEnd);
        final bookingId = (s['id'] as String?) ?? '';
        final existingRoom = (s['jitsiRoomId'] as String?) ?? '';
        final canCancel = tabType == 'upcoming' && sessionDt.isAfter(now);

        return _SessionTile(
          session: s,
          sessionDateTime: sessionDt,
          canJoinNow: canJoinNow,
          showJoinButton: tabType == 'upcoming' && sessionIsFuture,
          showCancelButton: canCancel,
          onRate: tabType == 'completed' && s['rated'] != true
              ? () => showRateSessionSheet(
                  context,
                  bookingId: s['id'] as String? ?? '',
                  counselorId: s['counselorId'] as String? ?? '',
                  counselorName: s['counselorName'] as String? ?? 'Counselor',
                )
              : null,
          onJoin: canJoinNow
              ? () async {
                  try {
                    var roomId = existingRoom;
                    if (roomId.isEmpty && bookingId.isNotEmpty) {
                      roomId = await BookingService().ensureJitsiRoomId(
                        bookingId: bookingId,
                      );
                    }
                    if (!ctx.mounted || roomId.isEmpty) return;
                    Navigator.push(
                      ctx,
                      MaterialPageRoute(
                        builder: (_) => JitsiCallScreen(
                          roomId: roomId,
                          counselorName:
                              (s['counselorName'] as String?) ?? 'Counselor',
                        ),
                      ),
                    );
                  } catch (e) {
                    if (!ctx.mounted) return;
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      SnackBar(
                        content: Text('Could not join session: $e'),
                        backgroundColor: Colors.redAccent,
                      ),
                    );
                  }
                }
              : null,
          onViewNotes: () async {
            if (bookingId.isEmpty) return;
            try {
              final notes = await BookingService().getProgressNotesForBooking(
                bookingId: bookingId,
              );
              if (!ctx.mounted) return;
              await showModalBottomSheet<void>(
                context: ctx,
                isScrollControlled: true,
                backgroundColor: Colors.white,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
                ),
                builder: (sheetCtx) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    child: SizedBox(
                      height: MediaQuery.of(sheetCtx).size.height * 0.55,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Session Notes',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0E365E),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Expanded(
                            child: notes.isEmpty
                                ? const Center(
                                    child: Text(
                                      'No notes available for this session yet.',
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 13,
                                      ),
                                    ),
                                  )
                                : ListView.separated(
                                    itemCount: notes.length,
                                    separatorBuilder: (_, __) =>
                                        const SizedBox(height: 8),
                                    itemBuilder: (_, idx) {
                                      final note = notes[idx];
                                      final text =
                                          (note['note'] as String?)?.trim() ??
                                          (note['text'] as String?)?.trim() ??
                                          '';
                                      final createdAt = note['createdAt'];
                                      final dt = createdAt is Timestamp
                                          ? createdAt.toDate()
                                          : null;
                                      return Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF4F8FC),
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                          border: Border.all(
                                            color: const Color(0xFFDDE7F1),
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              text.isEmpty
                                                  ? 'No note text available'
                                                  : text,
                                              style: const TextStyle(
                                                fontSize: 13,
                                                color: Color(0xFF0E365E),
                                              ),
                                            ),
                                            if (dt != null) ...[
                                              const SizedBox(height: 6),
                                              Text(
                                                DateFormat(
                                                  'MMM d, yyyy • hh:mm a',
                                                ).format(dt),
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  color: Colors.grey,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            } catch (_) {
              if (!ctx.mounted) return;
              ScaffoldMessenger.of(ctx).showSnackBar(
                const SnackBar(
                  content: Text('Could not load session notes right now.'),
                  backgroundColor: Colors.redAccent,
                ),
              );
            }
          },
          onMessageCounselor: () {
            Navigator.pushNamed(ctx, AppRoutes.chatbot);
          },
          onCancel: canCancel
              ? () async {
                  final ok = await showDialog<bool>(
                    context: ctx,
                    builder: (dCtx) => AlertDialog(
                      title: const Text('Cancel Session?'),
                      content: const Text(
                        'This will cancel your upcoming booking and free the slot.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(dCtx, false),
                          child: const Text('Keep'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(dCtx, true),
                          child: const Text('Cancel Session'),
                        ),
                      ],
                    ),
                  );
                  if (ok != true || bookingId.isEmpty) return;
                  await BookingService().cancelBooking(bookingId);
                  if (!ctx.mounted) return;
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(content: Text('Session cancelled.')),
                  );
                }
              : null,
        );
      },
    );
  }

  Widget _emptyState(String msg) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.event_available_rounded,
            size: 44,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 8),
          Text(msg, style: TextStyle(color: Colors.grey[500], fontSize: 13)),
          if (msg == 'No upcoming sessions') ...[
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: widget.onBookNew,
              style: ElevatedButton.styleFrom(
                backgroundColor: _teal,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                elevation: 0,
              ),
              child: const Text(
                'Book a Counselor',
                style: TextStyle(color: Colors.white, fontSize: 13),
              ),
            ),
          ],
        ],
      ),
    );
  }

  DateTime _toDate(dynamic v) {
    if (v is Timestamp) return v.toDate();
    if (v is DateTime) return v;
    return DateTime.now();
  }
}

//  Session tile

class _SessionTile extends StatelessWidget {
  final Map<String, dynamic> session;
  final VoidCallback? onJoin;
  final VoidCallback? onCancel;
  final VoidCallback? onRate;
  final VoidCallback? onViewNotes;
  final VoidCallback? onMessageCounselor;
  final bool canJoinNow;
  final bool showJoinButton;
  final bool showCancelButton;
  final DateTime sessionDateTime;

  const _SessionTile({
    required this.session,
    required this.sessionDateTime,
    this.canJoinNow = false,
    this.showJoinButton = false,
    this.onJoin,
    this.onCancel,
    this.onRate,
    this.onViewNotes,
    this.onMessageCounselor,
    this.showCancelButton = false,
  });

  static const Color _navy = Color(0xFF0E365E);

  @override
  Widget build(BuildContext context) {
    final name = (session['counselorName'] as String?) ?? 'Counselor';
    final spec =
        (session['counselorSpecialisation'] as String?) ??
        (session['counselorSpecialization'] as String?) ??
        '';
    final imageUrl = (session['counselorImageUrl'] as String?) ?? '';
    final time = (session['sessionTime'] as String?) ?? '';
    final status = (session['status'] as String?) ?? 'confirmed';
    final fee = session['fee'];

    DateTime date;
    final raw = session['sessionDate'];
    if (raw is Timestamp) {
      date = raw.toDate();
    } else if (raw is DateTime) {
      date = raw;
    } else {
      date = DateTime.now();
    }

    final dateStr = '${_month(date.month)} ${date.day}, ${date.year}';
    final initials = name
        .split(' ')
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0])
        .join();
    final Color statusBgColor;
    switch (status) {
      case 'completed':
        statusBgColor = const Color(0xFFE9F8EE);
        break;
      case 'cancelled':
        statusBgColor = const Color(0xFFFFECEC);
        break;
      default:
        statusBgColor = const Color(0xFFEFF6FF);
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: statusBgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFDDE6EF)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0E365E).withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Avatar
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  gradient: const LinearGradient(
                    colors: [_navy, Color(0xFF1A6891)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: imageUrl.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              _initialsWidget(initials),
                        ),
                      )
                    : _initialsWidget(initials),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: _navy,
                      ),
                    ),
                    if (spec.isNotEmpty)
                      Text(
                        spec,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: onViewNotes,
                            icon: const Icon(
                              Icons.note_alt_outlined,
                              size: 15,
                              color: Color(0xFF0E365E),
                            ),
                            label: const Text(
                              'View Notes',
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF0E365E),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFFD0DCEA)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: onMessageCounselor,
                            icon: const Icon(
                              Icons.chat_bubble_outline_rounded,
                              size: 15,
                              color: Colors.white,
                            ),
                            label: const Text(
                              'Message Counselor',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0E365E),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              elevation: 0,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              _StatusBadge(status: status),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.calendar_today_rounded,
                size: 13,
                color: Colors.grey,
              ),
              const SizedBox(width: 4),
              Text(
                dateStr,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(width: 12),
              const Icon(
                Icons.access_time_rounded,
                size: 13,
                color: Colors.grey,
              ),
              const SizedBox(width: 4),
              Text(
                time,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              if (fee != null) ...[
                const Spacer(),
                Text(
                  'LKR ${(fee as num).toInt()}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _navy,
                  ),
                ),
              ],
            ],
          ),
          // ── Existing rating display ────────────────────────────────────
          if (session['rated'] == true && session['rating'] != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                ...List.generate(
                  5,
                  (i) => Icon(
                    i < (session['rating'] as num).toInt()
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    color: const Color(0xFFFFB300),
                    size: 16,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    ((session['reviews'] as String?) ??
                                (session['review'] as String?) ??
                                '')
                            .isNotEmpty
                        ? '"${(session['reviews'] as String?) ?? (session['review'] as String?) ?? ''}"'
                        : 'Rated ${session['rating']} star(s)',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[500],
                      fontStyle: FontStyle.italic,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
          // ── Rate session button ────────────────────────────────────────
          if (onRate != null) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onRate,
                icon: const Icon(
                  Icons.star_outline_rounded,
                  size: 16,
                  color: Color(0xFFFFB300),
                ),
                label: const Text(
                  'Rate Session',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF0E365E),
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFDDE3ED)),
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
          // ── Join session button (time-based) ──────────────────────────────
          if (showJoinButton) ...[
            const SizedBox(height: 10),
            if (canJoinNow)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: onJoin,
                  icon: const Icon(
                    Icons.videocam_rounded,
                    color: Colors.white,
                    size: 16,
                  ),
                  label: const Text(
                    'Join Session Now',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00BFA5),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              )
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F4F8),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFDDE3ED)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      size: 14,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Join opens at ${DateFormat('hh:mm a').format(sessionDateTime.subtract(const Duration(minutes: 30)))}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
          ],
          if (showCancelButton && onCancel != null) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onCancel,
                icon: const Icon(
                  Icons.cancel_outlined,
                  size: 16,
                  color: Color(0xFFC62828),
                ),
                label: const Text(
                  'Cancel Session',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFC62828),
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFF0C2C2)),
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _initialsWidget(String text) => Center(
    child: Text(
      text,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    ),
  );

  String _month(int m) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[m - 1];
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    String label;

    switch (status) {
      case 'confirmed':
        bg = const Color(0xFFE8F5F3);
        fg = const Color(0xFF00695C);
        label = 'Upcoming';
        break;
      case 'completed':
        bg = const Color(0xFFE3F2FD);
        fg = const Color(0xFF1565C0);
        label = 'Completed';
        break;
      case 'cancelled':
        bg = const Color(0xFFFCE4EC);
        fg = const Color(0xFFC62828);
        label = 'Cancelled';
        break;
      default:
        bg = const Color(0xFFF5F5F5);
        fg = Colors.grey;
        label = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: fg),
      ),
    );
  }
}
