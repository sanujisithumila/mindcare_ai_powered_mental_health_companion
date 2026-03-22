import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mindcare_ai_powered_mental_health_companion/l10n/app_localizations.dart';
import '../providers/user_provider.dart';
import '../providers/mood_provider.dart';
import '../services/language_service.dart';
import '../components/home/header_section.dart';
import '../components/home/mood_selector.dart';
import '../components/home/action_cards.dart';
import '../components/home/personalized_insight_card.dart';
import '../components/assessment/questionnaire_dialog.dart';
import '../components/tracking/tracking_card.dart';
import '../components/journal/daily_journal_card.dart';
import '../services/notification_service.dart';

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
    // Ensure streak + questionnaire state are always fresh at launch.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<MoodProvider>().loadTodayMood();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final currentLocale = context.watch<LanguageService>().currentLocale;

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
    String motivation = _getMotivation();
    if (_motivationIndex < motivation.length) {
      Future.delayed(const Duration(milliseconds: 30), () {
        if (mounted) {
          setState(() {
            _displayedMotivation = motivation.substring(
              0,
              _motivationIndex + 1,
            );
            _motivationIndex++;
          });
          _startTypewriterEffect();
        }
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
        builder: (_, scrollCtrl) => Container(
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
                    // Mark questionnaire completed so the card hides.
                    context.read<MoodProvider>().markQuestionnaireCompleted();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Wellbeing check complete! 🎉'),
                        backgroundColor: Color(0xFF009688),
                        duration: Duration(seconds: 2),
                      ),
                    );
                    NotificationService().showLocalNotification(
                      title: '✅ Wellbeing Check Complete',
                      body:
                          'Great job! Your responses help MindCare AI personalise your experience.',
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
          backgroundColor: const Color(0xFFF8FAFF),
          body: SafeArea(
            child: SingleChildScrollView(
              controller: _scrollController,
              child: Column(
                children: [
                  HeaderSection(displayedMotivation: _displayedMotivation),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: const MoodSelector(),
                  ),
                  const SizedBox(height: 25),
                  const ActionCards(),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: const PersonalizedInsightCard(),
                  ),
                  const SizedBox(height: 16),
                  Consumer<MoodProvider>(
                    builder: (context, moodProvider, _) {
                      if (!moodProvider.shouldShowQuestionnaireCard) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: _WellbeingCheckCard(
                          onStart: () => _openCheckIn(context),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 25),
                  const DailyJournalCard(),
                  const SizedBox(height: 40),
                  const TrackingCard(),
                  const SizedBox(height: 80), // FAB breathing room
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

// ── Wellbeing check encouragement card ────────────────────────────────────────
class _WellbeingCheckCard extends StatelessWidget {
  final VoidCallback onStart;
  const _WellbeingCheckCard({required this.onStart});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8F0),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFF4A261).withValues(alpha: 0.45),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF4A261).withValues(alpha: 0.12),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF4A261).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.self_improvement_rounded,
                  color: Color(0xFFF4A261),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'WELLBEING CHECK',
                      style: TextStyle(
                        color: Color(0xFFF4A261),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Understand Your Wellbeing',
                      style: TextStyle(
                        color: Color(0xFF0E365E),
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            "You've been tracking your moods consistently. Take a quick wellbeing check to understand your stress, anxiety and loneliness levels.",
            style: TextStyle(
              color: Color(0xFF5C6B80),
              fontSize: 13.5,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onStart,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0E365E),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 13),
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
              label: const Text(
                'Start Wellbeing Check',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
