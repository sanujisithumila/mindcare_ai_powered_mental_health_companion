import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import '../models/therapist_model.dart';
import 'calendar_service.dart';
import 'notification_service.dart';

/// Handles the full booking flow:
///  1. Generate a Jitsi Meet room ID
///  2. Persist the booking to Firestore `bookings/` collection
///
/// Payment is processed separately in PaymentScreen before this service
/// is called (see lib/screens/booking/payment_screen.dart).
class BookingService {
  static final BookingService _instance = BookingService._internal();
  factory BookingService() => _instance;
  BookingService._internal();

  static const int _defaultSessionFeeLkr = 4000;

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final JitsiService _jitsiService = JitsiService();
  final NotificationService _notificationService = NotificationService();

  String _dateKey(DateTime date) => DateFormat('yyyyMMdd').format(date);

  String _timeKey(String sessionTime) {
    try {
      return DateFormat(
        'HHmm',
      ).format(DateFormat('hh:mm a').parse(sessionTime));
    } catch (_) {
      return sessionTime.replaceAll(RegExp(r'[^0-9]'), '').padLeft(4, '0');
    }
  }

  String buildSlotId({
    required String counselorId,
    required DateTime sessionDate,
    required String sessionTime,
  }) {
    return '${counselorId}_${_dateKey(sessionDate)}_${_timeKey(sessionTime)}';
  }

  @visibleForTesting
  static String buildSlotIdForTest({
    required String counselorId,
    required DateTime sessionDate,
    required String sessionTime,
  }) {
    final dateKey = DateFormat('yyyyMMdd').format(sessionDate);
    String timeKey;
    try {
      timeKey = DateFormat(
        'HHmm',
      ).format(DateFormat('hh:mm a').parse(sessionTime));
    } catch (_) {
      timeKey = sessionTime.replaceAll(RegExp(r'[^0-9]'), '').padLeft(4, '0');
    }
    return '${counselorId}_${dateKey}_$timeKey';
  }

  // Pre-generate booking ref (called before payment)

  /// Pre-generates a Firestore document reference and derives the Jitsi room ID.
  /// Call this BEFORE creating the Stripe PaymentIntent so the bookingId can
  /// be included in the PaymentIntent metadata.
  ({DocumentReference ref, String jitsiRoomId}) prepareBookingRef() {
    final docRef = _db.collection('bookings').doc();
    final roomId = _jitsiService.generateRoomId(docRef.id);
    return (ref: docRef, jitsiRoomId: roomId);
  }

  Future<DocumentReference<Map<String, dynamic>>> _resolveCounselorRef(
    String counselorId,
  ) async {
    final counsellorRef = _db.collection('counsellors').doc(counselorId);
    final counsellorSnap = await counsellorRef.get();
    if (counsellorSnap.exists) return counsellorRef;

    final counselorRef = _db.collection('counselors').doc(counselorId);
    final counselorSnap = await counselorRef.get();
    if (counselorSnap.exists) return counselorRef;

    // Keep legacy app behavior as fallback when neither document exists.
    return counselorRef;
  }

  String _pickFirstNonEmpty(List<dynamic> candidates) {
    for (final value in candidates) {
      final text = (value as String?)?.trim() ?? '';
      if (text.isNotEmpty) return text;
    }
    return '';
  }

