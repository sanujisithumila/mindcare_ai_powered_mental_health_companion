import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:mindcare_ai_powered_mental_health_companion/l10n/app_localizations.dart';
import '../../providers/user_provider.dart';
import '../../providers/mood_provider.dart';

class HeaderSection extends StatelessWidget {
  final String displayedMotivation;

  const HeaderSection({super.key, required this.displayedMotivation});

  String _getGreeting(BuildContext context) {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) return 'Good Morning,';
    if (hour >= 12 && hour < 17) return 'Good Afternoon,';
    if (hour >= 17 && hour < 21) return 'Good Evening,';
    return 'Good Evening,';
  }

  String _getReflectionLabel(BuildContext context) {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) return 'Morning Reflection';
    if (hour >= 12 && hour < 17) return 'Afternoon Reflection';
    if (hour >= 17 && hour < 21) return 'Evening Reflection';
    return 'Night Reflection';
  }

  String _getReflectionEmoji() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) return '🌅';
    if (hour >= 12 && hour < 17) return '☀️';
    if (hour >= 17 && hour < 21) return '🌇';
    return '🌙';
  }

  void _showCrisisHelp(BuildContext context) {
    showDialog(context: context, builder: (context) => _CrisisHelpDialog());
  }

  _MoodStatus _resolveMoodStatus(MoodProvider provider) {
    final today = provider.todayMood;
    if (today == null) return _MoodStatus.noData;
    if (today.rating >= 4) return _MoodStatus.improving;
    if (today.rating <= 2) return _MoodStatus.declining;
    return _MoodStatus.stable;
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Consumer2<UserProvider, MoodProvider>(
      builder: (context, userProvider, moodProvider, child) {
        final user = userProvider.user;
        final firstName = (user != null && user.fullName.isNotEmpty)
            ? user.fullName.split(' ').first
            : (userProvider.isLoading ? '...' : '');

        // Dynamic mood status from provider
        final _MoodStatus status = _resolveMoodStatus(moodProvider);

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
              bottomLeft: Radius.circular(40),
              bottomRight: Radius.circular(40),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 5),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      "${_getGreeting(context)}\n$firstName",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: () =>
                        Navigator.pushNamed(context, '/notification_center'),
                    child: Transform.translate(
                      offset: const Offset(0, -12),
                      child: const Icon(
                        Icons.notifications_none,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(status.icon, color: status.color, size: 18),
                  const SizedBox(width: 6),
                  RichText(
                    text: TextSpan(
                      text: 'Mood: ',
                      style: TextStyle(color: status.color, fontSize: 13),
                      children: [
                        TextSpan(
                          text: status.label,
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
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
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
                            displayedMotivation,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 15,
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
                        _getReflectionLabel(context),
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
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEF5350).withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFFEF5350).withValues(alpha: 0.5),
                        ),
                      ),
                      child: const Row(
                        children: [
                          Text(
                            'Crisis Help',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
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
  static const _helplines = [
    _Helpline('Sumithrayo (Sri Lanka)', '1926', 'tel:1926'),
    _Helpline('Mental Health Hotline', '+94 11 2696666', 'tel:+94112696666'),
    _Helpline('Shanthi Maargam', '1333', 'tel:1333'),
    _Helpline('Emergency Services', '119', 'tel:119'),
  ];

  @override
  Widget build(BuildContext context) {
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
                const Expanded(
                  child: Text(
                    'Crisis Help',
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
            const Text(
              "You're not alone. Reach out to a helpline below:",
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 16),
            ..._helplines.map((h) => _buildHelplinesRow(h)),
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
                child: const Text(
                  "I'm OK",
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHelplinesRow(_Helpline h) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () async {
          final uri = Uri.parse(h.uri);
          if (await canLaunchUrl(uri)) launchUrl(uri);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF5F5),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFFFCDD2)),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.phone_rounded,
                color: Color(0xFFEF5350),
                size: 18,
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
              const Icon(Icons.chevron_right, color: Colors.grey, size: 18),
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

  String get label {
    switch (this) {
      case _MoodStatus.improving:
        return 'Improving';
      case _MoodStatus.declining:
        return 'Needs care';
      case _MoodStatus.stable:
        return 'Stable';
      case _MoodStatus.noData:
        return 'Log mood';
    }
  }
}
