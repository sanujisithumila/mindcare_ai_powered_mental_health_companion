import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/therapist_model.dart';
import '../../components/shared/booking_stepper.dart';
import '../../providers/nav_controller.dart';
import 'jitsi_call_screen.dart';

/// Booking confirmation  Step 3 of the 3-phase booking flow.
class BookingConfirmationScreen extends StatelessWidget {
  final Therapist therapist;
  final DateTime selectedDate;
  final String selectedTime;
  final String jitsiRoomId;
  final String bookingId;

  const BookingConfirmationScreen({
    super.key,
    required this.therapist,
    required this.selectedDate,
    required this.selectedTime,
    this.jitsiRoomId = '',
    this.bookingId = '',
  });

  static const Color _navy = Color(0xFF0E365E);
  static const Color _teal = Color(0xFF00BFA5);

  String get _counselorName {
    final name = therapist.name.trim();
    return name.isEmpty ? 'Counselor' : name;
  }

  String _t(BuildContext context, String en, String si, String ta) {
    final code = Localizations.localeOf(context).languageCode;
    if (code == 'si') return si;
    if (code == 'ta') return ta;
    return en;
  }

  @override
  Widget build(BuildContext context) {
    final sessionStart = _sessionStartDateTime(selectedDate, selectedTime);
    final joinOpensAt = sessionStart.subtract(const Duration(minutes: 30));
    final joinClosesAt = sessionStart.add(const Duration(minutes: 15));
    final now = DateTime.now();
    final canJoinNow = now.isAfter(joinOpensAt) && now.isBefore(joinClosesAt);

    return Scaffold(
      backgroundColor: const Color(0xFFFFFCF5),
      appBar: AppBar(
        title: Text(
          _t(
            context,
            'Booking Confirmed',
            'වෙන්කරවා ගැනීම තහවුරුයි',
            'முன்பதிவு உறுதி செய்யப்பட்டது',
          ),
          style: const TextStyle(
            color: _navy,
            fontWeight: FontWeight.w600,
            fontSize: 17,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          BookingStepper(currentStep: 3),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
              child: Column(
                children: [
                  _SuccessBanner(therapistName: _counselorName),
                  const SizedBox(height: 16),
                  _SectionCard(
                    title: _t(
                      context,
                      'Appointment Details',
                      'හමුවීම් විස්තර',
                      'அப்பாயிண்ட்‌மேண்ட் விவரங்கள்',
                    ),
                    child: Column(
                      children: [
                        _DetailRow(
                          icon: Icons.person_outline_rounded,
                          label: _t(context, 'Counselor', 'උපදේශක', 'ஆலோசகர்'),
                          value: _counselorName,
                        ),
                        const _Divider(),
                        _DetailRow(
                          icon: Icons.psychology_outlined,
                          label: _t(
                            context,
                            'Specialization',
                            'විශේෂත්වය',
                            'சிறப்பு துறை',
                          ),
                          value: therapist.specialization,
                        ),
                        const _Divider(),
                        _DetailRow(
                          icon: Icons.calendar_today_rounded,
                          label: _t(context, 'Date', 'දිනය', 'தேதி'),
                          value: _formatDate(selectedDate),
                        ),
                        const _Divider(),
                        _DetailRow(
                          icon: Icons.access_time_rounded,
                          label: _t(context, 'Time', 'වේලාව', 'நேரம்'),
                          value: selectedTime,
                        ),
                        const _Divider(),
                        _DetailRow(
                          icon: Icons.payments_outlined,
                          label: _t(context, 'Fee', 'ගාස්තුව', 'கட்டணம்'),
                          value:
                              'LKR ${therapist.consultationFee.toStringAsFixed(2)}',
                        ),
                        const _Divider(),
                        _DetailRow(
                          icon: Icons.video_call_rounded,
                          label: _t(
                            context,
                            'Session Type',
                            'සැසි වර්ගය',
                            'அமர்வு வகை',
                          ),
                          value: _t(
                            context,
                            'Jitsi Meet Video Call',
                            'Jitsi Meet වීඩියෝ ඇමතුම',
                            'Jitsi Meet வீடியோ அழைப்பு',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _SectionCard(
                    title: _t(
                      context,
                      'Video Session',
                      'වීඩියෝ සැසිය',
                      'வீடியோ அமர்வு',
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F5F3),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: _teal.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.videocam_rounded,
                                  color: _teal,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _t(
                                        context,
                                        'Jitsi Meet',
                                        'Jitsi Meet',
                                        'Jitsi Meet',
                                      ),
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: _navy,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      jitsiRoomId.isNotEmpty
                                          ? '${_t(context, 'Room', 'කාමරය', 'அறை')}: $jitsiRoomId'
                                          : _t(
                                              context,
                                              'Session room will be ready at the scheduled time',
                                              'සැසි කාමරය නියමිත වේලාවේදී සූදානම් වේ',
                                              'அமர்வு அறை திட்டமிட்ட நேரத்தில் தயாராகும்',
                                            ),
                                      style: TextStyle(
                                        color: jitsiRoomId.isNotEmpty
                                            ? _teal
                                            : Colors.grey,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (jitsiRoomId.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: canJoinNow
                                  ? () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => JitsiCallScreen(
                                          roomId: jitsiRoomId,
                                          counselorName: _counselorName,
                                        ),
                                      ),
                                    )
                                  : null,
                              icon: const Icon(
                                Icons.video_call_rounded,
                                color: Colors.white,
                              ),
                              label: Text(
                                canJoinNow
                                    ? _t(
                                        context,
                                        'Join Session Now',
                                        'දැන් සැසියට එක්වන්න',
                                        'இப்போது அமர்வில் சேரவும்',
                                      )
                                    : '${_t(context, 'Join opens at', 'එක්වීම විවෘත වන්නේ', 'சேர்வு திறக்கும் நேரம்')} ${DateFormat('hh:mm a').format(joinOpensAt)}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: canJoinNow
                                    ? _teal
                                    : Colors.grey.shade400,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 10),
                        Text(
                          _t(
                            context,
                            'You can also join from "My Sessions" in your profile at the scheduled time.',
                            'ඔබට නියමිත වේලාවේදී ඔබේ පැතිකඩේ "My Sessions" හරහාද එක්විය හැක.',
                            'நீங்கள் திட்டமிட்ட நேரத்தில் உங்கள் சுயவிவரத்தின் "My Sessions" வழியாகவும் சேரலாம்.',
                          ),
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _teal,
                      side: const BorderSide(color: _teal),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      minimumSize: const Size(double.infinity, 56),
                    ),
                    onPressed: () {
                      context.read<NavController>().goToMySessionsSection();
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        '/main',
                        (_) => false,
                      );
                    },
                    child: const Text(
                      'Return to My Sessions',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  DateTime _sessionStartDateTime(DateTime date, String timeString) {
    try {
      final parsedTime = DateFormat('hh:mm a').parse(timeString);
      return DateTime(
        date.year,
        date.month,
        date.day,
        parsedTime.hour,
        parsedTime.minute,
      );
    } catch (_) {
      return date;
    }
  }
}

class _SuccessBanner extends StatelessWidget {
  final String therapistName;
  const _SuccessBanner({required this.therapistName});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: Color(0xFFE8F5F3),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_rounded,
              size: 38,
              color: Color(0xFF00BFA5),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Appointment Booked!',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0E365E),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'With $therapistName',
            style: const TextStyle(color: Colors.grey, fontSize: 15),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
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
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0E365E),
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF00BFA5), size: 20),
          const SizedBox(width: 14),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 13, color: Colors.grey),
                ),
                Flexible(
                  child: Text(
                    value,
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF0E365E),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) =>
      const Divider(height: 1, color: Color(0xFFF0F0F0));
}
