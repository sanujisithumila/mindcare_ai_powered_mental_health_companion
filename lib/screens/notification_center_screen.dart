import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:mindcare_ai_powered_mental_health_companion/l10n/app_localizations.dart';
import 'package:mindcare_ai_powered_mental_health_companion/providers/nav_controller.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/notification_service.dart';
import 'package:mindcare_ai_powered_mental_health_companion/utils/localized_entities.dart';

// ============================================================================
// NotificationCenterScreen – FR-34
// ============================================================================
class NotificationCenterScreen extends StatelessWidget {
  const NotificationCenterScreen({super.key});

  static const Color _navy = Color(0xFF0E365E);
  static const Color _teal = Color(0xFF00BFA5);
  static const Color _bg = Color(0xFFF5F9F9);

  IconData _iconForType(String type) {
    switch (type) {
      case 'morning_greeting':
      case 'morning_checkin':
        return Icons.wb_sunny_rounded;
      case 'afternoon_checkin':
        return Icons.wb_twilight_rounded;
      case 'mood_tracking_reminder':
        return Icons.mood_rounded;
      case 'journaling_reminder':
        return Icons.edit_note_rounded;
      case 'booking_confirmation':
      case 'booking_reminder':
        return Icons.calendar_today_rounded;
      case 'tracker_water':
      case 'tracker_exercise':
      case 'tracker_sleep':
      case 'tracker_meditation':
        return Icons.notifications_active_rounded;
      case 'crisis_alert':
      case 'crisis_support':
        return Icons.warning_amber_rounded;
      case 'motivational_prompt':
        return Icons.bolt_rounded;
      case 'goodnight':
        return Icons.nightlight_round;
      case 'emotional_checkin':
        return Icons.favorite_rounded;
      case 'event_followup':
        return Icons.event_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }

  Color _colorForType(String type) {
    switch (type) {
      case 'morning_greeting':
      case 'morning_checkin':
        return Colors.orange;
      case 'afternoon_checkin':
        return Colors.deepOrange;
      case 'mood_tracking_reminder':
        return Colors.teal;
      case 'journaling_reminder':
        return Colors.indigo;
      case 'booking_confirmation':
      case 'booking_reminder':
        return Colors.blue;
      case 'tracker_water':
      case 'tracker_exercise':
      case 'tracker_sleep':
      case 'tracker_meditation':
        return Colors.green;
      case 'crisis_alert':
      case 'crisis_support':
        return Colors.red;
      case 'motivational_prompt':
        return Colors.deepPurple;
      case 'goodnight':
        return Colors.indigo;
      case 'emotional_checkin':
        return Colors.pink;
      case 'event_followup':
        return Colors.teal;
      default:
        return Colors.blueGrey;
    }
  }

  String _normalizeDoctorPrefix(String text) {
    return text
        .replaceAll(RegExp(r'Dr\.\s+Dr\.', caseSensitive: false), 'Dr.')
        .replaceAll(RegExp(r'Dr\s+Dr\s+', caseSensitive: false), 'Dr ');
  }

  String _t(BuildContext context, String en, String si, String ta) {
    final code = Localizations.localeOf(context).languageCode;
    if (code == 'si') return si;
    if (code == 'ta') return ta;
    return en;
  }

  @override
  Widget build(BuildContext context) {
    final svc = NotificationService();
    final l = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: _bg,
      body: Column(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [_navy, _teal],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(22),
                bottomRight: Radius.circular(22),
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        l.notifications,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 110),
                      child: TextButton(
                        onPressed: svc.markAllAsRead,
                        child: Text(
                          l.markAllRead,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: svc.getTodayNotificationsStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: _teal),
                  );
                }

                final docs = snapshot.data?.docs ?? [];

                if (docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.notifications_off_rounded,
                          size: 64,
                          color: Colors.grey.shade300,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l.noNotificationsToday,
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l.newRemindersAppearHere,
                          style: TextStyle(
                            color: Colors.grey.shade400,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 16,
                  ),
                  itemCount: docs.length,
                  itemBuilder: (context, i) {
                    final doc = docs[i];
                    final data = doc.data() as Map<String, dynamic>;
                    final isRead = data['isRead'] == true;
                    final type = data['type'] ?? 'general';
                    final createdAt = (data['createdAt'] as Timestamp?)
                        ?.toDate();
                    final timeLabel = createdAt != null
                        ? _timeAgo(createdAt, l)
                        : '';

                    return Dismissible(
                      key: Key(doc.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        decoration: BoxDecoration(
                          color: Colors.red.shade400,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.delete_rounded,
                          color: Colors.white,
                        ),
                      ),
                      onDismissed: (_) => svc.deleteNotification(doc.id),
                      child: GestureDetector(
                        onTap: () async {
                          await svc.markAsRead(doc.id);
                          if (!context.mounted) return;
                          _handleNotificationTap(context, type);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: isRead ? Colors.white : Colors.teal.shade50,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isRead
                                  ? Colors.grey.shade200
                                  : Colors.teal.shade200,
                              width: 1.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: _colorForType(
                                    type,
                                  ).withValues(alpha: 0.12),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  _iconForType(type),
                                  color: _colorForType(type),
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            _normalizeDoctorPrefix(
                                              localizeKnownNamesInText(
                                                context,
                                                _localizedTitle(
                                                  context,
                                                  l,
                                                  data,
                                                ),
                                              ),
                                            ),
                                            style: TextStyle(
                                              fontWeight: isRead
                                                  ? FontWeight.w500
                                                  : FontWeight.w700,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ),
                                        if (!isRead)
                                          Container(
                                            width: 8,
                                            height: 8,
                                            decoration: const BoxDecoration(
                                              color: Colors.teal,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _normalizeDoctorPrefix(
                                        localizeKnownNamesInText(
                                          context,
                                          _localizedBody(context, l, data),
                                        ),
                                      ),
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: Color(0xFF546E7A),
                                        height: 1.4,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      timeLabel,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey.shade400,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _handleNotificationTap(BuildContext context, String type) {
    final nav = context.read<NavController>();
    switch (type) {
      case 'journaling_reminder':
        Navigator.pushNamed(context, '/write_journal');
        return;
      case 'mood_tracking_reminder':
      case 'morning_greeting':
      case 'morning_checkin':
      case 'afternoon_checkin':
      case 'goodnight':
      case 'emotional_checkin':
        nav.goHome();
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        }
        return;
      case 'booking_confirmation':
      case 'booking_reminder':
        nav.goBooking();
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        }
        return;
      case 'motivational_prompt':
      default:
        nav.goChatbot();
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        }
    }
  }

  String _timeAgo(DateTime dt, AppLocalizations l) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return l.justNow;
    if (diff.inMinutes < 60) return '${diff.inMinutes}${l.minutesAgoShort}';
    if (diff.inHours < 24) return '${diff.inHours}${l.hoursAgoShort}';
    if (diff.inDays < 7) return '${diff.inDays}${l.daysAgoShort}';
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  String _localizedTitle(
    BuildContext context,
    AppLocalizations l,
    Map<String, dynamic> data,
  ) {
    final type = (data['type'] as String?) ?? 'general';
    final nameSuffix = _firstNameSuffix(data);
    switch (type) {
      case 'morning_greeting':
      case 'morning_checkin':
        return '${l.notificationMorningGreetingTitle}$nameSuffix';
      case 'afternoon_checkin':
        return '${l.notificationAfternoonCheckinTitle}$nameSuffix';
      case 'mood_tracking_reminder':
        return l.notificationMoodReminderTitle;
      case 'journaling_reminder':
        return l.notificationJournalReminderTitle;
      case 'goodnight':
        return '${l.notificationGoodnightTitle}$nameSuffix';
      case 'motivational_prompt':
        return l.notificationMotivationTitle;
      case 'tracker_water':
        return l.notificationWaterReminderTitle;
      case 'tracker_exercise':
        return l.notificationExerciseReminderTitle;
      case 'tracker_sleep':
        return l.notificationSleepReminderTitle;
      case 'tracker_meditation':
        return l.notificationMeditationReminderTitle;
      case 'booking_reminder':
        return l.notificationBookingReminderTitle;
      case 'booking_confirmation':
        return _t(
          context,
          'Booking Confirmed',
          'වෙන්කරවා ගැනීම තහවුරුයි',
          'முன்பதிவு உறுதி செய்யப்பட்டது',
        );
      case 'emotional_checkin':
        return _t(
          context,
          'Wellbeing Check Complete',
          'යහපැවැත්ම පරීක්ෂාව සම්පූර්ණයි',
          'நலச் சரிபார்ப்பு முடிந்தது',
        );
      case 'questionnaire_reminder':
        return _t(
          context,
          'Wellbeing Check-In Ready',
          'යහපැවැත්ම පරීක්ෂාව සූදානම්',
          'நலச் சரிபார்ப்பு தயாராக உள்ளது',
        );
      case 'event_followup':
        return _t(context, 'How did it go?', 'කොහොම ගියාද?', 'எப்படி சென்றது?');
      default:
        return (data['title'] as String?) ?? l.notifications;
    }
  }

  String _localizedBody(
    BuildContext context,
    AppLocalizations l,
    Map<String, dynamic> data,
  ) {
    final type = (data['type'] as String?) ?? 'general';
    final namePrefix = _firstNamePrefix(data);
    switch (type) {
      case 'morning_greeting':
      case 'morning_checkin':
        return '$namePrefix${l.notificationMorningGreetingBody}';
      case 'afternoon_checkin':
        return '$namePrefix${l.notificationAfternoonCheckinBody}';
      case 'mood_tracking_reminder':
        return l.notificationMoodReminderBody;
      case 'journaling_reminder':
        return l.notificationJournalReminderBody;
      case 'goodnight':
        return '$namePrefix${l.notificationGoodnightBody}';
      case 'motivational_prompt':
        return l.notificationMotivationBody;
      case 'tracker_water':
        return l.notificationWaterReminderBody;
      case 'tracker_exercise':
        return l.notificationExerciseReminderBody;
      case 'tracker_sleep':
        return l.notificationSleepReminderBody;
      case 'tracker_meditation':
        return l.notificationMeditationReminderBody;
      case 'booking_reminder':
        return l.notificationBookingReminderBody;
      case 'booking_confirmation':
        return _t(
          context,
          'Your counseling session booking is confirmed.',
          'ඔබගේ උපදේශන සැසි වෙන් කිරීම තහවුරු කර ඇත.',
          'உங்கள் ஆலோசனை அமர்வு முன்பதிவு உறுதிசெய்யப்பட்டது.',
        );
      case 'emotional_checkin':
        return _t(
          context,
          'Great job! Your responses help MindCare AI personalize your experience.',
          'අගෙයි! ඔබගේ පිළිතුරු MindCare AI අත්දැකීම පෞද්ගලීකරණය කිරීමට උපකාරී වේ.',
          'அருமை! உங்கள் பதில்கள் MindCare AI அனுபவத்தை தனிப்பயனாக்க உதவுகின்றன.',
        );
      case 'questionnaire_reminder':
        return _t(
          context,
          'Your check-in questionnaire is ready. Please complete it to track your progress.',
          'ඔබගේ පරීක්ෂණ ප්‍රශ්නාවලිය සූදානම්. කරුණාකර එය සම්පූර්ණ කර ඔබගේ ප්‍රගතිය සොයා බලන්න.',
          'உங்கள் சரிபார்ப்பு கேள்வித்தாள் தயாராக உள்ளது. உங்கள் முன்னேற்றத்தை கண்காணிக்க தயவுசெய்து அதை பூர்த்தி செய்யவும்.',
        );
      case 'event_followup':
        return _t(
          context,
          'Share how your event went and how you felt.',
          'ඔබගේ நிகழ்வு කොහොම ගියාද සහ ඔබට කෙසේ දැනුණද බෙදාගන්න.',
          'உங்கள் நிகழ்வு எப்படி சென்றது மற்றும் நீங்கள் எப்படி உணர்ந்தீர்கள் என்பதை பகிரவும்.',
        );
      default:
        return (data['body'] as String?) ?? '';
    }
  }

  String _firstNameSuffix(Map<String, dynamic> data) {
    final name = _extractFirstName(data);
    if (name == null || name.isEmpty) return '';
    return ', $name';
  }

  String _firstNamePrefix(Map<String, dynamic> data) {
    final name = _extractFirstName(data);
    if (name == null || name.isEmpty) return '';
    return '$name, ';
  }

  String? _extractFirstName(Map<String, dynamic> data) {
    final fromPayload = (data['firstName'] as String?)?.trim();
    if (fromPayload != null && fromPayload.isNotEmpty) {
      return fromPayload.split(' ').first;
    }

    final rawTitle = (data['title'] as String?)?.trim() ?? '';
    final commaMatch = RegExp(r',\s*([^,!?]+)').firstMatch(rawTitle);
    if (commaMatch != null) {
      final candidate = commaMatch.group(1)?.trim();
      if (candidate != null && candidate.isNotEmpty) {
        return candidate.split(' ').first;
      }
    }

    return null;
  }
}
