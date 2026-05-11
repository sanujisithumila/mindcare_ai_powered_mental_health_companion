import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mindcare_ai_powered_mental_health_companion/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../utils/localized_entities.dart';
import '../../screens/booking/jitsi_call_screen.dart';
import '../../screens/counsellor_chat_screen.dart';
import '../../services/booking_service.dart';
import '../shared/rate_session_sheet.dart';

/// Sessions card with Upcoming / Completed / Cancelled tabs.
/// Uses Jitsi Meet for in-app video.
class SessionsCard extends StatefulWidget {
  final Color calmPurple;
  final Color accentGreen;
  final Color primaryBlue;
  final VoidCallback? onBookNew;
  final String? initialTargetBookingId;

  const SessionsCard({
    super.key,
    required this.calmPurple,
    required this.accentGreen,
    required this.primaryBlue,
    this.onBookNew,
    this.initialTargetBookingId,
  });

  @override
  State<SessionsCard> createState() => _SessionsCardState();
}

class _SessionsCardState extends State<SessionsCard> {
  static const Color _teal = Color(0xFF00BFA5);
  static const Duration _sessionDuration = Duration(minutes: 15);

  Stream<List<Map<String, dynamic>>>? _stream;
  Timer? _refreshTimer;
  String? _pendingTargetBookingId;
  String? _activeHighlightBookingId;
  int _selectedTabIndex = 0;

  String _t(BuildContext context, String en, String si, String ta) {
    final code = Localizations.localeOf(context).languageCode;
    if (code == 'si') return si;
    if (code == 'ta') return ta;
    return en;
  }