  String _normalizeCounselorName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'Counselor';
    return trimmed.replaceFirst(RegExp(r'^Dr\.?\s+', caseSensitive: false), '');
  }

  int _resolveConsultationFee(
    Map<String, dynamic> counselorData,
    Therapist therapist,
  ) {
    final dynamic value =
        counselorData['consultationFee'] ?? therapist.consultationFee;
    if (value is num) {
      return value.round();
    }
    if (value is String) {
      final parsed = double.tryParse(value.trim());
      if (parsed != null) return parsed.round();
    }
    return _defaultSessionFeeLkr;
  }

  // ── Confirm booking after successful payment ──────────────────────────────

  /// Writes the confirmed booking to Firestore using the pre-generated ref.
  /// [ref] must come from [prepareBookingRef].
  Future<String> confirmBooking({
    required DocumentReference ref,
    required Therapist therapist,
    required DateTime sessionDate,
    required String sessionTime,
    required String jitsiRoomId,
    required String paymentId,
    String paymentStatus = 'paid',
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not signed in');

    final normalizedDate = DateTime(
      sessionDate.year,
      sessionDate.month,
      sessionDate.day,
    );
    final slotId = buildSlotId(
      counselorId: therapist.id,
      sessionDate: normalizedDate,
      sessionTime: sessionTime,
    );

    final conflict = await _db
        .collection('bookings')
        .where('counselorId', isEqualTo: therapist.id)
        .where('sessionDate', isEqualTo: Timestamp.fromDate(normalizedDate))
        .where('sessionTime', isEqualTo: sessionTime)
        .where('status', isEqualTo: 'confirmed')
        .limit(1)
        .get();
    if (conflict.docs.isNotEmpty) {
      throw Exception(
        'This time slot has already been booked. Please choose another slot.',
      );
    }

    final hasOwnConflict = await hasUserBookingConflict(
      sessionDate: normalizedDate,
      sessionTime: sessionTime,
    );
    if (hasOwnConflict) {
      throw Exception(
        'You already have a session scheduled at this time. Please choose a different time slot.',
      );
    }

    final existingCounselorBooking = await _db
        .collection('bookings')
        .where('userId', isEqualTo: user.uid)
        .where('counselorId', isEqualTo: therapist.id)
        .where('sessionDate', isEqualTo: Timestamp.fromDate(normalizedDate))
        .limit(5)
        .get();

    final alreadyBookedSameCounselorToday = existingCounselorBooking.docs.any((
      d,
    ) {
      final status = (d.data()['status'] as String?) ?? '';
      return status != 'cancelled';
    });

    if (alreadyBookedSameCounselorToday) {
      throw Exception(
        'You can only book this counselor once per day. Please choose another counselor or date.',
      );
    }

    final counselorRef = await _resolveCounselorRef(therapist.id);
    final counselorSnap = await counselorRef.get();
    final counselorData = counselorSnap.data() ?? <String, dynamic>{};

    final counselorName = _pickFirstNonEmpty([
      counselorData['fullName'],
      counselorData['name'],
      therapist.name,
    ]);
    final counselorNameForDisplay = _normalizeCounselorName(counselorName);
    final counselorEmail = _pickFirstNonEmpty([
      counselorData['email'],
      counselorData['mail'],
      counselorData['calendarId'],
    ]);
    final counselorImageUrl = _pickFirstNonEmpty([
      counselorData['imageUrl'],
      counselorData['photoUrl'],
      counselorData['profileImageUrl'],
      therapist.imageUrl,
    ]);
    final counselorLicense = _pickFirstNonEmpty([
      counselorData['licenseNumber'],
      counselorData['license'],
      therapist.licenseNumber,
    ]);
    final counselorSpecialisation = _pickFirstNonEmpty([
      counselorData['specialisation'],
      counselorData['specialization'],
      therapist.specialization,
    ]);
    final counselorPhone = _pickFirstNonEmpty([
      counselorData['phone'],
      counselorData['phoneNumber'],
      counselorData['contactNumber'],
      counselorData['mobile'],
    ]);

    final username = _pickFirstNonEmpty([
      user.displayName,
      user.email?.split('@').first,
      'User',
    ]);

    String userEmail = _pickFirstNonEmpty([user.email]);
    if (userEmail.isEmpty) {
      final userDoc = await _db.collection('users').doc(user.uid).get();
      final userData = userDoc.data() ?? <String, dynamic>{};
      userEmail = _pickFirstNonEmpty([
        userData['userEmail'],
        userData['email'],
        userData['mail'],
      ]);
    }

    // Ensure we store the user's full name on the booking for easier reporting.
    String userFullName = user.displayName ?? '';
    if (userFullName.isEmpty) {
      try {
        final userDoc = await _db.collection('users').doc(user.uid).get();
        final userData = userDoc.data() ?? <String, dynamic>{};
        userFullName = _pickFirstNonEmpty([
          userData['fullName'],
          userData['name'],
        ]);
      } catch (_) {
        userFullName = '';
      }
    }

    final sessionFee = _resolveConsultationFee(counselorData, therapist);

    await ref.set({
      'bookedAt': FieldValue.serverTimestamp(),
      'completedAt': null,
      'counselorId': therapist.id,
      'counselorName': counselorName,
      'counselorImageUrl': counselorImageUrl,
      'counselorLicense': counselorLicense,
      'counselorSpecialisation': counselorSpecialisation,
      'counselorPhone': counselorPhone,
      'createdAt': FieldValue.serverTimestamp(),
      'currency': 'LKR',
      'fee': sessionFee,
      'jitsiRoomId': jitsiRoomId,
      'paymentId': paymentId,
      'paymentStatus': paymentStatus,
      'platform': 'jitsi',
      'progressNotes': <String>[],
      'rated': false,
      'ratedAt': null,
      'rating': null,
      'reviews': '',
      'sessionDate': Timestamp.fromDate(normalizedDate),
      'sessionDuration': 15,
      'sessionTime': sessionTime,
      'slotId': slotId,
      'status': 'confirmed',
      'updatedAt': FieldValue.serverTimestamp(),
      'userId': user.uid,
      'username': username,
      'userFullName': userFullName,
      'userEmail': userEmail,
      'userPhotoUrl': user.photoURL ?? '',
      'counselorEmail': counselorEmail,
    });

    try {
      await _notificationService.showLocalNotification(
        title: 'Session booked',
        body: 'Your session is booked with Dr. $counselorNameForDisplay.',
        payload: '/profile',
        type: 'booking_confirmation',
      );

      await _notificationService.scheduleSessionReminder(
        bookingId: ref.id,
        counselorName: counselorName,
        sessionDate: normalizedDate,
        sessionTime: sessionTime,
      );
    } catch (_) {
      // Booking should not fail if local notification scheduling fails.
    }

    return ref.id;
  }

  Future<bool> hasUserBookingConflict({
    required DateTime sessionDate,
    required String sessionTime,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return false;

    final normalizedDate = DateTime(
      sessionDate.year,
      sessionDate.month,
      sessionDate.day,
    );

    final conflict = await _db
        .collection('bookings')
        .where('userId', isEqualTo: user.uid)
        .where('sessionDate', isEqualTo: Timestamp.fromDate(normalizedDate))
        .where('sessionTime', isEqualTo: sessionTime)
        .where('status', isEqualTo: 'confirmed')
        .limit(1)
        .get();

    return conflict.docs.isNotEmpty;
  }

  Future<bool> hasUserCounselorBookingOnDate({
    required String counselorId,
    required DateTime sessionDate,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return false;

    final normalizedDate = DateTime(
      sessionDate.year,
      sessionDate.month,
      sessionDate.day,
    );

    final snap = await _db
        .collection('bookings')
        .where('userId', isEqualTo: user.uid)
        .where('counselorId', isEqualTo: counselorId)
        .where('sessionDate', isEqualTo: Timestamp.fromDate(normalizedDate))
        .limit(5)
        .get();

    return snap.docs.any((d) {
      final status = (d.data()['status'] as String?) ?? '';
      return status != 'cancelled';
    });
  }

  @visibleForTesting
  static bool slotConflictExists({
    required Set<String> bookedSlots,
    required String candidateSlot,
  }) {
    return bookedSlots.contains(candidateSlot);
  }

  Future<Set<String>> getBookedSlotsForDay({
    required String counselorId,
    required DateTime sessionDate,
  }) async {
    final day = DateTime(sessionDate.year, sessionDate.month, sessionDate.day);
    final snap = await _db
        .collection('bookings')
        .where('counselorId', isEqualTo: counselorId)
        .where('sessionDate', isEqualTo: Timestamp.fromDate(day))
        .where('status', isEqualTo: 'confirmed')
        .get();

    return snap.docs
        .map((d) => (d.data()['sessionTime'] as String?) ?? '')
        .where((t) => t.isNotEmpty)
        .toSet();
  }

  Future<List<Map<String, dynamic>>> getProgressNotesForBooking({
    required String bookingId,
  }) async {
    // First collect notes from progressNotes subcollection
    final results = <Map<String, dynamic>>[];
    try {
      final snap = await _db
          .collection('bookings')
          .doc(bookingId)
          .collection('progressNotes')
          .orderBy('createdAt', descending: true)
          .get();

      results.addAll(snap.docs.map((d) => {'id': d.id, ...d.data()}));
    } catch (_) {}

    // Also fetch from centralized session_notes collection by booking id.
    try {
      final sessionNotesSnap = await _db
          .collection('session_notes')
          .where('bookingId', isEqualTo: bookingId)
          .get();

      results.addAll(
        sessionNotesSnap.docs.map((d) {
          final data = d.data();
          return {
            'id': d.id,
            'note': (data['notes'] ?? data['note'] ?? '').toString(),
            'createdAt':
                data['createdAt'] ?? data['updatedAt'] ?? Timestamp.now(),
            ...data,
          };
        }),
      );
    } catch (_) {}

    // Also include legacy/session_notes field on the booking doc if present
    try {
      final doc = await _db.collection('bookings').doc(bookingId).get();
      if (doc.exists) {
        final data = doc.data() ?? <String, dynamic>{};
        final sessionNotes = data['session_notes'];
        if (sessionNotes is String && sessionNotes.trim().isNotEmpty) {
          results.insert(0, {
            'id': 'session_notes_field',
            'note': sessionNotes,
            'createdAt':
                data['updatedAt'] ?? data['createdAt'] ?? Timestamp.now(),
          });
        }
      }
    } catch (_) {}

    results.sort((a, b) {
      final aTs = a['createdAt'];
      final bTs = b['createdAt'];
      final aDate = aTs is Timestamp
          ? aTs.toDate()
          : aTs is DateTime
          ? aTs
          : DateTime.fromMillisecondsSinceEpoch(0);
      final bDate = bTs is Timestamp
          ? bTs.toDate()
          : bTs is DateTime
          ? bTs
          : DateTime.fromMillisecondsSinceEpoch(0);
      return bDate.compareTo(aDate);
    });

    return results;
  }

  /// Ensures a booking has a Jitsi room id and returns it.
  /// Useful for legacy bookings that were saved without `jitsiRoomId`.
  Future<String> ensureJitsiRoomId({required String bookingId}) async {
    final ref = _db.collection('bookings').doc(bookingId);
    final snap = await ref.get();
    if (!snap.exists) {
      throw Exception('Booking not found');
    }

    final data = snap.data() ?? <String, dynamic>{};
    final existing = (data['jitsiRoomId'] as String?) ?? '';
    if (existing.isNotEmpty) return existing;

    final generated = _jitsiService.generateRoomId(bookingId);
    await ref.update({
      'jitsiRoomId': generated,
      'platform': 'jitsi',
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return generated;
  }

  // ── Submit rating & review ─────────────────────────────────────────────────

  /// Saves a user's rating + review for a completed session.
  /// Updates the booking doc and adds to the counselor's `ratings` subcollection.
  Future<void> submitReview({
    required String bookingId,
    required String counselorId,
    required int rating,
    required String review,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not signed in');

    final counselorRef = await _resolveCounselorRef(counselorId);

    final batch = _db.batch();

    // 1. Mark booking as rated
    batch.update(_db.collection('bookings').doc(bookingId), {
      'rated': true,
      'rating': rating,
      'reviews': review,
      'ratedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    // 2. Add to counselor's ratings subcollection
    final ratingRef = counselorRef.collection('ratings').doc(bookingId);
    batch.set(ratingRef, {
      'bookingId': bookingId,
      'userId': user.uid,
      'rating': rating,
      'review': review,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();

    // 3. Recalculate and update counselor's average rating
    await _updateCounselorRating(counselorId);
  }

  Future<void> _updateCounselorRating(String counselorId) async {
    try {
      final counselorRef = await _resolveCounselorRef(counselorId);
      final snap = await _db
          .collection(counselorRef.parent.id)
          .doc(counselorId)
          .collection('ratings')
          .get();
      if (snap.docs.isEmpty) return;
      final total = snap.docs.fold<double>(
        0,
        (acc, d) => acc + ((d.data()['rating'] as num?)?.toDouble() ?? 0),
      );
      final avg = total / snap.docs.length;
      await _db.collection(counselorRef.parent.id).doc(counselorId).update({
        'rating': double.parse(avg.toStringAsFixed(1)),
        'reviews': snap.docs.length,
      });
    } catch (_) {}
  }

  // ── Fetch user bookings ───────────────────────────────────────────────────

  /// Returns all bookings for the current user, newest first.
  Future<List<Map<String, dynamic>>> getUserBookings() async {
    final user = _auth.currentUser;
    if (user == null) return [];

    final snap = await _db
        .collection('bookings')
        .where('userId', isEqualTo: user.uid)
        .get();

    final docs = snap.docs.map((d) => {'id': d.id, ...d.data()}).toList();
    docs.sort((a, b) {
      final aDate = _tsToDate(a['sessionDate']);
      final bDate = _tsToDate(b['sessionDate']);
      return bDate.compareTo(aDate);
    });
    return docs;
  }

  /// Stream of bookings — used for real-time profile sessions card.
  Stream<List<Map<String, dynamic>>> bookingsStream() {
    final user = _auth.currentUser;
    if (user == null) return const Stream.empty();

    return _db
        .collection('bookings')
        .where('userId', isEqualTo: user.uid)
        .snapshots()
        .asyncMap((snap) async {
          final docs = snap.docs.map((d) => {'id': d.id, ...d.data()}).toList();
          await _attachConsultationFees(docs);
          docs.sort((a, b) {
            final aDate = _tsToDate(a['sessionDate']);
            final bDate = _tsToDate(b['sessionDate']);
            return bDate.compareTo(aDate);
          });
          return docs;
        });
  }

  Future<void> _attachConsultationFees(List<Map<String, dynamic>> docs) async {
    final counselorIds = docs
        .map((d) => (d['counselorId'] as String?)?.trim() ?? '')
        .where((id) => id.isNotEmpty)
        .toSet();

    if (counselorIds.isEmpty) return;

    final feeMap = <String, int>{};
    await Future.wait(
      counselorIds.map((counselorId) async {
        try {
          final counselorRef = await _resolveCounselorRef(counselorId);
          final snap = await counselorRef.get();
          final data = snap.data() ?? const <String, dynamic>{};
          final feeRaw = data['consultationFee'];
          final fee = _coerceFeeValue(feeRaw);
          if (fee != null && fee > 0) {
            feeMap[counselorId] = fee;
          }
        } catch (_) {
          // Keep stream resilient for partial counselor lookup failures.
        }
      }),
    );

    for (final booking in docs) {
      final fee = _coerceFeeValue(booking['fee']);
      if (fee != null && fee > 0) continue;
      final counselorId = (booking['counselorId'] as String?)?.trim() ?? '';
      final counselorFee = feeMap[counselorId];
      if (counselorFee != null) {
        booking['fee'] = counselorFee;
      }
    }
  }

  int? _coerceFeeValue(dynamic raw) {
    if (raw is num) return raw.round();
    if (raw is String) {
      final parsed = double.tryParse(raw.trim());
      if (parsed != null) return parsed.round();
    }
    return null;
  }

  DateTime _tsToDate(dynamic v) {
    if (v is Timestamp) return v.toDate();
    if (v is DateTime) return v;
    return DateTime(2000);
  }

  DateTime _sessionDateTimeFromBooking(dynamic dateRaw, String sessionTime) {
    final baseDate = _tsToDate(dateRaw);
    try {
      final parsed = DateFormat('hh:mm a').parse(sessionTime);
      return DateTime(
        baseDate.year,
        baseDate.month,
        baseDate.day,
        parsed.hour,
        parsed.minute,
      );
    } catch (_) {
      return baseDate;
    }
  }

  // ── Cancel booking ────────────────────────────────────────────────────────
  Future<void> cancelBooking(String bookingId) async {
    await _db.collection('bookings').doc(bookingId).update({
      'status': 'cancelled',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> rescheduleCancelledBooking({
    required String bookingId,
    required DateTime sessionDate,
    required String sessionTime,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not signed in');

    final bookingRef = _db.collection('bookings').doc(bookingId);
    final bookingSnap = await bookingRef.get();
    if (!bookingSnap.exists) throw Exception('Booking not found');

    final data = bookingSnap.data() ?? <String, dynamic>{};
    if ((data['userId'] as String?) != user.uid) {
      throw Exception('Unauthorized booking access');
    }

    final currentStatus = (data['status'] as String?) ?? '';
    if (currentStatus != 'cancelled') {
      throw Exception('Only cancelled sessions can be rescheduled.');
    }

    final counselorId = (data['counselorId'] as String?) ?? '';
    if (counselorId.isEmpty) {
      throw Exception('Counselor details missing for this booking.');
    }

    final normalizedDate = DateTime(
      sessionDate.year,
      sessionDate.month,
      sessionDate.day,
    );

    DateTime selectedDateTime;
    try {
      final parsed = DateFormat('hh:mm a').parse(sessionTime);
      selectedDateTime = DateTime(
        normalizedDate.year,
        normalizedDate.month,
        normalizedDate.day,
        parsed.hour,
        parsed.minute,
      );
    } catch (_) {
      throw Exception('Invalid session time format.');
    }

    if (!selectedDateTime.isAfter(DateTime.now())) {
      throw Exception('Please choose a future date and time.');
    }

    final counselorConflict = await _db
        .collection('bookings')
        .where('counselorId', isEqualTo: counselorId)
        .where('sessionDate', isEqualTo: Timestamp.fromDate(normalizedDate))
        .where('sessionTime', isEqualTo: sessionTime)
        .where('status', isEqualTo: 'confirmed')
        .limit(3)
        .get();

    if (counselorConflict.docs.any((d) => d.id != bookingId)) {
      throw Exception(
        'This time slot has already been booked. Please choose another slot.',
      );
    }

    final userConflict = await _db
        .collection('bookings')
        .where('userId', isEqualTo: user.uid)
        .where('sessionDate', isEqualTo: Timestamp.fromDate(normalizedDate))
        .where('sessionTime', isEqualTo: sessionTime)
        .where('status', isEqualTo: 'confirmed')
        .limit(3)
        .get();

    if (userConflict.docs.any((d) => d.id != bookingId)) {
      throw Exception(
        'You already have another session at this time. Please pick a different time.',
      );
    }

    await bookingRef.update({
      'status': 'confirmed',
      'sessionDate': Timestamp.fromDate(normalizedDate),
      'sessionTime': sessionTime,
      'slotId': buildSlotId(
        counselorId: counselorId,
        sessionDate: normalizedDate,
        sessionTime: sessionTime,
      ),
      'rescheduledAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    try {
      final counselorName = (data['counselorName'] as String?) ?? 'Counselor';
      await _notificationService.scheduleSessionReminder(
        bookingId: bookingId,
        counselorName: counselorName,
        sessionDate: normalizedDate,
        sessionTime: sessionTime,
      );
    } catch (_) {
      // Keep reschedule flow resilient even if reminder scheduling fails.
    }
  }

  // ── Mark session completed ────────────────────────────────────────────────
  Future<void> markCompleted(String bookingId) async {
    await _db.collection('bookings').doc(bookingId).update({
      'status': 'completed',
      'completedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ── Get counselling progress stats ───────────────────────────────────────
  Future<Map<String, dynamic>> getCounsellingStats() async {
    final user = _auth.currentUser;
    if (user == null) return {};

    final snap = await _db
        .collection('bookings')
        .where('userId', isEqualTo: user.uid)
        .get();

    final docs = snap.docs.map((d) => {'id': d.id, ...d.data()}).toList();
    final totalSessions = docs.length;
    final now = DateTime.now();
    final completed = docs.where((d) => d['status'] == 'completed').length;
    // Consider 'confirmed' only if session end is in the future
    int upcoming = 0;
    for (final d in docs) {
      final status = (d['status'] as String?) ?? '';
      if (status == 'confirmed') {
        final sessionEnd = _sessionDateTimeFromBooking(
          d['sessionDate'],
          (d['sessionTime'] as String?) ?? '',
        ).add(const Duration(minutes: 15));
        if (sessionEnd.isAfter(now)) upcoming++;
      }
    }
    final cancelled = docs.where((d) => d['status'] == 'cancelled').length;
    final totalSpent = docs.fold<double>(
      0,
      (acc, d) =>
          acc +
          ((d['status'] == 'cancelled')
              ? 0
              : (d['fee'] as num? ?? 0).toDouble()),
    );
    final rated = docs.where((d) => d['rated'] == true);
    double avgRating = 0;
    if (rated.isNotEmpty) {
      avgRating =
          rated.fold<double>(
            0,
            (s, d) => s + ((d['rating'] as num?)?.toDouble() ?? 0),
          ) /
          rated.length;
    }

    // Recent 6 sessions (newest first) for timeline
    final sorted = List<Map<String, dynamic>>.from(docs);
    sorted.sort((a, b) {
      return _tsToDate(b['sessionDate']).compareTo(_tsToDate(a['sessionDate']));
    });

    return {
      'totalSessions': totalSessions,
      'completed': completed,
      'upcoming': upcoming,
      'cancelled': cancelled,
      'totalSpent': totalSpent,
      'avgRating': double.parse(avgRating.toStringAsFixed(1)),
      'recentSessions': sorted.take(6).toList(),
    };
  }
}
