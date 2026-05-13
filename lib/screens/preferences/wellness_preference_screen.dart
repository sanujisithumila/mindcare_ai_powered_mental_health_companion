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

  final String _headerText = 'What helps you feel better?';
  int _visibleHeaderChars = 0;
  Timer? _headerTimer;

  static const int _maxSelections = 4;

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
                        "Select up to 4 activities that bring you comfort. We'll personalize your MindCare experience.",
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.88),
                          fontSize: 13,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          ...List.generate(_maxSelections, (i) {
                            final filled = i < _selected.length;
                            return Container(
                              width: 22,
                              height: 6,
                              margin: const EdgeInsets.only(right: 6),
                              decoration: BoxDecoration(
                                color: filled
                                    ? const Color(0xFF00E5CC)
                                    : Colors.white.withValues(alpha: 0.3),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            );
                          }),
                          const SizedBox(width: 4),
                          Text(
                            '${_selected.length}/$_maxSelections',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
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
                                      ? 'Select up to 4 activities'
                                      : 'Continue (${_selected.length}/$_maxSelections selected)',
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
          } else if (_selected.length < _maxSelections) {
            _selected.add(activity.key);
          } else {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: const Text(
                    'You can select up to 4 activities. Deselect one to choose another.',
                  ),
                  backgroundColor: const Color(0xFF0E365E),
                  duration: const Duration(seconds: 2),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              );
          }
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isSelected
                ? [
                    _chipColor(activity.key).withValues(alpha: 0.12),
                    const Color(0xFFE6FAF7),
                  ]
                : const [Colors.white, Color(0xFFF8FBFF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected
                ? _chipColor(activity.key)
                : const Color(0xFFDDE8F4),
            width: isSelected ? 2.0 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? _chipColor(activity.key).withValues(alpha: 0.18)
                  : const Color(0xFF0E365E).withValues(alpha: 0.04),
              blurRadius: isSelected ? 14 : 6,
              spreadRadius: isSelected ? 1 : 0,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: _chipColor(
                        activity.key,
                      ).withValues(alpha: isSelected ? 0.2 : 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      activity.emoji,
                      style: const TextStyle(fontSize: 22),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    activity.label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isSelected
                          ? _chipColor(activity.key)
                          : const Color(0xFF1A2E4A),
                      fontSize: 13,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w600,
                      height: 1.25,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: _chipColor(activity.key),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    size: 14,
                    color: Colors.white,
                  ),
                ),
              )
            else if (_selected.length >= _maxSelections)
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.block_rounded,
                    size: 13,
                    color: Colors.grey.shade500,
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
