import 'dart:async';
import 'dart:math';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mindcare_ai_powered_mental_health_companion/l10n/app_localizations.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/journal_service.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/emotion_analysis_service.dart';

class WriteJournalScreen extends StatefulWidget {
  const WriteJournalScreen({super.key});

  @override
  State<WriteJournalScreen> createState() => _WriteJournalScreenState();
}

class _WriteJournalScreenState extends State<WriteJournalScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _contentController = TextEditingController();
  int _currentStreak = 0;
  bool _isSaving = false;
  String _dailyPrompt = '';

  // FR-12: Real-time emotion analysis
  EmotionProfile? _liveEmotion;
  Timer? _debounceTimer;
  bool _showEmotionBadge = false;

  late AnimationController _badgeAnimController;
  late Animation<double> _badgeFadeAnim;

  final List<String> _prompts = [
    "What's been weighing on your mind lately?",
    'What made you smile today?',
    'Describe something that challenged you today.',
    'What are you grateful for right now?',
    'What emotions did you feel most strongly today?',
    'How has your body been feeling? Where do you notice tension or ease?',
    "Write a short, gentle letter to yourself about something you're struggling with.",
    "What is one thing you accomplished recently that deserves more credit?",
    'Describe a moment today when you felt at peace. What was happening?',
    "If a close friend were going through exactly what you're facing, what would you tell them?",
  ];

  List<String> _localizedPrompts(String code) {
    if (code == 'si') {
      return [
        'මෑතකදී ඔබේ මනසට බරක් වූයේ කුමක්ද?',
        'අද ඔබව සිනාසවූයේ කුමක්ද?',
        'අද ඔබට අභියෝගයක් වූ දෙයක් විස්තර කරන්න.',
        'දැන් ඔබ කෘතඥ වන දෙය කුමක්ද?',
        'අද ඔබට වඩාත්ම ශක්තිමත් ලෙස දැනුණු හැඟීම් මොනවාද?',
        'ඔබේ ශරීරය දැන් කෙසේද? එහි තදබදයක් හෝ ලිහිලක් දැනෙන තැන් කොහෙද?',
        'ඔබ අරගල කරන දෙයක් ගැන ඔබටම මෘදු කෙටි ලිපියක් ලියන්න.',
        'ඔබ මෑතකදී සම්පූර්ණ කළ, වැඩි ගෞරවයක් ලැබිය යුතු එක් දෙයක් කුමක්ද?',
        'අද ඔබට සාමකාමී බව දැනුණු මොහොතක් විස්තර කරන්න. එවිට මොකද වෙමින් තිබුණේ?',
        'ඔබේ ඉදිරියේ මිතුරෙකු මෙයට සමාන දෙයකට මුහුණ දුන්නොත් ඔහුට/ඇයට ඔබ කියන්නේ මොනවාද?',
      ];
    }

    if (code == 'ta') {
      return [
        'சமீபத்தில் உங்கள் மனதை அதிகமாகப் பிடித்தது என்ன?',
        'இன்று உங்களை சிரிக்க வைத்தது என்ன?',
        'இன்று உங்களை சவாலாக்கிய ஒன்றை விவரிக்கவும்.',
        'இப்போது நீங்கள் எதற்காக நன்றியுள்ளவராக இருக்கிறீர்கள்?',
        'இன்று நீங்கள் மிகத் தீவிரமாக உணர்ந்த உணர்ச்சிகள் எவை?',
        'உங்கள் உடல் எப்படி உணர்கிறது? இறுக்கம் அல்லது தளர்வு எங்கு தெரிகிறது?',
        'நீங்கள் போராடும் ஒன்றைப் பற்றி உங்களுக்கே ஒரு சுருக்கமான, மென்மையான கடிதம் எழுதுங்கள்.',
        'சமீபத்தில் நீங்கள் முடித்த, அதிக பாராட்டு பெற வேண்டிய ஒரு விஷயம் என்ன?',
        'இன்று நீங்கள் அமைதியாக உணர்ந்த ஒரு தருணத்தை விவரிக்கவும். அப்போது என்ன நடந்தது?',
        'உங்கள் நிலையைப் போலவே ஒரு நெருங்கிய நண்பர் இருந்தால், நீங்கள் அவருக்கு என்ன சொல்வீர்கள்?',
      ];
    }

    return _prompts;
  }

  @override
  void initState() {
    super.initState();
    _badgeAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _badgeFadeAnim = CurvedAnimation(
      parent: _badgeAnimController,
      curve: Curves.easeOut,
    );
    _loadStreakAndPrompt();
    _contentController.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    setState(() {});
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 600), () {
      final text = _contentController.text;
      if (text.trim().length >= 20) {
        final profile = EmotionAnalysisService.analyze(text);
        setState(() {
          _liveEmotion = profile;
          _showEmotionBadge = true;
        });
        _badgeAnimController.forward(from: 0);
      } else {
        setState(() {
          _showEmotionBadge = false;
          _liveEmotion = null;
        });
        _badgeAnimController.reverse();
      }
    });
  }

  Future<void> _loadStreakAndPrompt() async {
    if (FirebaseAuth.instance.currentUser == null) return;
    try {
      final service = JournalService();
      final stats = await service.getJournalStats();
      final localeCode = Platform.localeName.split('_').first.toLowerCase();
      setState(() {
        _currentStreak = stats['streak'] ?? 0;
        // Random prompt each visit so users always see something different
        final prompts = _localizedPrompts(localeCode);
        _dailyPrompt = prompts[Random().nextInt(prompts.length)];
      });
    } catch (_) {}
  }

  void _openJournalList() {
    Navigator.pushNamed(context, '/journal_list').then((_) {
      _loadStreakAndPrompt();
    });
  }

  Future<void> _saveEntry() async {
    final content = _contentController.text.trim();
    if (content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please write something before saving'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final service = JournalService();
      // FR-12 & FR-13: emotion analysis + Firestore storage inside createJournalEntry
      // Title encodes the prompt so AI context knows what question was answered
      await service.createJournalEntry(
        title: 'Journal Entry - $_dailyPrompt',
        content: content,
        mood: 3,
      );

      final finalEmotion = EmotionAnalysisService.analyze(content);

      if (mounted) {
        setState(() => _isSaving = false);
        _showInsightSheet(finalEmotion);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showInsightSheet(EmotionProfile ep) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _InsightSheet(
        profile: ep,
        accentColor: _emotionColor(ep.dominantEmotion),
        onContinue: () {
          Navigator.pop(context);
          Navigator.pop(context);
        },
        onChatWithAI: () {
          Navigator.pop(context);
          Navigator.pop(context);
          Navigator.pushNamed(context, '/chatbot');
        },
      ),
    );
  }

  Color _emotionColor(String e) {
    switch (e) {
      case 'joy':
        return const Color(0xFFFFB74D);
      case 'sadness':
        return const Color(0xFF5C6BC0);
      case 'anxiety':
        return const Color(0xFFEF5350);
      case 'anger':
        return const Color(0xFFE53935);
      case 'fear':
        return const Color(0xFF7E57C2);
      case 'calm':
        return const Color(0xFF26A69A);
      default:
        return const Color(0xFF78909C);
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _contentController.removeListener(_onTextChanged);
    _contentController.dispose();
    _badgeAnimController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final characterCount = _contentController.text.length;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                color: Color(0xFFFFB74D),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back,
                      color: Color(0xFF1A1C1E),
                      size: 20,
                    ),
                    label: Text(
                      l.back,
                      style: TextStyle(
                        color: Color(0xFF1A1C1E),
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    style: TextButton.styleFrom(padding: EdgeInsets.zero),
                  ),
                  Row(
                    children: [
                      if (_showEmotionBadge && _liveEmotion != null)
                        FadeTransition(
                          opacity: _badgeFadeAnim,
                          child: _EmotionBadge(profile: _liveEmotion!),
                        ),
                      if (_showEmotionBadge && _liveEmotion != null)
                        const SizedBox(width: 8),
                      if (_currentStreak > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.local_fire_department,
                                color: Color(0xFFFF6F00),
                                size: 18,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '$_currentStreak ${l.dayStreakLabel}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFFF6F00),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),

            // Body
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l.writeYourEntryTitle,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A1C1E),
                            ),
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: _openJournalList,
                          icon: const Icon(
                            Icons.menu_book_outlined,
                            size: 16,
                            color: Color(0xFF0E365E),
                          ),
                          label: Text(
                            l.entriesLabel,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF0E365E),
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            side: const BorderSide(color: Color(0xFFD7E0EA)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ],
                    ),

                    if (_showEmotionBadge && _liveEmotion != null)
                      FadeTransition(
                        opacity: _badgeFadeAnim,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: _LiveEmotionSummary(profile: _liveEmotion!),
                        ),
                      ),

                    const SizedBox(height: 20),

                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF9E6),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFFFFE0B2),
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.todaysPromptLabel,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFFFF8F00),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _dailyPrompt,
                            style: const TextStyle(
                              fontSize: 15,
                              fontStyle: FontStyle.italic,
                              color: Color(0xFFFF8F00),
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    Container(
                      padding: const EdgeInsets.all(16),
                      constraints: const BoxConstraints(minHeight: 300),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F5F5),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.grey.shade300,
                          width: 1,
                        ),
                      ),
                      child: TextField(
                        controller: _contentController,
                        maxLines: null,
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.6,
                          color: Color(0xFF1A1C1E),
                        ),
                        decoration: InputDecoration(
                          hintText: l.startWritingThoughtsHint,
                          hintStyle: TextStyle(
                            color: Colors.grey,
                            fontSize: 15,
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),

                    if (!_showEmotionBadge &&
                        characterCount > 0 &&
                        characterCount < 20)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(
                          l.emotionAnalysisHint,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[500],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // Bottom bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '$characterCount ${l.charactersLabel}',
                    style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                  ),
                  ElevatedButton.icon(
                    onPressed: _isSaving ? null : _saveEntry,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00BFA5),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    icon: _isSaving
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.send, color: Colors.white, size: 18),
                    label: Text(
                      _isSaving ? l.analyzingLabel : l.saveEntry,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Emotion Badge (header) ───────────────────────────────────────────────────
class _EmotionBadge extends StatelessWidget {
  final EmotionProfile profile;
  const _EmotionBadge({required this.profile});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(profile.dominantEmoji, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 4),
          Text(
            profile.dominantEmotion,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1A1C1E),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Live Emotion Summary (inline) ────────────────────────────────────────────
class _LiveEmotionSummary extends StatelessWidget {
  final EmotionProfile profile;
  const _LiveEmotionSummary({required this.profile});

  Color get _color {
    switch (profile.dominantEmotion) {
      case 'joy':
        return const Color(0xFFFFB74D);
      case 'sadness':
        return const Color(0xFF5C6BC0);
      case 'anxiety':
        return const Color(0xFFEF5350);
      case 'anger':
        return const Color(0xFFE53935);
      case 'fear':
        return const Color(0xFF7E57C2);
      case 'calm':
        return const Color(0xFF26A69A);
      default:
        return const Color(0xFF78909C);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _color.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Text(profile.dominantEmoji, style: const TextStyle(fontSize: 28)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${AppLocalizations.of(context)!.feelingLabel} ${profile.dominantEmotion}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _color,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  profile.insight,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF555555),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Post-Save Insight Bottom Sheet ───────────────────────────────────────────
class _InsightSheet extends StatelessWidget {
  final EmotionProfile profile;
  final Color accentColor;
  final VoidCallback onContinue;
  final VoidCallback onChatWithAI;

  const _InsightSheet({
    required this.profile,
    required this.accentColor,
    required this.onContinue,
    required this.onChatWithAI,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          Text(profile.dominantEmoji, style: const TextStyle(fontSize: 56)),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context)!.entrySavedTitle,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            AppLocalizations.of(context)!.writingInsightIntro,
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              _Chip(
                label: profile.dominantEmotion,
                icon: '🎭',
                color: accentColor,
              ),
              _Chip(
                label:
                    '${AppLocalizations.of(context)!.sentimentLabel}: ${profile.sentimentLabel}',
                icon: '📊',
                color: Colors.blueGrey,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: accentColor.withValues(alpha: 0.3)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.lightbulb_outline, color: accentColor, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    profile.insight,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF333333),
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (profile.detectedKeywords.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              AppLocalizations.of(context)!.detectedEmotionWordsLabel,
              style: TextStyle(fontSize: 12, color: Colors.grey[500]),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              alignment: WrapAlignment.center,
              children: profile.detectedKeywords
                  .map(
                    (kw) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        kw,
                        style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
          const SizedBox(height: 24),

          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 42,
                  child: OutlinedButton(
                    onPressed: onContinue,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      backgroundColor: const Color(0xFFF8F1E7),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      side: const BorderSide(color: Color(0xFFE9D5BF)),
                    ),
                    child: Text(
                      AppLocalizations.of(context)!.done,
                      style: TextStyle(
                        color: Color(0xFF7A4B22),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 42,
                  child: ElevatedButton.icon(
                    onPressed: onChatWithAI,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF223A5E),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 0,
                    ),
                    icon: const Icon(
                      Icons.psychology_outlined,
                      color: Color(0xFFFFD089),
                      size: 17,
                    ),
                    label: Text(
                      AppLocalizations.of(context)!.talkToMindCare,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ignore: unused_element
  Color _stressColor(int level) {
    if (level <= 1) return Colors.green;
    if (level == 2) return Colors.lightGreen;
    if (level == 3) return Colors.orange;
    if (level == 4) return Colors.deepOrange;
    return Colors.red;
  }
}

class _Chip extends StatelessWidget {
  final String label, icon;
  final Color color;
  const _Chip({required this.label, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        '$icon  $label',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

// ignore: unused_element
class _StressBar extends StatelessWidget {
  final int level;
  const _StressBar({required this.level});

  @override
  Widget build(BuildContext context) {
    const labels = ['Minimal', 'Low', 'Moderate', 'High', 'Severe'];
    const colors = [
      Colors.green,
      Colors.lightGreen,
      Colors.orange,
      Colors.deepOrange,
      Colors.red,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Stress Level',
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
        const SizedBox(height: 6),
        Row(
          children: List.generate(5, (i) {
            return Expanded(
              child: AnimatedContainer(
                duration: Duration(milliseconds: 200 + i * 60),
                height: 8,
                margin: EdgeInsets.only(right: i < 4 ? 4 : 0),
                decoration: BoxDecoration(
                  color: i < level ? colors[level - 1] : Colors.grey[200],
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 4),
        Text(
          labels[level - 1],
          style: TextStyle(
            fontSize: 12,
            color: colors[level - 1],
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
