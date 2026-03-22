import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// FR-14b: One-time wellness preference setup shown on first login.
/// Asks the user which activities help them feel better.
class WellnessPreferenceScreen extends StatefulWidget {
  const WellnessPreferenceScreen({super.key});

  @override
  State<WellnessPreferenceScreen> createState() =>
      _WellnessPreferenceScreenState();
}

class _WellnessPreferenceScreenState extends State<WellnessPreferenceScreen>
    with SingleTickerProviderStateMixin {
  static const _navy = Color(0xFF0E365E);
  static const _amber = Color(0xFFF4A261);
  static const _light = Color(0xFFF8FAFF);

  final Set<String> _selected = {};
  bool _isSaving = false;

  late AnimationController _entryCtrl;
  late Animation<double> _entryFade;
  late Animation<Offset> _entrySlide;

  static const List<_Activity> _activities = [
    _Activity('🎵', 'Music', 'Listening to calming or uplifting music'),
    _Activity('🚶', 'Short walks', 'Fresh air and gentle movement'),
    _Activity('📺', 'Videos', 'Watching something that makes you laugh'),
    _Activity('🫁', 'Breathing', 'Guided breathing or relaxation'),
    _Activity('✍️', 'Journaling', 'Writing your thoughts and feelings'),
    _Activity('🧘', 'Meditation', 'Mindfulness and inner stillness'),
    _Activity('💬', 'Talking', 'Sharing with a friend or loved one'),
    _Activity('🎨', 'Creative', 'Art, doodling, or creating anything'),
  ];

  @override
  void initState() {
    super.initState();
    _entryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();
    _entryFade = CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut);
    _entrySlide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _entryCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveAndContinue() async {
    setState(() => _isSaving = true);
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'wellnessPreferences': _selected.toList(),
        'preferences': {
          'activities': {
            'music': _selected.contains('Music'),
            'walking': _selected.contains('Short walks'),
            'videos': _selected.contains('Videos'),
            'breathing': _selected.contains('Breathing'),
            'journaling': _selected.contains('Journaling'),
            'meditation': _selected.contains('Meditation'),
            'talking': _selected.contains('Talking'),
            'creative': _selected.contains('Creative'),
          },
        },
        'preferencesSetAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/main');
    }
  }

  Future<void> _skip() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      // Mark as set (empty list) so we don't show screen again
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'wellnessPreferences': <String>[],
        'preferencesSetAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/main');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _light,
      body: SafeArea(
        child: FadeTransition(
          opacity: _entryFade,
          child: SlideTransition(
            position: _entrySlide,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  // Header
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _navy.withValues(alpha: 0.08),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Image.asset('assets/images/App_Logo.png'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'MindCare AI',
                            style: TextStyle(
                              color: _navy,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'Personalising your experience',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    'What helps you\nfeel better? 💙',
                    style: TextStyle(
                      color: _navy,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Select all activities that bring you comfort or calm. '
                    'MindCare AI will use this to personalise your support.',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 28),
                  // Activity grid
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 2.2,
                      children: _activities.map(_buildChip).toList(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Save button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _selected.isEmpty || _isSaving
                          ? null
                          : _saveAndContinue,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _navy,
                        disabledBackgroundColor: _navy.withValues(alpha: 0.35),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              _selected.isEmpty
                                  ? 'Select at least one'
                                  : 'Save & Continue',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Skip link
                  Center(
                    child: TextButton(
                      onPressed: _isSaving ? null : _skip,
                      child: const Text(
                        'Skip for now',
                        style: TextStyle(color: Colors.grey, fontSize: 13.5),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChip(_Activity activity) {
    final isSelected = _selected.contains(activity.label);
    return GestureDetector(
      onTap: () => setState(() {
        if (isSelected) {
          _selected.remove(activity.label);
        } else {
          _selected.add(activity.label);
        }
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: isSelected ? _navy.withValues(alpha: 0.08) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? _navy : Colors.grey.shade200,
            width: isSelected ? 1.8 : 1.2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: _navy.withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : [],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Text(activity.emoji, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      activity.label,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? _navy : Colors.grey.shade800,
                      ),
                    ),
                  ],
                ),
              ),
              if (isSelected)
                Container(
                  width: 18,
                  height: 18,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: _amber,
                  ),
                  child: const Icon(Icons.check, size: 12, color: Colors.white),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Activity {
  final String emoji;
  final String label;
  final String description;
  const _Activity(this.emoji, this.label, this.description);
}
