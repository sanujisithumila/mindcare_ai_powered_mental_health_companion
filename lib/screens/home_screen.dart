import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mindcare_ai_powered_mental_health_companion/l10n/app_localizations.dart';

import '../components/assessment/questionnaire_dialog.dart';
import '../components/home/header_section.dart';
import '../components/home/mood_selector.dart';
import '../components/journal/daily_journal_card.dart';
import '../components/tracking/tracking_card.dart';
import '../providers/mood_provider.dart';
import '../providers/nav_controller.dart';
import '../screens/resources/category_playlist_screen.dart';
import '../providers/user_provider.dart';
import '../screens/resources/guided_audio_screen.dart';
import '../services/chatbot_launch_service.dart';
import '../services/notification_service.dart';
import '../utils/localized_entities.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _displayedMotivation = '';
  int _motivationIndex = 0;
  bool _hasStartedTypewriter = false;
  Locale? _previousLocale;

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final moodProvider = context.read<MoodProvider>();
      moodProvider.checkAndResetForNewDay();
      moodProvider.loadTodayMood();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final currentLocale = Localizations.localeOf(context);

    if (_previousLocale != null && _previousLocale != currentLocale) {
      setState(() {
        _displayedMotivation = '';
        _motivationIndex = 0;
      });
      _startTypewriterEffect();
    } else if (!_hasStartedTypewriter) {
      _hasStartedTypewriter = true;
      _startTypewriterEffect();
    }

    _previousLocale = currentLocale;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _startTypewriterEffect() {
    final motivation = _getMotivation();
    if (_motivationIndex < motivation.length) {
      Future.delayed(const Duration(milliseconds: 30), () {
        if (!mounted) return;
        setState(() {
          _displayedMotivation = motivation.substring(0, _motivationIndex + 1);
          _motivationIndex++;
        });
        _startTypewriterEffect();
      });
    }
  }

  String _getMotivation() {
    final localizations = AppLocalizations.of(context)!;
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) return localizations.motivationMorning;
    if (hour >= 12 && hour < 15) return localizations.motivationAfternoon;
    if (hour >= 15 && hour < 18) return localizations.motivationEvening;
    return localizations.motivationNight;
  }

  void _openCheckIn(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.92,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (_, __) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: QuestionnaireDialog(
                  onComplete: () {
                    Navigator.pop(ctx);
                    context.read<MoodProvider>().markQuestionnaireCompleted();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Wellbeing check complete!'),
                        backgroundColor: Color(0xFFF2C94C),
                        duration: Duration(seconds: 2),
                      ),
                    );
                    NotificationService().showLocalNotification(
                      title: 'Wellbeing Check Complete',
                      body:
                          'Great job! Your responses help MindCare AI personalize your experience.',
                      type: 'emotional_checkin',
                    );
                  },
                  onClose: () => Navigator.pop(ctx),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        return Scaffold(
          backgroundColor: const Color(0xFFFFFCF5),
          body: SafeArea(
            child: SingleChildScrollView(
              controller: _scrollController,
              child: Column(
                children: [
                  HeaderSection(displayedMotivation: _displayedMotivation),
                  const SizedBox(height: 24),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: MoodSelector(),
                  ),
                  const SizedBox(height: 20),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: _DayPlanSection(),
                  ),
                  const SizedBox(height: 14),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: _RecommendedToolsSection(),
                  ),
                  const SizedBox(height: 16),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: _LatestSupportSection(),
                  ),
                  const SizedBox(height: 16),
                  Consumer<MoodProvider>(
                    builder: (context, moodProvider, _) {
                      // The card is always visible but may be disabled (greyed out)
                      // until the user logs mood for 2 consecutive days after
                      // completing the questionnaire.
                      final enabled = moodProvider.isQuestionnaireEnabled;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: _WellbeingCheckCard(
                          onStart: enabled ? () => _openCheckIn(context) : null,
                          enabled: enabled,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  const DailyJournalCard(),
                  const SizedBox(height: 28),
                  const TrackingCard(),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
          floatingActionButton: null,
        );
      },
    );
  }
}

