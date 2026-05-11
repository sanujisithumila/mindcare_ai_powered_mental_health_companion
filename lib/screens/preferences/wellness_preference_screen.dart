import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class WellnessPreferenceScreen extends StatefulWidget {
  const WellnessPreferenceScreen({super.key});

  @override
  State<WellnessPreferenceScreen> createState() =>
      _WellnessPreferenceScreenState();
}

class _WellnessPreferenceScreenState extends State<WellnessPreferenceScreen>
    with SingleTickerProviderStateMixin {
  static const _ink = Color(0xFF123B63);
  static const _page = Color(0xFFF6F9FF);

  final Set<String> _selected = {};
  bool _isSaving = false;

  late AnimationController _entryCtrl;
  late Animation<double> _entryFade;
  late Animation<Offset> _entrySlide;

  final String _headerText = 'What helps you feel better';
  int _visibleHeaderChars = 0;
  Timer? _headerTimer;

  static const List<_Activity> _activities = [
    _Activity('music', 'Music', '🎵'),
    _Activity('shortWalk', 'Short Walks', '🚶'),
    _Activity('breathing', 'Breathing Exercises', '🫁'),
    _Activity('meditation', 'Meditation', '🧘'),
    _Activity('journaling', 'Journaling', '✍️'),
    _Activity('counselor', 'Talk to Counselor', '🧑‍⚕️'),
    _Activity('creative', 'Creative Activities', '🎨'),
    _Activity('guidedAudio', 'Guided Audio / Calming Voice', '🎧'),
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
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut));

    _startHeaderTypewriter();
  }

  void _startHeaderTypewriter() {
    _headerTimer = Timer.periodic(const Duration(milliseconds: 30), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        if (_visibleHeaderChars < _headerText.length) {
          _visibleHeaderChars++;
        } else {
          timer.cancel();
        }
      });
    });
  }

  @override
  void dispose() {
    _headerTimer?.cancel();
    _entryCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveAndContinue() async {
    setState(() => _isSaving = true);
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid != null) {
      final Map<String, bool> preferenceFlags = {
        'music': _selected.contains('music'),
        'shortWalk': _selected.contains('shortWalk'),
        'breathing': _selected.contains('breathing'),
        'meditation': _selected.contains('meditation'),
        'journaling': _selected.contains('journaling'),
        'counselor': _selected.contains('counselor'),
        'creative': _selected.contains('creative'),
        'guidedAudio': _selected.contains('guidedAudio'),
      };

      await FirebaseFirestore.instance
          .collection('user_preferences')
          .doc(uid)
          .set({
            'userId': uid,
            ...preferenceFlags,
            'timestamp': FieldValue.serverTimestamp(),
          });

      // Remove legacy wellness preference fields from users collection.
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'wellnessPreferences': FieldValue.delete(),
        'preferences': FieldValue.delete(),
        'preferencesSetAt': FieldValue.delete(),
      }, SetOptions(merge: true));
    }

    if (mounted) {
      Navigator.pushReplacementNamed(context, '/main');
    }
  }

  Future<void> _skip() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid != null) {
      await FirebaseFirestore.instance
          .collection('user_preferences')
          .doc(uid)
          .set({
            'userId': uid,
            'music': false,
            'shortWalk': false,
            'breathing': false,
            'meditation': false,
            'journaling': false,
            'counselor': false,
            'creative': false,
            'guidedAudio': false,
            'timestamp': FieldValue.serverTimestamp(),
          });

      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'wellnessPreferences': FieldValue.delete(),
        'preferences': FieldValue.delete(),
        'preferencesSetAt': FieldValue.delete(),
      }, SetOptions(merge: true));
    }

    if (mounted) {
      Navigator.pushReplacementNamed(context, '/main');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _page,
      body: SafeArea(
        child: FadeTransition(
          opacity: _entryFade,
          child: SlideTransition(
            position: _entrySlide,
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF0E365E),
                        Color(0xFF16517A),
                        Color(0xFF00BFA5),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(26),
                      bottomRight: Radius.circular(26),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF0E365E).withValues(alpha: 0.18),
                        blurRadius: 14,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _headerText.substring(0, _visibleHeaderChars),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Select activities that bring you comfort. We will personalize support based on your choices.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.88),
                          fontSize: 13,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: GridView.builder(
                      itemCount: _activities.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 1.55,
                          ),
                      itemBuilder: (context, index) {
                        final activity = _activities[index];
                        return _buildActivityCard(activity);
                      },
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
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
                  child: Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _selected.isEmpty || _isSaving
                              ? null
                              : _saveAndContinue,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _ink,
                            disabledBackgroundColor: _ink.withValues(
                              alpha: 0.4,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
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
                                      ? 'Select at least one activity'
                                      : 'Continue (${_selected.length} selected)',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextButton(
                        onPressed: _isSaving ? null : _skip,
                        child: const Text(
                          'I prefer to skip for now',
                          style: TextStyle(fontSize: 14, color: Colors.black54),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActivityCard(_Activity activity) {
    final isSelected = _selected.contains(activity.key);

    return GestureDetector(
      onTap: () {
        setState(() {
          if (isSelected) {
            _selected.remove(activity.key);
          } else {
            _selected.add(activity.key);
          }
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isSelected
                ? const [Color(0xFFEAF5FF), Color(0xFFE6FAF7)]
                : const [Colors.white, Color(0xFFF7FBFF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF0E365E)
                : const Color(0xFFD8E5F1),
            width: isSelected ? 1.5 : 0.9,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(
                0xFF0E365E,
              ).withValues(alpha: isSelected ? 0.12 : 0.05),
              blurRadius: isSelected ? 10 : 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: _chipColor(activity.key).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    activity.emoji,
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
                const Spacer(),
                if (isSelected)
                  Container(
                    width: 22,
                    height: 22,
                    decoration: const BoxDecoration(
                      color: Color(0xFF0E365E),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      size: 14,
                      color: Colors.white,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: Text(
                activity.label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF123B63),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  height: 1.25,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _chipColor(String key) {
    switch (key) {
      case 'music':
        return const Color(0xFF5B7FFF);
      case 'shortWalk':
        return const Color(0xFF2F9EEB);
      case 'breathing':
        return const Color(0xFF16AF9B);
      case 'meditation':
        return const Color(0xFF7A6FEF);
      case 'journaling':
        return const Color(0xFF4461F2);
      case 'counselor':
        return const Color(0xFF187CAA);
      case 'creative':
        return const Color(0xFFFF8B4E);
      case 'guidedAudio':
      default:
        return const Color(0xFF18A98F);
    }
  }
}

class _Activity {
  final String key;
  final String label;
  final String emoji;

  const _Activity(this.key, this.label, this.emoji);
}
