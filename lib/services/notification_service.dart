import 'dart:io';
import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:intl/intl.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:mindcare_ai_powered_mental_health_companion/services/journal_service.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/mood_service.dart';

// ============================================================================
// NotificationService
// FR-32: Remember user events and generate follow-up messages
// FR-33: Push notifications for follow-ups, morning/goodnight, check-ins
// FR-34: In-app notification center
// ============================================================================

/// Background handler – must be top-level function
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  debugPrint('BG notification: ${message.notification?.title}');
}

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  Timer? _inAppLoopTimer;
  int _inAppNotificationCursor = 0;
  DateTime? _lastInAppGeneratedAt;

  String? get _uid => _auth.currentUser?.uid;

  static const int _morningNotificationId = 100;
  static const int _goodnightNotificationId = 101;
  static const int _wellbeingPromptNotificationId = 102;
  static const int _followUpNotificationId = 103;
  static const int _motivationNotificationId = 104;

  // ──────────────────────────────────────────────────────────────────────────
  // Initialization
  // ──────────────────────────────────────────────────────────────────────────
  Future<void> initialize() async {
    // Initialise timezone database
    await _initTimezones();

    // Register background handler
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    // Request permission
    final settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    debugPrint('FCM permission: ${settings.authorizationStatus}');

    // Local notification setup
    const androidInit = AndroidInitializationSettings(
      '@drawable/ic_notification',
    );
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _local.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    // Create Android notification channel
    if (Platform.isAndroid) {
      const channel = AndroidNotificationChannel(
        'mindcare_channel',
        'MindCare Notifications',
        description: 'Wellness reminders and check-ins',
        importance: Importance.high,
      );
      await _local
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(channel);
    }

    // Foreground message listener
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Save FCM token to Firestore for user
    await _saveFcmToken();

    // §5b: Refresh FCM token whenever it rotates
    _fcm.onTokenRefresh.listen((newToken) async {
      if (_uid == null) return;
      try {
        await _firestore.collection('users').doc(_uid).update({
          'fcmToken': newToken,
          'tokenUpdatedAt': FieldValue.serverTimestamp(),
        });
        debugPrint('FCM token refreshed and saved');
      } catch (e) {
        debugPrint('FCM token refresh save error: $e');
      }
    });

    // Schedule baseline recurring reminders after permission + channel setup.
    try {
      await scheduleWellnessAutomation();
    } catch (e) {
      debugPrint('Could not schedule wellness reminders: $e');
    }

    // In-app notification loop (Firestore only) while app is running.
    await startInAppNotificationLoop();
  }

  void _onNotificationTap(NotificationResponse response) {
    debugPrint('Notification tapped: ${response.payload}');
    // Navigation can be handled via a global navigator key if needed
  }

  Future<void> _saveFcmToken() async {
    if (_uid == null) return;
    try {
      final token = await _fcm.getToken();
      if (token != null) {
        final now = FieldValue.serverTimestamp();

        // Primary path — used by Flutter app and Admin SDK
        await _firestore.collection('users').doc(_uid).set({
          'fcmToken': token,
          'tokenUpdatedAt': now,
        }, SetOptions(merge: true));

        // Secondary path — used by Node.js backend / Cloud Functions
        await _firestore.collection('fcm_tokens').doc(_uid).set({
          'token': token,
          'updatedAt': now,
        }, SetOptions(merge: true));
      }
    } catch (e) {
      debugPrint('FCM token save error: $e');
    }
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    final n = message.notification;
    if (n == null) return;

    await _local.show(
      message.hashCode,
      n.title,
      n.body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          'mindcare_channel',
          'MindCare Notifications',
          channelDescription: 'Wellness reminders',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@drawable/ic_notification',
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      payload: message.data['route'],
    );

    // Save to in-app notification center
    await _storeInAppNotification(
      title: n.title ?? '',
      body: n.body ?? '',
      type: message.data['type'] ?? 'general',
      route: (message.data['route'] as String?) ?? '/chatbot',
    );
  }

  Future<void> startInAppNotificationLoop() async {
    if (_uid == null || _inAppLoopTimer != null) return;

    await _generateInAppReminder(force: true);
    _inAppLoopTimer = Timer.periodic(const Duration(minutes: 10), (_) {
      _generateInAppReminder();
    });
  }

  void stopInAppNotificationLoop() {
    _inAppLoopTimer?.cancel();
    _inAppLoopTimer = null;
  }

  Future<void> _generateInAppReminder({bool force = false}) async {
    if (_uid == null) return;

    final now = DateTime.now();
    if (!force &&
        _lastInAppGeneratedAt != null &&
        now.difference(_lastInAppGeneratedAt!).inMinutes < 9) {
      return;
    }
    _lastInAppGeneratedAt = now;

    // Fetch user's full name from Firestore (best-effort).
    String firstName = '';
    try {
      final doc = await _firestore.collection('users').doc(_uid).get();
      final fullName =
          (doc.data()?['fullName'] as String?) ??
          (doc.data()?['name'] as String?) ??
          '';
      firstName = fullName
          .trim()
          .split(' ')
          .firstWhere((p) => p.isNotEmpty, orElse: () => '');
    } catch (_) {}

    final greeting = firstName.isNotEmpty ? ', $firstName' : '';

    final hasMoodToday = await MoodService().hasMoodToday();
    final hasJournalToday = await JournalService().hasWrittenToday();

    // Time-slot buckets
    final hour = now.hour;
    final isMorning = hour >= 5 && hour < 12;
    final isAfternoon = hour >= 12 && hour < 17;
    final isEvening = hour >= 17 && hour < 21;
    // Night: 21–5 (default)

    final candidates = <Map<String, String>>[
      if (isMorning) ...[
        {
          'title': 'Good morning$greeting ☀️',
          'body':
              'How are you starting today? A quick mood check-in only takes a moment.',
          'type': 'morning_greeting',
        },
        {
          'title': 'Morning check-in$greeting',
          'body':
              'Setting a calm intention in the morning can shape your whole day. Ready to begin?',
          'type': 'morning_greeting',
        },
      ],
      if (isAfternoon) ...[
        {
          'title': 'Afternoon pause$greeting',
          'body':
              "You're halfway through the day. Take a breath — how are you really doing right now?",
          'type': 'afternoon_checkin',
        },
        {
          'title': 'Midday check-in$greeting',
          'body':
              'Stress can creep up quietly. A quick mood log helps you stay aware and in control.',
          'type': 'mood_tracking_reminder',
        },
      ],
      if (isEvening) ...[
        {
          'title': 'Evening reflection$greeting 🌆',
          'body':
              "Before the evening winds down, how did today treat you? Your journal is waiting.",
          'type': 'journaling_reminder',
        },
        {
          'title': "How's your evening$greeting?",
          'body':
              "It's a good time to unwind. Writing down one thought can ease tomorrow's load.",
          'type': 'journaling_reminder',
        },
      ],
      if (!isMorning && !isAfternoon && !isEvening) ...[
        {
          'title': 'Night-time wind-down$greeting 🌙',
          'body':
              'Rest matters as much as effort. Have you taken a moment for yourself today?',
          'type': 'goodnight',
        },
        {
          'title': 'Before you sleep$greeting',
          'body':
              'A minute of reflection now can help you wake up with more clarity tomorrow.',
          'type': 'goodnight',
        },
      ],
      if (!hasMoodToday)
        {
          'title': "Haven't heard from you$greeting",
          'body':
              'You have not logged your mood yet today. It only takes a few seconds.',
          'type': 'mood_tracking_reminder',
        },
      if (!hasJournalToday)
        {
          'title': 'Your journal misses you$greeting 📓',
          'body':
              'Even one sentence about your day counts. Your mental wellbeing will thank you.',
          'type': 'journaling_reminder',
        },
      {
        'title': 'A thought for you$greeting 💬',
        'body': generateDailyMotivationalMessage(now),
        'type': 'motivational_prompt',
      },
    ];

    if (candidates.isEmpty) return;
    final item = candidates[_inAppNotificationCursor % candidates.length];
    _inAppNotificationCursor++;

    try {
      await _local.show(
        DateTime.now().millisecondsSinceEpoch ~/ 1000 % 100000,
        item['title']!,
        item['body']!,
        NotificationDetails(
          android: AndroidNotificationDetails(
            'mindcare_channel',
            'MindCare Notifications',
            channelDescription: 'Wellness reminders',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@drawable/ic_notification',
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        payload: '/chatbot',
      );
    } catch (e) {
      debugPrint('Local notification show error: $e');
    }

    await _storeInAppNotification(
      title: item['title']!,
      body: item['body']!,
      type: item['type']!,
      route: '/chatbot',
    );
  }

  // ──────────────────────────────────────────────────────────────────────────
  // Helpers
  // ──────────────────────────────────────────────────────────────────────────

  Future<void> _initTimezones() async {
    // Load the full timezone database — no native plugin required.
    // _nextInstanceOfTime handles local time via pure-Dart DateTime.now().
    tz.initializeTimeZones();
  }

  // ──────────────────────────────────────────────────────────────────────────
  // Local Notifications
  // ──────────────────────────────────────────────────────────────────────────

  /// Show an immediate local notification
  Future<void> showLocalNotification({
    required String title,
    required String body,
    String? payload,
    String type = 'general',
  }) async {
    await _local.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          'mindcare_channel',
          'MindCare Notifications',
          channelDescription: 'Wellness reminders',
          importance: Importance.high,
          priority: Priority.high,
          styleInformation: BigTextStyleInformation(body),
          icon: '@drawable/ic_notification',
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      payload: payload,
    );

    await _storeInAppNotification(
      title: title,
      body: body,
      type: type,
      route: payload ?? '/chatbot',
    );
  }

  /// Schedule a daily morning wellness check-in at 08:00 local time.
  Future<void> scheduleMorningCheckIn() async {
    await _local.zonedSchedule(
      _morningNotificationId,
      'Good Morning! ☀️',
      'How are you feeling today? Take a moment to log your mood.',
      _nextInstanceOfTime(8, 0),
      NotificationDetails(
        android: AndroidNotificationDetails(
          'mindcare_channel',
          'MindCare Notifications',
          channelDescription: 'Wellness reminders',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@drawable/ic_notification',
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time, // repeats daily
    );
  }

  /// Schedule a daily goodnight reflection at 21:00 local time.
  Future<void> scheduleGoodnightMessage() async {
    await _local.zonedSchedule(
      _goodnightNotificationId,
      'Time to Wind Down 🌙',
      'Reflect on your day — even a short journal entry can ease your mind.',
      _nextInstanceOfTime(21, 0),
      NotificationDetails(
        android: AndroidNotificationDetails(
          'mindcare_channel',
          'MindCare Notifications',
          channelDescription: 'Wellness reminders',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@drawable/ic_notification',
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  /// Schedule both morning and goodnight reminders.
  Future<void> scheduleDailyReminders() async {
    await scheduleMorningCheckIn();
    await scheduleGoodnightMessage();
    debugPrint('Daily reminders scheduled (8:00 AM + 9:00 PM local)');
  }

  Future<void> scheduleWellnessAutomation() async {
    await scheduleDailyReminders();
    await scheduleEmotionalWellBeingPrompt();
    await scheduleFollowUpPrompt();
    await scheduleDailyMotivationalMessage();
  }

  Future<void> scheduleEmotionalWellBeingPrompt() async {
    await _local.zonedSchedule(
      _wellbeingPromptNotificationId,
      'Emotional Well-being Check',
      'Pause for a minute. How is your mind feeling right now?',
      _nextInstanceOfTime(14, 0),
      NotificationDetails(
        android: AndroidNotificationDetails(
          'mindcare_channel',
          'MindCare Notifications',
          channelDescription: 'Wellness reminders',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@drawable/ic_notification',
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> scheduleFollowUpPrompt() async {
    await _local.zonedSchedule(
      _followUpNotificationId,
      'MindCare Follow-up',
      'Checking in on you. Want to share how your day is going?',
      _nextInstanceOfTime(18, 30),
      NotificationDetails(
        android: AndroidNotificationDetails(
          'mindcare_channel',
          'MindCare Notifications',
          channelDescription: 'Wellness reminders',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@drawable/ic_notification',
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> scheduleDailyMotivationalMessage() async {
    await _local.zonedSchedule(
      _motivationNotificationId,
      'Daily Motivation',
      generateDailyMotivationalMessage(),
      _nextInstanceOfTime(7, 30),
      NotificationDetails(
        android: AndroidNotificationDetails(
          'mindcare_channel',
          'MindCare Notifications',
          channelDescription: 'Wellness reminders',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@drawable/ic_notification',
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> scheduleSessionReminder({
    required String bookingId,
    required String counselorName,
    required DateTime sessionDate,
    required String sessionTime,
  }) async {
    DateTime parsedDateTime;
    try {
      final parsed = DateFormat('hh:mm a').parse(sessionTime);
      parsedDateTime = DateTime(
        sessionDate.year,
        sessionDate.month,
        sessionDate.day,
        parsed.hour,
        parsed.minute,
      );
    } catch (_) {
      return;
    }

    final baseId = bookingId.hashCode.abs() % 100000;

    // 30-minute reminder
    final reminder30 = parsedDateTime.subtract(const Duration(minutes: 30));
    if (reminder30.isAfter(DateTime.now())) {
      await _local.zonedSchedule(
        baseId,
        'Session Reminder',
        'Your session with $counselorName starts in 30 minutes.',
        tz.TZDateTime(
          tz.local,
          reminder30.year,
          reminder30.month,
          reminder30.day,
          reminder30.hour,
          reminder30.minute,
        ),
        NotificationDetails(
          android: AndroidNotificationDetails(
            'mindcare_channel',
            'MindCare Notifications',
            channelDescription: 'Wellness reminders',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@drawable/ic_notification',
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: '/profile',
      );
    }

    // 15-minute reminder
    final reminder15 = parsedDateTime.subtract(const Duration(minutes: 15));
    if (reminder15.isAfter(DateTime.now())) {
      await _local.zonedSchedule(
        baseId + 1,
        'Starting Soon',
        'Your session with $counselorName begins in 15 minutes. Get ready!',
        tz.TZDateTime(
          tz.local,
          reminder15.year,
          reminder15.month,
          reminder15.day,
          reminder15.hour,
          reminder15.minute,
        ),
        NotificationDetails(
          android: AndroidNotificationDetails(
            'mindcare_channel',
            'MindCare Notifications',
            channelDescription: 'Wellness reminders',
            importance: Importance.max,
            priority: Priority.high,
            icon: '@drawable/ic_notification',
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: '/profile',
      );
    }

    await _storeInAppNotification(
      title: 'Session Reminder Set',
      body:
          'You will be reminded 30 and 15 minutes before your session with $counselorName.',
      type: 'session_reminder',
      route: '/profile',
    );
  }

  String generateDailyMotivationalMessage([DateTime? date]) {
    final messages = <String>[
      'Small steps still move you forward. Keep going.',
      'You handled hard days before. You can handle today too.',
      'Progress is not always loud. Consistency is powerful.',
      'Give yourself credit for showing up today.',
      'Your pace is valid. Keep building your calm.',
      'Breathe slowly. You are doing better than you think.',
      'One mindful moment can reset your day.',
    ];
    final target = date ?? DateTime.now();
    final dayOfYear = int.parse(DateFormat('D').format(target));
    return messages[dayOfYear % messages.length];
  }

  /// Cancel all scheduled local notifications.
  Future<void> cancelDailyReminders() async {
    await _local.cancel(_morningNotificationId);
    await _local.cancel(_goodnightNotificationId);
    await _local.cancel(_wellbeingPromptNotificationId);
    await _local.cancel(_followUpNotificationId);
    await _local.cancel(_motivationNotificationId);
  }

  /// Returns the next [TZDateTime] for a given hour and minute in local time.
  /// Uses pure-Dart DateTime (no native timezone plugin) — works on all platforms.
  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final now = DateTime.now();
    // Build the target local time for today
    var localTarget = DateTime(now.year, now.month, now.day, hour, minute);
    // If that time has already passed today, schedule for tomorrow
    if (!localTarget.isAfter(now)) {
      localTarget = localTarget.add(const Duration(days: 1));
    }
    // Convert to a TZDateTime using the epoch value of the local DateTime.
    // matchDateTimeComponents will then repeat at the same UTC epoch offset daily,
    // which always corresponds to the correct local clock time.
    return tz.TZDateTime(
      tz.local,
      localTarget.year,
      localTarget.month,
      localTarget.day,
      localTarget.hour,
      localTarget.minute,
    );
  }

  /// Emotional check-in nudge
  Future<void> sendEmotionalCheckIn() async {
    await showLocalNotification(
      title: 'MindCare Check-In',
      body:
          'You haven\'t updated your mood today. A quick check-in helps MindCare AI support you better.',
      type: 'emotional_checkin',
    );
  }

  // ──────────────────────────────────────────────────────────────────────────
  // FR-32: User Events Follow-Up
  // ──────────────────────────────────────────────────────────────────────────

  /// Store a user event for follow-up (exam, trip, birthday, etc.)
  Future<void> saveUserEvent({
    required String title,
    required DateTime eventDate,
    String? notes,
  }) async {
    if (_uid == null) return;
    try {
      await _firestore
          .collection('user_events')
          .doc(_uid)
          .collection('events')
          .add({
            'title': title,
            'eventDate': Timestamp.fromDate(eventDate),
            'notes': notes ?? '',
            'userId': _uid,
            'createdAt': FieldValue.serverTimestamp(),
            'followUpSent': false,
          });

      await _scheduleEventContextNotifications(title, eventDate);
    } catch (e) {
      debugPrint('Save event error: $e');
    }
  }

  Future<void> capturePersonalEventFromText(String message) async {
    final lower = message.toLowerCase();
    String? eventType;
    if (lower.contains('exam')) {
      eventType = 'exam';
    } else if (lower.contains('deadline')) {
      eventType = 'deadline';
    } else if (lower.contains('trip') || lower.contains('travel')) {
      eventType = 'trip';
    }
    if (eventType == null) return;

    final eventDate = _guessEventDateFromText(message);
    final title = eventType[0].toUpperCase() + eventType.substring(1);
    await saveUserEvent(title: title, eventDate: eventDate, notes: message);
  }

  DateTime _guessEventDateFromText(String message) {
    final lower = message.toLowerCase();
    final now = DateTime.now();
    if (lower.contains('tomorrow')) {
      return now.add(const Duration(days: 1));
    }
    if (lower.contains('next week')) {
      return now.add(const Duration(days: 7));
    }
    return now.add(const Duration(days: 3));
  }

  Future<void> _scheduleEventContextNotifications(
    String title,
    DateTime eventDate,
  ) async {
    final reminderAt = eventDate.subtract(const Duration(days: 1));
    final followUpAt = eventDate.add(const Duration(days: 1));
    final now = DateTime.now();

    if (reminderAt.isAfter(now)) {
      final reminderId =
          eventDate.millisecondsSinceEpoch.remainder(100000) + 200000;
      await _local.zonedSchedule(
        reminderId,
        'Upcoming: $title',
        'You have $title soon. Plan a short calming break today.',
        tz.TZDateTime(
          tz.local,
          reminderAt.year,
          reminderAt.month,
          reminderAt.day,
          9,
          0,
        ),
        NotificationDetails(
          android: AndroidNotificationDetails(
            'mindcare_channel',
            'MindCare Notifications',
            channelDescription: 'Wellness reminders',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@drawable/ic_notification',
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    }

    if (followUpAt.isAfter(now)) {
      final followUpId =
          eventDate.millisecondsSinceEpoch.remainder(100000) + 300000;
      await _local.zonedSchedule(
        followUpId,
        'How did $title go?',
        'Share how you felt after $title. MindCare is here to listen.',
        tz.TZDateTime(
          tz.local,
          followUpAt.year,
          followUpAt.month,
          followUpAt.day,
          19,
          0,
        ),
        NotificationDetails(
          android: AndroidNotificationDetails(
            'mindcare_channel',
            'MindCare Notifications',
            channelDescription: 'Wellness reminders',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@drawable/ic_notification',
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    }
  }

  /// Send follow-up for a saved event
  Future<void> sendEventFollowUp(String eventTitle) async {
    await showLocalNotification(
      title: 'How did it go?',
      body:
          'You had "$eventTitle" recently. How are you feeling about it? Share with MindCare AI.',
      type: 'event_followup',
      payload: '/chatbot',
    );
  }

  // ──────────────────────────────────────────────────────────────────────────
  // FR-34: In-App Notification Center
  // ──────────────────────────────────────────────────────────────────────────

  Future<void> _storeInAppNotification({
    required String title,
    required String body,
    required String type,
    String route = '/chatbot',
  }) async {
    if (_uid == null) return;
    try {
      await _firestore
          .collection('notifications')
          .doc(_uid)
          .collection('inbox')
          .add({
            'title': title,
            'body': body,
            'type': type,
            'route': route,
            'isRead': false,
            'createdAt': FieldValue.serverTimestamp(),
          });
    } catch (e) {
      debugPrint('Store notification error: $e');
    }
  }

  /// Stream of in-app notifications for current user
  Stream<QuerySnapshot> getNotificationsStream() {
    if (_uid == null) return const Stream.empty();
    return _firestore
        .collection('notifications')
        .doc(_uid)
        .collection('inbox')
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots();
  }

  /// Today's notifications only.
  Stream<QuerySnapshot> getTodayNotificationsStream() {
    if (_uid == null) return const Stream.empty();
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    return _firestore
        .collection('notifications')
        .doc(_uid)
        .collection('inbox')
        .where(
          'createdAt',
          isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay),
        )
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  /// Count of unread notifications
  Stream<int> getUnreadCountStream() {
    if (_uid == null) return Stream.value(0);
    return _firestore
        .collection('notifications')
        .doc(_uid)
        .collection('inbox')
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snap) => snap.docs.length);
  }

  /// Mark a notification as read
  Future<void> markAsRead(String notificationId) async {
    if (_uid == null) return;
    try {
      await _firestore
          .collection('notifications')
          .doc(_uid)
          .collection('inbox')
          .doc(notificationId)
          .update({'isRead': true});
    } catch (_) {}
  }

  /// Mark all as read
  Future<void> markAllAsRead() async {
    if (_uid == null) return;
    try {
      final batch = _firestore.batch();
      final snap = await _firestore
          .collection('notifications')
          .doc(_uid)
          .collection('inbox')
          .where('isRead', isEqualTo: false)
          .get();
      for (final doc in snap.docs) {
        batch.update(doc.reference, {'isRead': true});
      }
      await batch.commit();
    } catch (_) {}
  }

  /// Delete a notification
  Future<void> deleteNotification(String notificationId) async {
    if (_uid == null) return;
    try {
      await _firestore
          .collection('notifications')
          .doc(_uid)
          .collection('inbox')
          .doc(notificationId)
          .delete();
    } catch (_) {}
  }

  @visibleForTesting
  static List<Map<String, dynamic>> filterTodayInboxForTest({
    required List<Map<String, dynamic>> inbox,
    required DateTime now,
  }) {
    final startOfDay = DateTime(now.year, now.month, now.day);
    return inbox.where((item) {
      final createdAt = item['createdAt'];
      if (createdAt is DateTime) {
        return !createdAt.isBefore(startOfDay);
      }
      if (createdAt is Timestamp) {
        return !createdAt.toDate().isBefore(startOfDay);
      }
      return false;
    }).toList();
  }

  @visibleForTesting
  static int unreadCountForTest(List<Map<String, dynamic>> inbox) {
    return inbox.where((item) => item['isRead'] != true).length;
  }

  @visibleForTesting
  static List<Map<String, dynamic>> markReadForTest({
    required List<Map<String, dynamic>> inbox,
    required String id,
  }) {
    return inbox.map((item) {
      if ((item['id'] as String?) == id) {
        return {...item, 'isRead': true};
      }
      return item;
    }).toList();
  }
}
