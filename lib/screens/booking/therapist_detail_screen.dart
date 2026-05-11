// ============================================================================
// TherapistDetailScreen
// Phase 2 of the 3-step booking flow: counsellor profile + slot selection.
// ============================================================================

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../models/therapist_model.dart';
import '../../components/shared/booking_stepper.dart';
import '../../services/booking_service.dart';
import 'payment_screen.dart';

class TherapistDetailScreen extends StatefulWidget {
  final Therapist therapist;
  const TherapistDetailScreen({super.key, required this.therapist});
  @override
  State<TherapistDetailScreen> createState() => _TherapistDetailScreenState();
}

class _TherapistDetailScreenState extends State<TherapistDetailScreen> {
  static const Color _navy = Color(0xFF0E365E);
  static const Color _teal = Color(0xFF00BFA5);

  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  String? _selectedTime;
  Set<String> _bookedSlots = <String>{};
  bool _loadingSlots = false;
  bool _hasPersonalConflict = false;
  bool _checkingPersonalConflict = false;

  static const List<String> _defaultSlots = [
    '08:00 AM',
    '09:00 AM',
    '09:45 AM',
    '10:30 AM',
    '11:15 AM',
    '12:00 PM',
    '01:00 PM',
    '02:00 PM',
    '02:45 PM',
    '03:30 PM',
    '04:15 PM',
    '05:00 PM',
    '05:45 PM',
    '06:30 PM',
    '07:15 PM',
    '08:00 PM',
  ];

  bool _isBeforeToday(DateTime day) {
    final now = DateTime.now();
    final onlyDay = DateTime(day.year, day.month, day.day);
    final today = DateTime(now.year, now.month, now.day);
    return onlyDay.isBefore(today);
  }

  bool _isDayEnabled(DateTime day) {
    const map = {
      1: 'Mon',
      2: 'Tue',
      3: 'Wed',
      4: 'Thu',
      5: 'Fri',
      6: 'Sat',
      7: 'Sun',
    };
    final abbr = map[day.weekday];
    return widget.therapist.availableDays.contains(abbr);
  }

  bool get _canContinue => _selectedDay != null && _selectedTime != null;

  Future<void> _checkPersonalConflictForSelection() async {
    if (_selectedDay == null || _selectedTime == null) return;
    setState(() => _checkingPersonalConflict = true);
    try {
      final hasConflict = await BookingService().hasUserBookingConflict(
        sessionDate: _selectedDay!,
        sessionTime: _selectedTime!,
      );
      if (!mounted) return;
      setState(() => _hasPersonalConflict = hasConflict);
    } catch (_) {
      if (!mounted) return;
      setState(() => _hasPersonalConflict = false);
    } finally {
      if (mounted) setState(() => _checkingPersonalConflict = false);
    }
  }