class _DayPlanSection extends StatelessWidget {
  const _DayPlanSection();

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return const SizedBox.shrink();

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('user_preferences')
          .doc(uid)
          .collection('activity_logs')
          .snapshots(),
      builder: (context, snapshot) {
        final l = AppLocalizations.of(context)!;

        final cards = [
          _PlanTimelineCardData(
            title: l.designYourDay,
            minutes: 5,
            keyName: 'design_day',
            gradient: const [Color(0xFF42C8B4), Color(0xFF7BDDC8)],
          ),
          _PlanTimelineCardData(
            title: l.cbtCycle,
            minutes: 10,
            keyName: 'cbt_cycle',
            gradient: const [Color(0xFF26A69A), Color(0xFF4DB6AC)],
          ),
          _PlanTimelineCardData(
            title: l.detachMindfully,
            minutes: 6,
            keyName: 'detach_mindfully',
            gradient: const [Color(0xFF2F8FA3), Color(0xFF5AB0C5)],
          ),
          _PlanTimelineCardData(
            title: l.groundAndReset,
            minutes: 4,
            keyName: 'ground_reset',
            gradient: const [Color(0xFF2A7A7A), Color(0xFF49A88B)],
          ),
        ];

        const unlockedSecond = true;
        const unlockedThird = true;
        const unlockedFourth = true;

        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.96, end: 1.0),
          duration: const Duration(milliseconds: 360),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) {
            final opacity = ((value - 0.96) / 0.04).clamp(0.0, 1.0);
            return Opacity(
              opacity: opacity,
              child: Transform.translate(
                offset: Offset(0, (1 - value) * 14),
                child: child,
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 14, 12, 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF4FDF9),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFD2ECE1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.forYourDay,
                  style: TextStyle(
                    color: Color(0xFF136074),
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                _TimelineDayCard(
                  uid: uid,
                  data: cards[0],
                  isUnlocked: true,
                  markerActive: false,
                ),
                _TimelineDayCard(
                  uid: uid,
                  data: cards[1],
                  isUnlocked: unlockedSecond,
                  markerActive: true,
                ),
                _TimelineDayCard(
                  uid: uid,
                  data: cards[2],
                  isUnlocked: unlockedThird,
                  markerActive: false,
                ),
                _TimelineDayCard(
                  uid: uid,
                  data: cards[3],
                  isUnlocked: unlockedFourth,
                  markerActive: false,
                  isLast: true,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PlanTimelineCardData {
  final String title;
  final int minutes;
  final String keyName;
  final List<Color> gradient;

  const _PlanTimelineCardData({
    required this.title,
    required this.minutes,
    required this.keyName,
    required this.gradient,
  });
}

class _TimelineDayCard extends StatelessWidget {
  final String uid;
  final _PlanTimelineCardData data;
  final bool isUnlocked;
  final bool markerActive;
  final bool isLast;

  const _TimelineDayCard({
    required this.uid,
    required this.data,
    required this.isUnlocked,
    required this.markerActive,
    this.isLast = false,
  });

  Future<void> _handleTap(BuildContext context) async {
    final mappedTool = _ToolCatalog.toolByKey(context, data.keyName);
    unawaited(_ToolUsageLogger.log(uid: uid, tool: mappedTool));
    if (!context.mounted) return;

    ChatbotLaunchService.setPendingPrompt(
      _dayPlanPromptForStep(data.keyName),
      skipIntro: true,
      skipGreeting: true,
    );
    context.read<NavController>().goChatbot();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: markerActive
                        ? const Color(0xFFF2B94C)
                        : const Color(0xFF8A95AA),
                    border: Border.all(
                      color: const Color(0xFF14253E),
                      width: 0.6,
                    ),
                  ),
                ),
                if (!isLast)
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    width: 2,
                    height: 56,
                    color: const Color(0xFF2A3E61),
                  ),
              ],
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: () => _handleTap(context),
              borderRadius: BorderRadius.circular(18),
              child: Container(
                padding: const EdgeInsets.fromLTRB(14, 9, 14, 9),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: data.gradient,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            '${data.minutes} mins',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final compact = constraints.maxWidth < 230;
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                data.title,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: compact ? 9 : 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF4B63F),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    AppLocalizations.of(context)!.start,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: compact ? 11 : 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(width: 2),
                                  const Icon(
                                    Icons.chevron_right_rounded,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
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

class _LatestSupportSection extends StatelessWidget {
  const _LatestSupportSection();

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return const SizedBox.shrink();

    return Column(
      children: [
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('bookings')
              .where('userId', isEqualTo: uid)
              .where('status', isEqualTo: 'confirmed')
              .snapshots(),
          builder: (context, snapshot) {
            final docs = snapshot.data?.docs ?? const [];
            Map<String, dynamic>? latest;
            DateTime latestAt = DateTime.fromMillisecondsSinceEpoch(0);
            for (final d in docs) {
              final data = d.data();
              final withId = <String, dynamic>{'id': d.id, ...data};
              final ts =
                  (data['confirmedAt'] as Timestamp?)?.toDate() ??
                  (data['updatedAt'] as Timestamp?)?.toDate() ??
                  (data['createdAt'] as Timestamp?)?.toDate() ??
                  (data['sessionDate'] as Timestamp?)?.toDate() ??
                  DateTime.fromMillisecondsSinceEpoch(0);
              if (ts.isAfter(latestAt)) {
                latestAt = ts;
                latest = withId;
              }
            }

            if (latest == null) {
              return const SizedBox.shrink();
            }

            final l = AppLocalizations.of(context)!;
            final name = localizePersonName(
              context,
              (latest['counselorName'] as String?) ?? l.yourCounselor,
            );
            final time = (latest['sessionTime'] as String?) ?? 'Upcoming';
            final dateTs = (latest['sessionDate'] as Timestamp?)?.toDate();
            final dateText = dateTs == null
                ? ''
                : '${dateTs.day}/${dateTs.month}/${dateTs.year}';

            return InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                final bookingId = (latest?['id'] as String?) ?? '';
                context.read<NavController>().goToMySessionsSection(
                  bookingId: bookingId,
                );
              },
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F4FF),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFDCCEF7)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8DBFF),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.verified_user_rounded,
                        color: Color(0xFF5B3F9E),
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.latestConfirmedCounselor,
                            style: TextStyle(
                              color: Color(0xFF5B3F9E),
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF0E365E),
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            dateText.isEmpty ? time : '$dateText  •  $time',
                            style: const TextStyle(
                              color: Color(0xFF5E6C80),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _RecommendedToolsSection extends StatelessWidget {
  const _RecommendedToolsSection();

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return const SizedBox.shrink();

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('user_preferences')
          .doc(uid)
          .snapshots(),
      builder: (context, snapshot) {
        final data = snapshot.data?.data();
        if (data == null) return const SizedBox.shrink();

        final selected = <String>[
          if (data['guidedAudio'] == true) 'guidedAudio',
          if (data['shortWalk'] == true) 'shortWalk',
          if (data['journaling'] == true) 'journaling',
          if (data['meditation'] == true) 'meditation',
          if (data['breathing'] == true) 'breathing',
          if (data['music'] == true) 'music',
          if (data['creative'] == true) 'creative',
          if (data['counselor'] == true) 'counselor',
        ];
        if (selected.isEmpty) return const SizedBox.shrink();

        final tools = selected
            .map((k) => _ToolCatalog.toolByKey(context, k))
            .toList(growable: false);

        final l = AppLocalizations.of(context)!;

        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.96, end: 1.0),
          duration: const Duration(milliseconds: 340),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) {
            final opacity = ((value - 0.96) / 0.04).clamp(0.0, 1.0);
            return Opacity(
              opacity: opacity,
              child: Transform.translate(
                offset: Offset(0, (1 - value) * 12),
                child: child,
              ),
            );
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.recommendedTools,
                style: TextStyle(
                  color: Color(0xFF5D4A1F),
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l.basedOnOnboardingPreferences,
                style: TextStyle(
                  color: Color(0xFF7A6A43),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: tools
                    .map((tool) => _RecommendedToolCard(uid: uid, tool: tool))
                    .toList(growable: false),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ToolCatalog {
  static _ToolItem toolByKey(BuildContext context, String key) {
    final l = AppLocalizations.of(context)!;
    switch (key) {
      case 'guidedAudio':
        return _ToolItem(
          keyName: 'guidedAudio',
          title: l.guidedAudio,
          subtitle: l.calmingVoiceSupport,
          icon: Icons.headphones_rounded,
          gradient: [Color(0xFFFFE08A), Color(0xFFF6B26B)],
          action: _ToolAction.guidedAudio,
        );
      case 'shortWalk':
        return _ToolItem(
          keyName: 'shortWalk',
          title: l.shortWalks,
          subtitle: l.refreshBodyAndMind,
          icon: Icons.directions_walk_rounded,
          gradient: [Color(0xFFE0F7D4), Color(0xFFA8D7A2)],
          action: _ToolAction.chat,
        );
      case 'journaling':
        return _ToolItem(
          keyName: 'journaling',
          title: l.journalingTool,
          subtitle: l.captureYourThoughts,
          icon: Icons.edit_note_rounded,
          gradient: [Color(0xFFFFF0AE), Color(0xFFF9C976)],
          action: _ToolAction.journal,
        );
      case 'guidedVideo':
        return _ToolItem(
          keyName: 'guidedVideo',
          title: l.guidedVideosTool,
          subtitle: l.watchFocusedWellnessVideos,
          icon: Icons.play_circle_fill_rounded,
          gradient: [Color(0xFFE9E2FF), Color(0xFFC9B6FF)],
          action: _ToolAction.resources,
        );
      case 'breathing':
        return _ToolItem(
          keyName: 'breathing',
          title: l.breathing,
          subtitle: l.slowAndSteadyBreathing,
          icon: Icons.air_rounded,
          gradient: [Color(0xFFDFF6E9), Color(0xFFAED9C5)],
          action: _ToolAction.resources,
        );
      case 'meditation':
        return _ToolItem(
          keyName: 'meditation',
          title: l.meditation,
          subtitle: l.buildCalmAndFocus,
          icon: Icons.self_improvement_rounded,
          gradient: [Color(0xFFF6E7FF), Color(0xFFD5B9F2)],
          action: _ToolAction.resources,
        );
      case 'music':
        return _ToolItem(
          keyName: 'music',
          title: l.music,
          subtitle: l.relaxWithSoothingSounds,
          icon: Icons.music_note_rounded,
          gradient: [Color(0xFFFFE5C9), Color(0xFFFFC998)],
          action: _ToolAction.resources,
        );
      case 'creative':
        return _ToolItem(
          keyName: 'creative',
          title: l.creativeActivities,
          subtitle: l.expressYourselfCreatively,
          icon: Icons.palette_rounded,
          gradient: [Color(0xFFF3E8FF), Color(0xFFC9AEF0)],
          action: _ToolAction.chat,
        );
      case 'counselor':
      default:
        return _ToolItem(
          keyName: 'counselor',
          title: l.talkToCounselor,
          subtitle: l.professionalSupport,
          icon: Icons.support_agent_rounded,
          gradient: [Color(0xFFFFEDB8), Color(0xFFF2BF7A)],
          action: _ToolAction.booking,
        );
    }
  }
}

Future<void> _handleToolTap(
  BuildContext context, {
  required String uid,
  required _ToolItem tool,
}) async {
  unawaited(_ToolUsageLogger.log(uid: uid, tool: tool));
  if (!context.mounted) return;

  switch (tool.action) {
    case _ToolAction.booking:
      context.read<NavController>().goBooking();
      return;
    case _ToolAction.journal:
      Navigator.pushNamed(context, '/write_journal');
      return;
    case _ToolAction.resources:
      if (tool.keyName == 'breathing' ||
          tool.keyName == 'meditation' ||
          tool.keyName == 'music') {
        String categoryKey = tool.keyName;
        IconData categoryIcon = Icons.video_library_rounded;
        Color cardColor = const Color(0xFF00BFA5);

        if (tool.keyName == 'breathing') {
          categoryKey = 'breathing';
          categoryIcon = Icons.air_rounded;
          cardColor = const Color(0xFF5BBFA2);
        } else if (tool.keyName == 'meditation') {
          categoryKey = 'meditation';
          categoryIcon = Icons.self_improvement_rounded;
          cardColor = const Color(0xFF9C7AD9);
        } else if (tool.keyName == 'music') {
          categoryKey = 'music';
          categoryIcon = Icons.music_note_rounded;
          cardColor = const Color(0xFFF09B54);
        }

        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CategoryPlaylistScreen(
              category: tool.title,
              categoryKey: categoryKey,
              cardColor: cardColor,
              categoryIcon: categoryIcon,
            ),
          ),
        );
        return;
      }
      context.read<NavController>().goResources();
      return;
    case _ToolAction.guidedAudio:
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const GuidedAudioScreen()),
      );
      return;
    case _ToolAction.chat:
      ChatbotLaunchService.setPendingPrompt(
        _chatPromptForTool(tool.keyName),
        skipIntro: true,
        skipGreeting: true,
      );
      context.read<NavController>().goChatbot();
      return;
  }
}

String _dayPlanPromptForStep(String keyName) {
  switch (keyName) {
    case 'design_day':
      return 'Help me design my day step by step. Ask what matters most first, then build a simple plan I can adjust as we go.';
    case 'cbt_cycle':
      return 'Guide me through one CBT cycle step by step. Ask for my thought, help me check it with evidence, and shape a balanced thought.';
    case 'detach_mindfully':
      return 'Help me detach from overthinking with a short mindfulness flow, one step at a time.';
    case 'ground_reset':
      return 'Guide me through a short grounding reset, step by step.';
    default:
      return 'Guide me with practical mental wellness support in a calm step-by-step conversation.';
  }
}

String _chatPromptForTool(String keyName) {
  switch (keyName) {
    case 'shortWalk':
      return 'Guide me through a short walk reset in a natural back-and-forth. Keep it simple, one step at a time, and check in after each step.';
    case 'creative':
      return 'Guide me through a simple creative activity for stress relief. Keep the flow practical, interactive, and step by step.';
    case 'guidedAudio':
      return 'Give me a short calming pre-audio routine and ask me to begin when ready.';
    default:
      return _dayPlanPromptForStep(keyName);
  }
}

// ignore: unused_element
class _ToolActionCard extends StatelessWidget {
  final String uid;
  final _ToolItem tool;
  final int showOrder;
  final int usageCount;

  const _ToolActionCard({
    required this.uid,
    required this.tool,
    required this.showOrder,
    required this.usageCount,
  });

  Future<void> _handleTap(BuildContext context) async {
    await _handleToolTap(context, uid: uid, tool: tool);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _handleTap(context),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: tool.gradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: tool.gradient.first.withValues(alpha: 0.20),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: Colors.white.withValues(alpha: 0.18),
                child: Text(
                  '$showOrder',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(tool.icon, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tool.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      tool.subtitle,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.90),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              if (usageCount > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$usageCount uses',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecommendedToolCard extends StatelessWidget {
  final String uid;
  final _ToolItem tool;

  const _RecommendedToolCard({required this.uid, required this.tool});

  Future<void> _handleTap(BuildContext context) async {
    await _handleToolTap(context, uid: uid, tool: tool);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: (MediaQuery.of(context).size.width - 54) / 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _handleTap(context),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFCF5),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFECDDB6)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFC7A871).withValues(alpha: 0.12),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: tool.gradient),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(tool.icon, size: 18, color: Colors.white),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  tool.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF5D4A1F),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToolUsageLogger {
  static Future<void> log({
    required String uid,
    required _ToolItem tool,
  }) async {
    final ref = FirebaseFirestore.instance
        .collection('user_preferences')
        .doc(uid)
        .collection('activity_logs')
        .doc(tool.keyName);

    await FirebaseFirestore.instance.runTransaction((tx) async {
      final snap = await tx.get(ref);
      final current = (snap.data()?['count'] as num?)?.toInt() ?? 0;
      tx.set(ref, {
        'toolKey': tool.keyName,
        'title': tool.title,
        'count': current + 1,
        'lastUsedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    });
  }
}

enum _ToolAction { resources, guidedAudio, chat, booking, journal }

class _ToolItem {
  final String keyName;
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> gradient;
  final _ToolAction action;

  const _ToolItem({
    required this.keyName,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.action,
  });
}

class _WellbeingCheckCard extends StatelessWidget {
  final VoidCallback? onStart;
  final bool enabled;
  const _WellbeingCheckCard({this.onStart, this.enabled = true});

  String _t(BuildContext context, String en, String si, String ta) {
    final code = Localizations.localeOf(context).languageCode;
    if (code == 'si') return si;
    if (code == 'ta') return ta;
    return en;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF1FAF6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF56B998).withValues(alpha: 0.42),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF56B998).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.self_improvement_rounded,
                  color: Color(0xFF2E8B73),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.wellbeingCheck,
                      style: TextStyle(
                        color: Color(0xFF2E8B73),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      AppLocalizations.of(context)!.understandYourWellbeing,
                      style: TextStyle(
                        color: Color(0xFF1E4D43),
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context)!.wellbeingCheckDescription,
            style: TextStyle(
              color: Color(0xFF5C6B80),
              fontSize: 12,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: enabled ? onStart : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: enabled
                    ? const Color(0xFF2E8B73)
                    : Colors.grey,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              icon: const Icon(
                Icons.psychology_rounded,
                size: 18,
                color: Colors.white,
              ),
              label: Text(
                AppLocalizations.of(context)!.startWellbeingCheck,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          if (!enabled)
            Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Text(
                _t(
                  context,
                  'You have already submitted today\'s wellbeing check. It will be available again tomorrow.',
                  'ඔබ අද යහපැවැත්ම පරීක්ෂාව දැනටමත් සම්පූර්ණ කර ඇත. එය හෙට නැවත ලබා ගත හැක.',
                  'நீங்கள் இன்று நலச் சரிபார்ப்பை ஏற்கனவே சமர்ப்பித்துள்ளீர்கள். அது நாளை மீண்டும் கிடைக்கும்.',
                ),
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }
}