  @override
  void initState() {
    super.initState();
    _pendingTargetBookingId = widget.initialTargetBookingId;
    _activeHighlightBookingId = widget.initialTargetBookingId;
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
    _refreshTimer?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant SessionsCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final incoming = widget.initialTargetBookingId;
    if (incoming != null && incoming.trim().isNotEmpty) {
      final normalized = incoming.trim();
      if (normalized != _pendingTargetBookingId) {
        _pendingTargetBookingId = normalized;
        _activeHighlightBookingId = normalized;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final lang = Localizations.localeOf(context).languageCode;
    final compact = lang != 'en';
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDDE6EF)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0E365E).withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SizedBox(
        height: 470,
        child: _stream == null
            ? _emptyState(l.signInToViewSessions)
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

                  // Auto-mark sessions as completed after the 15-minute session window.
                  for (final b in all) {
                    if ((b['status'] as String?) == 'confirmed') {
                      final sessionDt = _parseSessionDateTime(
                        b['sessionDate'],
                        b['sessionTime'] as String? ?? '',
                      );
                      if (now.isAfter(sessionDt.add(_sessionDuration))) {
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
                        final sessionEnds = sessionDt.add(_sessionDuration);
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
                        final status = (b['status'] as String?) ?? 'confirmed';
                        if (status == 'completed') return true;
                        if (status != 'confirmed') return false;
                        final sessionDt = _parseSessionDateTime(
                          b['sessionDate'],
                          b['sessionTime'] as String? ?? '',
                        );
                        return now.isAfter(sessionDt.add(_sessionDuration));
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
                          .where((b) => (b['status'] as String?) == 'cancelled')
                          .toList()
                        ..sort(
                          (a, b) => _toDate(
                            b['sessionDate'],
                          ).compareTo(_toDate(a['sessionDate'])),
                        );

                  final labels = <String>[
                    l.upcomingTab,
                    l.completed,
                    l.cancelledTab,
                  ];
                  final selectedSessions = _selectedTabIndex == 0
                      ? upcoming
                      : _selectedTabIndex == 1
                      ? completed
                      : cancelled;
                  final selectedType = _selectedTabIndex == 0
                      ? 'upcoming'
                      : _selectedTabIndex == 1
                      ? 'completed'
                      : 'cancelled';

                  return Column(
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'MY sessions',
                              style: TextStyle(
                                color: Color(0xFF0E365E),
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: widget.onBookNew,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: _teal.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '+ ${l.bookNew}',
                                style: TextStyle(
                                  color: _teal,
                                  fontSize: compact ? 11 : 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _buildTabSelector(labels),
                      const SizedBox(height: 8),
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(0, 4, 0, 12),
                          children: _buildSessionTiles(
                            selectedSessions,
                            selectedType,
                            context,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
      ),
    );
  }

  Widget _buildTabSelector(List<String> labels) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFDDE6EF)),
      ),
      child: Row(
        children: List.generate(labels.length, (index) {
          final selected = _selectedTabIndex == index;
          return Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => setState(() => _selectedTabIndex = index),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: selected
                      ? const Color(0xFFEAF8F6)
                      : Colors.transparent,
                  border: selected
                      ? Border.all(color: const Color(0xFFBFE9E2))
                      : null,
                ),
                child: Text(
                  labels[index],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: selected
                        ? const Color(0xFF00897B)
                        : const Color(0xFF607D8B),
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  List<Widget> _buildSessionTiles(
    List<Map<String, dynamic>> sessions,
    String tabType,
    BuildContext ctx,
  ) {
    final l = AppLocalizations.of(ctx)!;
    if (sessions.isEmpty) {
      final msg = tabType == 'upcoming'
          ? l.noUpcomingSessions
          : tabType == 'completed'
          ? l.noCompletedSessionsYet
          : l.noCancelledSessions;
      return [
        Container(
          margin: const EdgeInsets.only(bottom: 10),
          child: _emptyState(msg),
        ),
      ];
    }

    return List<Widget>.generate(sessions.length, (i) {
      final s = sessions[i];
      final now = DateTime.now();

      final sessionDt = _parseSessionDateTime(
        s['sessionDate'],
        s['sessionTime'] as String? ?? '',
      );
      final joinStart = sessionDt.subtract(const Duration(minutes: 30));
      final joinEnd = sessionDt.add(_sessionDuration);
      final canJoinNow =
          tabType == 'upcoming' &&
          now.isAfter(joinStart) &&
          now.isBefore(joinEnd);
      final sessionIsFuture = now.isBefore(joinEnd);
      final bookingId = (s['id'] as String?) ?? '';
      final existingRoom = (s['jitsiRoomId'] as String?) ?? '';
      final canCancel = tabType == 'upcoming' && sessionDt.isAfter(now);
      final chatIdRaw =
          (s['chatId'] as String?) ??
          (s['chatID'] as String?) ??
          (s['sessionChatId'] as String?) ??
          '';
      final chatId = chatIdRaw.trim().isNotEmpty
          ? chatIdRaw.trim()
          : bookingId.trim();
      final counsellorId = (s['counselorId'] as String?) ?? '';
      final counsellorName =
          (s['counselorName'] as String?) ??
          (s['counsellorName'] as String?) ??
          'Counsellor';

      return _SessionTile(
        session: s,
        sessionDateTime: sessionDt,
        isHighlighted: _activeHighlightBookingId == bookingId,
        canJoinNow: canJoinNow,
        showJoinButton: tabType == 'upcoming' && sessionIsFuture,
        showCancelButton: canCancel,
        showRescheduleButton: tabType == 'cancelled',
        onRate: tabType == 'completed' && s['rated'] != true
            ? () => showRateSessionSheet(
                ctx,
                bookingId: s['id'] as String? ?? '',
                counselorId: counsellorId,
                counselorName: counsellorName,
              )
            : null,
        onReschedule: tabType == 'cancelled'
            ? () => _rescheduleCancelledSession(ctx, s)
            : null,
        onViewNotes: tabType == 'completed'
            ? () async {
                if (bookingId.isEmpty) return;
                try {
                  final notes = await BookingService()
                      .getProgressNotesForBooking(bookingId: bookingId);
                  if (!ctx.mounted) return;
                  await showModalBottomSheet<void>(
                    context: ctx,
                    isScrollControlled: true,
                    backgroundColor: Colors.white,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(18),
                      ),
                    ),
                    builder: (sheetCtx) {
                      return Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                        child: SizedBox(
                          height: MediaQuery.of(sheetCtx).size.height * 0.55,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppLocalizations.of(sheetCtx)!.sessionNotes,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF0E365E),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Expanded(
                                child: notes.isEmpty
                                    ? Center(
                                        child: Text(
                                          AppLocalizations.of(
                                            sheetCtx,
                                          )!.noSessionNotesYet,
                                          style: const TextStyle(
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
                                          final text = _localizedNoteText(
                                            note,
                                            sheetCtx,
                                          );
                                          final createdAt = note['createdAt'];
                                          final dt = createdAt is Timestamp
                                              ? createdAt.toDate()
                                              : null;
                                          return Container(
                                            padding: const EdgeInsets.all(10),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFF4F8FC),
                                              borderRadius:
                                                  BorderRadius.circular(10),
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
                                                      ? AppLocalizations.of(
                                                          sheetCtx,
                                                        )!.noNoteTextAvailable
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
                                                      Localizations.localeOf(
                                                        sheetCtx,
                                                      ).toLanguageTag(),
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
                    SnackBar(
                      content: Text(
                        AppLocalizations.of(ctx)!.couldNotLoadSessionNotes,
                      ),
                      backgroundColor: const Color(0xFFF2C94C),
                    ),
                  );
                }
              }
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
                      backgroundColor: const Color(0xFFF2C94C),
                    ),
                  );
                }
              }
            : null,
        onMessageCounselor: () {
          final raw =
              (s['counselorPhone'] as String?) ??
              (s['counsellorPhone'] as String?) ??
              (s['phoneNumber'] as String?) ??
              '';
          final digits = raw.replaceAll(RegExp(r'[^0-9+]'), '');
          if (digits.isEmpty) {
            ScaffoldMessenger.of(ctx).showSnackBar(
              SnackBar(
                content: Text(
                  AppLocalizations.of(ctx)!.counselorPhoneUnavailable,
                ),
                backgroundColor: const Color(0xFFF2C94C),
              ),
            );
            return;
          }

          launchUrl(
            Uri(scheme: 'tel', path: digits),
            mode: LaunchMode.externalApplication,
          );
        },
        onChatWithCounsellor: (chatId.isNotEmpty && counsellorId.isNotEmpty)
            ? () {
                Navigator.push(
                  ctx,
                  MaterialPageRoute(
                    builder: (_) => CounsellorChatScreen(
                      counsellorId: counsellorId,
                      counsellorName: counsellorName,
                      chatId: chatId,
                    ),
                  ),
                );
              }
            : null,
        onCancel: canCancel
            ? () async {
                final ok = await showDialog<bool>(
                  context: ctx,
                  builder: (dCtx) => AlertDialog(
                    title: Text(
                      AppLocalizations.of(dCtx)!.cancelSessionQuestion,
                    ),
                    content: Text(
                      AppLocalizations.of(dCtx)!.cancelSessionConfirmMessage,
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dCtx, false),
                        child: Text(AppLocalizations.of(dCtx)!.keepButton),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(dCtx, true),
                        child: Text(
                          AppLocalizations.of(dCtx)!.cancelSessionButton,
                        ),
                      ),
                    ],
                  ),
                );
                if (ok != true || bookingId.isEmpty) return;
                await BookingService().cancelBooking(bookingId);
                if (!ctx.mounted) return;
                ScaffoldMessenger.of(ctx).showSnackBar(
                  SnackBar(
                    content: Text(AppLocalizations.of(ctx)!.sessionCancelled),
                    backgroundColor: const Color(0xFFF2C94C),
                  ),
                );
              }
            : null,
      );
    });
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

  Widget _emptyState(String msg) {
    final l = AppLocalizations.of(context)!;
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
          if (msg == l.noUpcomingSessions) ...[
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
              child: Text(
                l.bookCounselor,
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

  String _localizedNoteText(Map<String, dynamic> note, BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final candidates = <String?>[
      if (lang == 'si') note['note_si']?.toString(),
      if (lang == 'si') note['notes_si']?.toString(),
      if (lang == 'si') note['summary_si']?.toString(),
      if (lang == 'ta') note['note_ta']?.toString(),
      if (lang == 'ta') note['notes_ta']?.toString(),
      if (lang == 'ta') note['summary_ta']?.toString(),
      note['note']?.toString(),
      note['notes']?.toString(),
      note['summary']?.toString(),
      note['text']?.toString(),
      note['content']?.toString(),
    ];

    for (final candidate in candidates) {
      final value = candidate?.trim() ?? '';
      if (value.isNotEmpty) return value;
    }
    return '';
  }

  Future<void> _rescheduleCancelledSession(
    BuildContext ctx,
    Map<String, dynamic> booking,
  ) async {
    final bookingId = (booking['id'] as String?) ?? '';
    if (bookingId.isEmpty) return;

    final initialDate = _toDate(booking['sessionDate']);
    final selectedDate = await showDatePicker(
      context: ctx,
      initialDate: initialDate.isAfter(DateTime.now())
          ? initialDate
          : DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      helpText: _t(
        ctx,
        'Select new session date',
        'නව සැසි දිනය තෝරන්න',
        'புதிய அமர்வு தேதியைத் தேர்ந்தெடுக்கவும்',
      ),
    );
    if (selectedDate == null || !ctx.mounted) return;

    final selectedTime = await showTimePicker(
      context: ctx,
      initialTime: TimeOfDay.now(),
      helpText: _t(
        ctx,
        'Select new session time',
        'නව සැසි වේලාව තෝරන්න',
        'புதிய அமர்வு நேரத்தைத் தேர்ந்தெடுக்கவும்',
      ),
    );
    if (selectedTime == null || !ctx.mounted) return;

    final dateTime = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      selectedTime.hour,
      selectedTime.minute,
    );
    final formattedTime = DateFormat('hh:mm a').format(dateTime);

    try {
      await BookingService().rescheduleCancelledBooking(
        bookingId: bookingId,
        sessionDate: selectedDate,
        sessionTime: formattedTime,
      );

      if (!ctx.mounted) return;
      setState(() {
        _activeHighlightBookingId = bookingId;
        _pendingTargetBookingId = bookingId;
      });

      ScaffoldMessenger.of(ctx).showSnackBar(
        SnackBar(
          content: Text(
            _t(
              ctx,
              'Session rescheduled successfully.',
              'සැසිය සාර්ථකව නැවත කාලසටහන් කරන ලදී.',
              'அமர்வு வெற்றிகரமாக மறுதிட்டமிடப்பட்டது.',
            ),
          ),
          backgroundColor: const Color(0xFF2E7D32),
        ),
      );
    } catch (e) {
      if (!ctx.mounted) return;
      ScaffoldMessenger.of(ctx).showSnackBar(
        SnackBar(
          content: Text(
            _t(
              ctx,
              'Could not reschedule: $e',
              'නැවත කාලසටහන් කළ නොහැක: $e',
              'மறுதிட்டமிட முடியவில்லை: $e',
            ),
          ),
          backgroundColor: const Color(0xFFC62828),
        ),
      );
    }
  }
}

//  Session tile

class _SessionTile extends StatelessWidget {
  final Map<String, dynamic> session;
  final VoidCallback? onJoin;
  final VoidCallback? onCancel;
  final VoidCallback? onReschedule;
  final VoidCallback? onRate;
  final VoidCallback? onViewNotes;
  final VoidCallback? onMessageCounselor;
  final VoidCallback? onChatWithCounsellor;
  final bool canJoinNow;
  final bool showJoinButton;
  final bool showCancelButton;
  final bool showRescheduleButton;
  final DateTime sessionDateTime;
  final bool isHighlighted;

  const _SessionTile({
    required this.session,
    required this.sessionDateTime,
    this.isHighlighted = false,
    this.canJoinNow = false,
    this.showJoinButton = false,
    this.onJoin,
    this.onCancel,
    this.onReschedule,
    this.onRate,
    this.onViewNotes,
    this.onMessageCounselor,
    this.onChatWithCounsellor,
    this.showCancelButton = false,
    this.showRescheduleButton = false,
  });

  static const Color _navy = Color(0xFF0E365E);

  String _t(BuildContext context, String en, String si, String ta) {
    final code = Localizations.localeOf(context).languageCode;
    if (code == 'si') return si;
    if (code == 'ta') return ta;
    return en;
  }

  @override
  Widget build(BuildContext context) {
    final rawName = (session['counselorName'] as String?) ?? 'Counselor';
    final rawSpec =
        (session['counselorSpecialisation'] as String?) ??
        (session['counselorSpecialization'] as String?) ??
        '';
    final name = _localizedCounselorName(context, rawName);
    final spec = _localizedSpecialization(context, rawSpec);
    final imageUrl = (session['counselorImageUrl'] as String?) ?? '';
    final time = (session['sessionTime'] as String?) ?? '';
    final status = (session['status'] as String?) ?? 'confirmed';
    final fee = _resolveFee(session);

    DateTime date;
    final raw = session['sessionDate'];
    if (raw is Timestamp) {
      date = raw.toDate();
    } else if (raw is DateTime) {
      date = raw;
    } else {
      date = DateTime.now();
    }

    final localeTag = Localizations.localeOf(context).toLanguageTag();
    final dateStr = DateFormat('MMM d, yyyy', localeTag).format(date);
    final initials = name
        .split(' ')
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0])
        .join();
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isHighlighted ? const Color(0xFFF3FAFF) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isHighlighted
              ? const Color(0xFF2C7FB8)
              : const Color(0xFFDDE6EF),
          width: isHighlighted ? 1.2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0E365E).withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 1),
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
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        SizedBox(
                          width: 36,
                          height: 32,
                          child: ElevatedButton(
                            onPressed: onMessageCounselor,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0E365E),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              padding: EdgeInsets.zero,
                              elevation: 0,
                            ),
                            child: const Icon(
                              Icons.call_rounded,
                              size: 15,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        if (onViewNotes != null)
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: onViewNotes,
                              icon: const Icon(
                                Icons.note_alt_outlined,
                                size: 13,
                                color: Color(0xFF0E365E),
                              ),
                              label: Text(
                                AppLocalizations.of(context)!.viewNotes,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF0E365E),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(
                                  color: Color(0xFFD0DCEA),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 6,
                                ),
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
                  'LKR ${fee.toInt()}',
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
                label: Text(
                  AppLocalizations.of(context)!.rateSession,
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
                  label: Text(
                    AppLocalizations.of(context)!.joinSessionNow,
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
                      '${AppLocalizations.of(context)!.joinOpensAt} ${DateFormat('hh:mm a', Localizations.localeOf(context).toLanguageTag()).format(sessionDateTime.subtract(const Duration(minutes: 30)))}',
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
                label: Text(
                  AppLocalizations.of(context)!.cancelSessionButton,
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
          if (showRescheduleButton && onReschedule != null) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onReschedule,
                icon: const Icon(
                  Icons.event_repeat_rounded,
                  size: 16,
                  color: Colors.white,
                ),
                label: Text(
                  _t(
                    context,
                    'Reschedule',
                    'නැවත කාලසටහන් කරන්න',
                    'மறுதிட்டமிடு',
                  ),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0E365E),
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

  String _localizedCounselorName(BuildContext context, String name) {
    return localizePersonName(context, name);
  }

  String _localizedSpecialization(BuildContext context, String spec) {
    return localizeCounselorSpecialization(context, spec);
  }

  num? _resolveFee(Map<String, dynamic> data) {
    final raw = data['fee'] ?? data['consultationFee'];
    if (raw is num) return raw;
    if (raw is String) {
      return num.tryParse(raw.trim());
    }
    return null;
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    Color bg;
    Color fg;
    String label;

    switch (status) {
      case 'confirmed':
        bg = const Color(0xFFEAF8F6);
        fg = const Color(0xFF00695C);
        label = l.upcomingTab;
        break;
      case 'completed':
        bg = const Color(0xFFEFF7FF);
        fg = const Color(0xFF1E6AA8);
        label = l.completed;
        break;
      case 'cancelled':
        bg = const Color(0xFFFFF1F1);
        fg = const Color(0xFFC62828);
        label = l.cancelledTab;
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
        border: Border.all(color: fg.withValues(alpha: 0.18)),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: fg),
      ),
    );
  }
}