  Future<void> _loadBookedSlots(DateTime day) async {
    setState(() => _loadingSlots = true);
    try {
      final slots = await BookingService().getBookedSlotsForDay(
        counselorId: widget.therapist.id,
        sessionDate: day,
      );
      if (!mounted) return;
      setState(() {
        _bookedSlots = slots;
        if (_selectedTime != null && _bookedSlots.contains(_selectedTime)) {
          _selectedTime = null;
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _bookedSlots = <String>{});
    } finally {
      if (mounted) setState(() => _loadingSlots = false);
    }
  }

  bool _isSlotInFutureForSelectedDay(String slot) {
    if (_selectedDay == null) return true;
    final day = _selectedDay!;
    final today = DateTime.now();
    final selectedOnlyDay = DateTime(day.year, day.month, day.day);
    final todayOnlyDay = DateTime(today.year, today.month, today.day);
    if (!selectedOnlyDay.isAtSameMomentAs(todayOnlyDay)) return true;

    try {
      final parsed = DateFormat('hh:mm a').parse(slot);
      final slotDateTime = DateTime(
        day.year,
        day.month,
        day.day,
        parsed.hour,
        parsed.minute,
      );
      return slotDateTime.isAfter(today);
    } catch (_) {
      return true;
    }
  }

  String _t(String en, String si, String ta) {
    final code = Localizations.localeOf(context).languageCode;
    if (code == 'si') return si;
    if (code == 'ta') return ta;
    return en;
  }

  String _localizedName() {
    final lang = Localizations.localeOf(context).languageCode;
    if (lang == 'si' && widget.therapist.nameSi.trim().isNotEmpty) {
      return widget.therapist.nameSi.trim();
    }
    if (lang == 'ta' && widget.therapist.nameTa.trim().isNotEmpty) {
      return widget.therapist.nameTa.trim();
    }
    return widget.therapist.name;
  }

  String _localizedSpecialization() {
    final lang = Localizations.localeOf(context).languageCode;
    if (lang == 'si' && widget.therapist.specializationSi.trim().isNotEmpty) {
      return widget.therapist.specializationSi.trim();
    }
    if (lang == 'ta' && widget.therapist.specializationTa.trim().isNotEmpty) {
      return widget.therapist.specializationTa.trim();
    }
    return widget.therapist.specialization;
  }

  String _localizedDescription() {
    final lang = Localizations.localeOf(context).languageCode;
    if (lang == 'si' && widget.therapist.descriptionSi.trim().isNotEmpty) {
      return widget.therapist.descriptionSi.trim();
    }
    if (lang == 'ta' && widget.therapist.descriptionTa.trim().isNotEmpty) {
      return widget.therapist.descriptionTa.trim();
    }
    return widget.therapist.description;
  }

  List<String> _localizedApproaches() {
    final lang = Localizations.localeOf(context).languageCode;
    if (lang == 'si' && widget.therapist.approachesSi.isNotEmpty) {
      return widget.therapist.approachesSi;
    }
    if (lang == 'ta' && widget.therapist.approachesTa.isNotEmpty) {
      return widget.therapist.approachesTa;
    }
    return widget.therapist.approaches;
  }

  List<String> _localizedLanguages() {
    final lang = Localizations.localeOf(context).languageCode;
    if (lang == 'si' && widget.therapist.languagesSi.isNotEmpty) {
      return widget.therapist.languagesSi;
    }
    if (lang == 'ta' && widget.therapist.languagesTa.isNotEmpty) {
      return widget.therapist.languagesTa;
    }
    return widget.therapist.languages;
  }

  List<String> _localizedAvailableDays() {
    final lang = Localizations.localeOf(context).languageCode;
    if (lang == 'si' && widget.therapist.availableDaysSi.isNotEmpty) {
      return widget.therapist.availableDaysSi;
    }
    if (lang == 'ta' && widget.therapist.availableDaysTa.isNotEmpty) {
      return widget.therapist.availableDaysTa;
    }
    return widget.therapist.availableDays;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFCF5),
      appBar: AppBar(
        title: Text(
          _t(
            'Book a Session',
            'වාරයක් වෙන් කරන්න',
            'அமர்வை முன்பதிவு செய்யவும்',
          ),
          style: TextStyle(
            color: _navy,
            fontWeight: FontWeight.w600,
            fontSize: 17,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: _navy),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          BookingStepper(currentStep: 1),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildProfileBanner(),
                  const SizedBox(height: 16),
                  _buildSection(
                    title: _t('About', 'විස්තරය', 'விவரம்'),
                    child: Text(
                      _localizedDescription(),
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.grey,
                        height: 1.6,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildSection(
                    title: _t(
                      'Therapeutic Approaches',
                      'චිකිත්සක ක්‍රම',
                      'சிகிச்சை முறைகள்',
                    ),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: _localizedApproaches()
                          .map((a) => _approachChip(a))
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildSection(
                    title: _t('Languages', 'භාෂා', 'மொழிகள்'),
                    child: Wrap(
                      spacing: 8,
                      children: _localizedLanguages()
                          .map(
                            (l) => Chip(
                              label: Text(
                                l,
                                style: const TextStyle(fontSize: 12),
                              ),
                              backgroundColor: const Color(0xFFEEF2F7),
                              side: BorderSide.none,
                            ),
                          )
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildSection(
                    title: _t(
                      'Select a Date',
                      'දිනයක් තෝරන්න',
                      'தேதியைத் தேர்ந்தெடுக்கவும்',
                    ),
                    child: _buildCalendar(),
                  ),
                  const SizedBox(height: 16),
                  if (_selectedDay != null)
                    _buildSection(
                      title: _t(
                        'Available Time Slots',
                        'ලබා ගත හැකි වේලාවන්',
                        'கிடைக்கும் நேரங்கள்',
                      ),
                      child: _buildTimeSlots(),
                    ),
                  if (_hasPersonalConflict) ...[
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF4E5),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFFFCC80)),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.warning_amber_rounded,
                            color: Color(0xFF8A4B00),
                            size: 18,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'You already have a session scheduled at this time. Please choose a different time slot.',
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF8A4B00),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  _buildSection(
                    title: _t('Available Days', 'ලබා ගත හැකි දින', 'கிடைக்கும் நாட்கள்'),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: _localizedAvailableDays()
                          .map(
                            (day) => Chip(
                              label: Text(
                                day,
                                style: const TextStyle(fontSize: 12),
                              ),
                              backgroundColor: const Color(0xFFEEF2F7),
                              side: BorderSide.none,
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: ElevatedButton(
            onPressed:
                (_canContinue &&
                    !_checkingPersonalConflict &&
                    !_hasPersonalConflict)
                ? _onContinue
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: _teal,
              disabledBackgroundColor: Colors.grey.shade300,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              padding: const EdgeInsets.symmetric(vertical: 16),
              elevation: 0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.payment_rounded,
                  color: Colors.white,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  _t(
                    'Continue to Payment',
                    'ගෙවීමට ඉදිරියට යන්න',
                    'கட்டணத்திற்கு தொடரவும்',
                  ),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileBanner() {
    final t = widget.therapist;
    final initials = _localizedName()
        .split(' ')
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0])
        .join();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF4FFFC), Color(0xFFEDF7FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFCEEAE4)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(
                colors: [_navy, Color(0xFF1A6891)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: t.imageUrl.isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.network(
                      t.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _initialsWidget(initials),
                    ),
                  )
                : _initialsWidget(initials),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        _localizedName(),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _navy,
                        ),
                      ),
                    ),
                    if (t.isVerified) ...[
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.verified_rounded,
                        color: _teal,
                        size: 18,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  _localizedSpecialization(),
                  style: const TextStyle(
                    fontSize: 13,
                    color: _teal,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (t.licenseNumber.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    _t(
                      'Lic: ${t.licenseNumber}',
                      'බලපත්‍ර අංකය: ${t.licenseNumber}',
                      'உரிமம்: ${t.licenseNumber}',
                    ),
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
                const SizedBox(height: 6),
                Row(
                  children: [
                    ...List.generate(5, (i) {
                      if (i < t.rating.floor()) {
                        return const Icon(
                          Icons.star_rounded,
                          color: Color(0xFFFFC107),
                          size: 14,
                        );
                      }
                      if (i == t.rating.floor() && t.rating % 1 >= 0.5) {
                        return const Icon(
                          Icons.star_half_rounded,
                          color: Color(0xFFFFC107),
                          size: 14,
                        );
                      }
                      return const Icon(
                        Icons.star_outline_rounded,
                        color: Color(0xFFE0E0E0),
                        size: 14,
                      );
                    }),
                    const SizedBox(width: 4),
                    Text(
                      t.rating > 0
                          ? '${t.rating} (${t.reviews})'
                          : _t('New', 'අලුත්', 'புதியது'),
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  children: [
                    _infoChip(
                      Icons.work_outline_rounded,
                      _t(
                        '${t.experience} yrs exp',
                        '${t.experience} වසර පළපුරුද්ද',
                        '${t.experience} ஆண்டுகள் அனுபவம்',
                      ),
                    ),
                    _infoChip(
                      Icons.schedule_rounded,
                      _t('15 min', 'මිනිත්තු 15', '15 நிமிடங்கள்'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _initialsWidget(String text) => Center(
    child: Text(
      text,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 28,
        fontWeight: FontWeight.bold,
      ),
    ),
  );

  Widget _buildCalendar() {
    return TableCalendar(
      firstDay: DateTime.now(),
      lastDay: DateTime.now().add(const Duration(days: 90)),
      focusedDay: _focusedDay,
      locale: Localizations.localeOf(context).languageCode,
      selectedDayPredicate: (d) => isSameDay(d, _selectedDay),
      enabledDayPredicate: (d) => _isDayEnabled(d) && !_isBeforeToday(d),
      onDaySelected: (selected, focused) {
        if (!_isDayEnabled(selected)) return;
        setState(() {
          _selectedDay = selected;
          _focusedDay = focused;
          _selectedTime = null;
        });
        _loadBookedSlots(selected);
      },
      calendarStyle: CalendarStyle(
        selectedDecoration: const BoxDecoration(
          color: _teal,
          shape: BoxShape.circle,
        ),
        todayDecoration: BoxDecoration(
          color: Colors.transparent,
          shape: BoxShape.circle,
          border: Border.all(color: _teal, width: 2),
        ),
        todayTextStyle: const TextStyle(
          color: _teal,
          fontWeight: FontWeight.bold,
        ),
        disabledTextStyle: const TextStyle(color: Color(0xFFCCCCCC)),
      ),
      headerStyle: const HeaderStyle(
        formatButtonVisible: false,
        titleCentered: true,
        titleTextStyle: TextStyle(
          fontWeight: FontWeight.w600,
          color: _navy,
          fontSize: 14,
        ),
        leftChevronIcon: Icon(Icons.chevron_left_rounded, color: _navy),
        rightChevronIcon: Icon(Icons.chevron_right_rounded, color: _navy),
      ),
    );
  }

  Widget _buildTimeSlots() {
    final visibleSlots = _defaultSlots
        .where(_isSlotInFutureForSelectedDay)
        .toList(growable: false);

    if (_loadingSlots) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }

    if (visibleSlots.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFF6F8FA),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          _t(
            'No future slots available for today. Please pick another date.',
            'අද සඳහා ඉදිරියේදී ඇති වේලාවන් නැත. කරුණාකර වෙනත් දිනයක් තෝරන්න.',
            'இன்றைக்கு கிடைக்கும் நேரங்கள் இல்லை. தயவுசெய்து வேறு தேதியைத் தேர்ந்தெடுக்கவும்.',
          ),
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 2.6,
      ),
      itemCount: visibleSlots.length,
      itemBuilder: (context, i) {
        final slot = visibleSlots[i];
        final isBooked = _bookedSlots.contains(slot);
        final selected = slot == _selectedTime;
        return GestureDetector(
          onTap: isBooked
              ? null
              : () async {
                  setState(() {
                    _selectedTime = slot;
                    _hasPersonalConflict = false;
                  });
                  await _checkPersonalConflictForSelection();
                },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isBooked
                  ? const Color(0xFFE9ECEF)
                  : selected
                  ? _teal
                  : Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isBooked
                    ? const Color(0xFFCED4DA)
                    : selected
                    ? _teal
                    : Colors.grey.shade300,
              ),
            ),
            child: Text(
              isBooked
                  ? '$slot\n${_t('Booked', 'වෙන් කර ඇත', 'முன்பதிவு செய்யப்பட்டது')}'
                  : slot,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: isBooked ? 10 : 12,
                fontWeight: FontWeight.w500,
                color: isBooked
                    ? Colors.grey.shade600
                    : selected
                    ? Colors.white
                    : _navy,
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _onContinue() async {
    if (_selectedDay == null || _selectedTime == null) return;

    final alreadyBookedSameCounselor = await BookingService()
        .hasUserCounselorBookingOnDate(
          counselorId: widget.therapist.id,
          sessionDate: _selectedDay!,
        );
    if (!mounted) return;

    if (alreadyBookedSameCounselor) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _t(
              'You can only book this counselor once per day. Please choose another counselor or date.',
              'මෙම උපදේශකයාට දිනකට වරක් පමණක් වෙන් කළ හැක. කරුණාකර වෙනත් උපදේශකයෙක් හෝ දිනයක් තෝරන්න.',
              'இந்த ஆலோசகரை ஒரு நாளுக்கு ஒருமுறை மட்டுமே முன்பதிவு செய்யலாம். வேறு ஆலோசகர் அல்லது தேதியைத் தேர்ந்தெடுக்கவும்.',
            ),
          ),
          backgroundColor: const Color(0xFFC62828),
        ),
      );
      return;
    }

    final hasConflict = await BookingService().hasUserBookingConflict(
      sessionDate: _selectedDay!,
      sessionTime: _selectedTime!,
    );
    if (!mounted) return;

    if (hasConflict) {
      setState(() => _hasPersonalConflict = true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _t(
              'You already have a session scheduled at this time. Please choose a different time slot.',
              'ඔබට මේ වේලාවේ දැනටමත් වාරයක් සැලසුම් කර ඇත. කරුණාකර වෙනත් වේලාවක් තෝරන්න.',
              'இந்த நேரத்தில் உங்களுக்கு ஏற்கனவே ஒரு அமர்வு திட்டமிடப்பட்டுள்ளது. வேறு நேரத்தைத் தேர்ந்தெடுக்கவும்.',
            ),
          ),
          backgroundColor: const Color(0xFFC62828),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentScreen(
          therapist: widget.therapist,
          selectedDate: _selectedDay!,
          selectedTime: _selectedTime!,
        ),
      ),
    );
  }

  Widget _buildSection({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFDFEFF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2EEF5)),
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
              fontWeight: FontWeight.w600,
              color: _navy,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _approachChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5F3),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF00BFA5).withValues(alpha: 0.3),
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          color: Color(0xFF00695C),
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF2F7),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: _navy),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(fontSize: 11, color: _navy)),
        ],
      ),
    );
  }
}
