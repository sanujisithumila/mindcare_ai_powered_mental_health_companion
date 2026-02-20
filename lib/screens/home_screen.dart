import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mindcare_ai_powered_mental_health_companion/l10n/app_localizations.dart';
import '../providers/user_provider.dart';
import '../services/language_service.dart';
import '../components/header_section.dart';
import '../components/mood_selector.dart';
import '../components/action_cards.dart';
import '../components/questionnaire_dialog.dart';
import '../components/tracking_card.dart';
import '../components/daily_journal_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _displayedMotivation = '';
  int _motivationIndex = 0;
  bool _showQuestionnaire = false;
  bool _hasStartedTypewriter = false;
  Locale? _previousLocale;

  final ScrollController _scrollController = ScrollController();
  final GlobalKey _checkInKey = GlobalKey();

  @override
  void initState() {
    super.initState();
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

  void _startQuestionnaire() {
    setState(() => _showQuestionnaire = true);
  }

  void _completeQuestionnaire() {
    setState(() => _showQuestionnaire = false);

    final localizations = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          localizations.checkInComplete,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(localizations.checkInThankYou),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              localizations.done,
              style: const TextStyle(color: Color(0xFF009688)),
            ),
          ),
        ],
      ),
    );
  }

  void _scrollToCheckIn() {
    final context = _checkInKey.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        return Stack(
          children: [
            Scaffold(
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
                        child: MoodSelector(
                          onNavigateToCheckIn: _scrollToCheckIn,
                        ),
                      ),
                      const SizedBox(height: 25),
                      Container(
                        key: _checkInKey,
                        child: ActionCards(
                          onStartQuestionnaire: _startQuestionnaire,
                        ),
                      ),
                      const SizedBox(height: 25),
                      const DailyJournalCard(),
                      const SizedBox(height: 40),
                      const TrackingCard(),
                    ],
                  ),
                ),
              ),
            ),
            if (_showQuestionnaire)
              QuestionnaireDialog(onComplete: _completeQuestionnaire),
          ],
        );
      },
    );
  }
}
