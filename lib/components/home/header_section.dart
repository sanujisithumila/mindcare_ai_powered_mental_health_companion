import 'package:flutter/material.dart';
import 'package:mindcare_ai_powered_mental_health_companion/components/shared/mascot_video_avatar.dart';
import 'package:mindcare_ai_powered_mental_health_companion/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../providers/mood_provider.dart';
import '../../providers/nav_controller.dart';
import '../../providers/user_provider.dart';
import '../../utils/localized_entities.dart';

class HeaderSection extends StatefulWidget {
  final String displayedMotivation;

  const HeaderSection({super.key, required this.displayedMotivation});

  @override
  State<HeaderSection> createState() => _HeaderSectionState();
}

class _HeaderSectionState extends State<HeaderSection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _botPulseCtrl;

  @override
  void initState() {
    super.initState();
    _botPulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
      lowerBound: 0.95,
      upperBound: 1.05,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _botPulseCtrl.dispose();
    super.dispose();
  }

  String _getGreeting(AppLocalizations l) {
    final hour = DateTime.now().hour;
    if (hour >= 6 && hour < 12) return '${l.goodMorning},';
    if (hour >= 12 && hour < 15) return '${l.goodAfternoon},';
    if (hour >= 15 && hour < 18) return '${l.goodEvening},';
    return '${l.goodNight},';
  }

  String _getReflectionLabel(AppLocalizations l) {
    final hour = DateTime.now().hour;
    if (hour >= 6 && hour < 12) return l.morningReflection;
    if (hour >= 12 && hour < 15) return l.afternoonReflection;
    if (hour >= 15 && hour < 18) return l.eveningReflection;
    return l.nightReflection;
  }

  String _getReflectionEmoji() {
    final hour = DateTime.now().hour;
    if (hour >= 6 && hour < 12) return '🌅';
    if (hour >= 12 && hour < 15) return '☀️';
    if (hour >= 15 && hour < 18) return '🌇';
    return '🌙';
  }

  _MoodStatus _computeMoodStatus(MoodProvider moodProvider) {
    final mood = moodProvider.todayMood;
    if (mood == null) return _MoodStatus.noData;
    if (mood.rating >= 4) return _MoodStatus.improving;
    if (mood.rating <= 2) return _MoodStatus.declining;
    return _MoodStatus.stable;
  }

  void _showCrisisHelp(BuildContext context) {
    showDialog(context: context, builder: (_) => const _CrisisHelpDialog());
  }

  String _t(BuildContext context, String en, String si, String ta) {
    final code = Localizations.localeOf(context).languageCode;
    if (code == 'si') return si;
    if (code == 'ta') return ta;
    return en;
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Consumer2<UserProvider, MoodProvider>(
      builder: (context, userProvider, moodProvider, child) {
        final name = userProvider.user?.fullName ?? localizations.friend;
        final localizedName = localizePersonName(context, name);
        final firstName = localizedName.trim().isEmpty
            ? localizations.friend
            : localizedName.trim().split(' ').first;
        final status = _computeMoodStatus(moodProvider);

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0E365E), Color(0xFF00BFA5)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(28),
              bottomRight: Radius.circular(28),
            ),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${_getGreeting(localizations)}\n$firstName',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: GestureDetector(
                          onTap: () => Navigator.pushNamed(
                            context,
                            '/notification_center',
                          ),
                          child: const Icon(
                            Icons.notifications_none,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      GestureDetector(
                        onTap: () => context.read<NavController>().goChatbot(),
                        child: ScaleTransition(
                          scale: _botPulseCtrl,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                padding: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.20),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.45),
                                  ),
                                ),
                                child: const MascotVideoAvatar(size: 32),
                              ),
                              const SizedBox(height: 2),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.28),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  'TALK',
                                  style: TextStyle(
                                    color: Color(0xFF0E365E),
                                    fontSize: 8,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.7,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(status.icon, color: status.color, size: 18),
                  const SizedBox(width: 6),
                  RichText(
                    text: TextSpan(
                      text: _t(context, 'Mood: ', 'මනෝභාවය: ', 'மனநிலை: '),
                      style: TextStyle(color: status.color, fontSize: 13),
                      children: [
                        TextSpan(
                          text: status.label(context),
                          style: TextStyle(
                            color: status.color,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: Color(0xFF4EE2CE),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.lightbulb_outline,
                        color: Colors.white,
                        size: 15,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            localizations.dailyInspiration,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          Text(
                            widget.displayedMotivation,
                            style: const TextStyle(
                              color: Color(0xFFE6FAF6),
                              fontSize: 14,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        _getReflectionEmoji(),
                        style: const TextStyle(fontSize: 12),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _getReflectionLabel(localizations),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => _showCrisisHelp(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEF5350).withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFFEF5350).withValues(alpha: 0.5),
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(
                            localizations.crisisHelp,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(width: 5),
                          Icon(
                            Icons.emergency_rounded,
                            color: Colors.white,
                            size: 12,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CrisisHelpDialog extends StatelessWidget {
  const _CrisisHelpDialog();

  String _normalizePhoneNumber(String raw) {
    var value = raw.trim();
    if (value.startsWith('tel:')) {
      value = value.substring(4);
    }
    return value.replaceAll(RegExp(r'[^0-9+]'), '');
  }

  Future<void> _call(BuildContext context, _Helpline h) async {
    final number = _normalizePhoneNumber(h.uri);
    final uri = Uri(scheme: 'tel', path: number);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not open dialer for $number'),
            backgroundColor: const Color(0xFFF2C94C),
          ),
        );
      }
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not open dialer for $number'),
          backgroundColor: const Color(0xFFF2C94C),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final helplines = [
      _Helpline(l.nationalMentalHealthHelpline, '1926', 'tel:1926'),
      _Helpline(l.cccMentalHealthHelpline, '1333', 'tel:1333'),
      _Helpline('Sumithrayo', '0112682535', 'tel:0112682535'),
    ];

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEBEE),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.emergency_rounded,
                    color: Color(0xFFEF5350),
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l.crisisHelp,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0E365E),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.grey),
                  onPressed: () => Navigator.pop(context),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              l.youAreNotAloneReachOut,
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 16),
            ...helplines.map((h) => _buildHelplinesRow(context, h)),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00BFA5),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  l.imOkay,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHelplinesRow(BuildContext context, _Helpline h) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => _call(context, h),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF5F5),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFFFCDD2)),
          ),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => _call(context, h),
                child: const Icon(
                  Icons.phone_rounded,
                  color: Color(0xFFEF5350),
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      h.name,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0E365E),
                      ),
                    ),
                    Text(
                      h.number,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFFEF5350),
                        fontWeight: FontWeight.bold,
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
  }
}

class _Helpline {
  final String name;
  final String number;
  final String uri;
  const _Helpline(this.name, this.number, this.uri);
}

enum _MoodStatus {
  improving,
  declining,
  stable,
  noData;

  IconData get icon {
    switch (this) {
      case _MoodStatus.improving:
        return Icons.trending_up;
      case _MoodStatus.declining:
        return Icons.trending_down;
      case _MoodStatus.stable:
        return Icons.trending_flat;
      case _MoodStatus.noData:
        return Icons.help_outline;
    }
  }

  Color get color {
    switch (this) {
      case _MoodStatus.improving:
        return const Color(0xFF00BFA5);
      case _MoodStatus.declining:
        return const Color(0xFFEF5350);
      case _MoodStatus.stable:
        return const Color(0xFFFFA726);
      case _MoodStatus.noData:
        return Colors.white54;
    }
  }

  String label(BuildContext context) {
    switch (this) {
      case _MoodStatus.improving:
        return _translate(
          context,
          'Improving',
          'වැඩිදියුණු වෙමින්',
          'மேம்படுகிறது',
        );
      case _MoodStatus.declining:
        return _translate(
          context,
          'Needs care',
          'සැලකිලිමත් වීම අවශ්‍යයි',
          'கவனம் தேவை',
        );
      case _MoodStatus.stable:
        return _translate(context, 'Stable', 'ස්ථාවරයි', 'நிலையானது');
      case _MoodStatus.noData:
        return _translate(context, 'Log mood', 'සටහන් කරන්න', 'பதிவு செய்');
    }
  }

  static String _translate(
    BuildContext context,
    String en,
    String si,
    String ta,
  ) {
    final code = Localizations.localeOf(context).languageCode;
    if (code == 'si') return si;
    if (code == 'ta') return ta;
    return en;
  }
}
