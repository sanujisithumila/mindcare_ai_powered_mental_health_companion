import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mindcare_ai_powered_mental_health_companion/l10n/app_localizations.dart';
import '../../providers/user_provider.dart';
import '../../services/journal_service.dart';
import '../../services/mood_service.dart';
import '../../utils/localized_entities.dart';

class ProfileInfoCard extends StatefulWidget {
  final Color primaryBlue;
  final Color accentGreen;

  const ProfileInfoCard({
    super.key,
    required this.primaryBlue,
    required this.accentGreen,
  });

  @override
  State<ProfileInfoCard> createState() => _ProfileInfoCardState();
}

class _ProfileInfoCardState extends State<ProfileInfoCard> {
  bool _editingName = false;
  bool _editingPhone = false;
  bool _isSaving = false;

  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;

  int _journalStreak = 0;
  double _avgMood = 0;
  int _completedSessions = 0;
  bool _statsLoaded = false;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _journalSub;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController();
    _phoneCtrl = TextEditingController();
    _loadStats();
    _startJournalListener();
  }

  @override
  void dispose() {
    _journalSub?.cancel();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadStats() async {
    final journalStats = await JournalService().getJournalStats();
    final allMoods = await MoodService().getAllMoods();
    final uid = FirebaseAuth.instance.currentUser?.uid;

    int completedSessions = 0;
    if (uid != null) {
      final bookings = await FirebaseFirestore.instance
          .collection('bookings')
          .where('userId', isEqualTo: uid)
          .get();
      completedSessions = bookings.docs.length;
    }

    final now = DateTime.now();
    final normalizedNow = DateTime(now.year, now.month, now.day);
    final startOfWeek = normalizedNow.subtract(
      Duration(days: normalizedNow.weekday - 1),
    );
    final endOfWeek = startOfWeek.add(const Duration(days: 7));

    final weeklyMoods = allMoods.where((m) {
      final day = DateTime(
        m.timestamp.year,
        m.timestamp.month,
        m.timestamp.day,
      );
      return !day.isBefore(startOfWeek) && day.isBefore(endOfWeek);
    }).toList();

    double avg = 0;
    if (weeklyMoods.isNotEmpty) {
      avg =
          weeklyMoods.map((m) => m.rating).reduce((a, b) => a + b) /
          weeklyMoods.length;
    }

    if (mounted) {
      setState(() {
        _journalStreak = (journalStats['streak'] as int?) ?? 0;
        _avgMood = double.parse(avg.toStringAsFixed(1));
        _completedSessions = completedSessions;
        _statsLoaded = true;
      });
    }
  }

  void _startJournalListener() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    _journalSub = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('journal_entries')
        .snapshots()
        .listen((_) {
          // Refresh stats when journals change
          _loadStats();
        });
  }

  Future<void> _saveField(BuildContext context, String field) async {
    final newValue = field == 'Full Name'
        ? _nameCtrl.text.trim()
        : _phoneCtrl.text.trim();
    final messenger = ScaffoldMessenger.of(context);
    final userProvider = context.read<UserProvider>();

    if (newValue.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Field cannot be empty',
            style: TextStyle(color: Colors.red),
          ),
          backgroundColor: Color(0xFFFFEBEE),
        ),
      );
      return;
    }

    if (userProvider.user == null) return;

    setState(() => _isSaving = true);

    bool success = false;
    try {
      if (field == 'Full Name') {
        success = await userProvider.updateUserName(newValue);
      } else {
        success = await userProvider.updateUserPhone(newValue);
      }
    } catch (e) {
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              'Update failed: $e',
              style: const TextStyle(color: Colors.red),
            ),
            backgroundColor: const Color(0xFFFFEBEE),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
          if (field == 'Full Name') _editingName = false;
          if (field == 'Phone Number') _editingPhone = false;
        });
      }
    }

    if (success && mounted) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            '$field Updated',
            style: TextStyle(color: widget.primaryBlue),
          ),
          backgroundColor: const Color(0xFFE0F7FA),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Consumer<UserProvider>(
      builder: (context, userProvider, _) {
        final user = userProvider.user;

        // Sync controllers with the latest upstream values when not editing
        if (!_editingName) {
          _nameCtrl.text = user?.fullName ?? 'Guest User';
        }
        if (!_editingPhone) {
          _phoneCtrl.text = user?.phone ?? '';
        }

        return Card(
          elevation: 4,
          shadowColor: Colors.grey.withValues(alpha: 0.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: LinearGradient(
                colors: [Colors.white, const Color(0xFFE8F5F3)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.profileInfo,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: widget.primaryBlue,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 15),

                  _buildInlineField(
                    context: context,
                    label: l.fullName,
                    controller: _nameCtrl,
                    displayValue: localizePersonName(
                      context,
                      user?.fullName ?? 'Guest User',
                    ),
                    isEditing: _editingName,
                    onEditTap: () =>
                        setState(() => _editingName = !_editingName),
                    onSave: () => _saveField(context, 'Full Name'),
                    onCancel: () => setState(() {
                      _editingName = false;
                      _nameCtrl.text = user?.fullName ?? 'Guest User';
                    }),
                  ),

                  const SizedBox(height: 12),

                  _buildInlineField(
                    context: context,
                    label: l.phoneNumber,
                    controller: _phoneCtrl,
                    isEditing: _editingPhone,
                    onEditTap: () =>
                        setState(() => _editingPhone = !_editingPhone),
                    onSave: () => _saveField(context, 'Phone Number'),
                    onCancel: () => setState(() {
                      _editingPhone = false;
                      _phoneCtrl.text = user?.phone ?? '';
                    }),
                    keyboardType: TextInputType.phone,
                  ),

                  const Divider(height: 30),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _statBox(
                        _statsLoaded ? '$_completedSessions' : '-',
                        l.sessionsLabel,
                      ),
                      _statBox(
                        _statsLoaded ? '$_journalStreak' : '-',
                        l.journalStreakLabel,
                      ),
                      _statBox(
                        _statsLoaded
                            ? (_avgMood == 0
                                  ? '—' // Corrected dash
                                  : _avgMood.toStringAsFixed(1))
                            : '—', // Corrected dash
                        l.avgMood,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ), // Container
        );
      },
    );
  }

  Widget _buildInlineField({
    required BuildContext context,
    required String label,
    required TextEditingController controller,
    String? displayValue,
    required bool isEditing,
    required VoidCallback onEditTap,
    required VoidCallback onSave,
    required VoidCallback onCancel,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: isEditing
          ? Column(
              key: ValueKey('editing_$label'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                    color: widget.primaryBlue.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: controller,
                  autofocus: true,
                  keyboardType: keyboardType,
                  style: const TextStyle(fontSize: 15),
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                        color: widget.accentGreen,
                        width: 2,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Spacer(),
                    TextButton(
                      onPressed: onCancel,
                      child: const Text(
                        'Cancel',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      height: 34,
                      child: ElevatedButton(
                        onPressed: _isSaving ? null : onSave,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: widget.accentGreen,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text(
                          'Save',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            )
          : Row(
              key: ValueKey('display_$label'),
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        displayValue ?? controller.text,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onEditTap,
                  icon: Icon(Icons.edit, color: widget.accentGreen, size: 20),
                  tooltip: 'Edit $label',
                ),
              ],
            ),
    );
  }

  Widget _statBox(String value, String label) {
    final lang = Localizations.localeOf(context).languageCode;
    return SizedBox(
      width: 92,
      child: Column(
        children: [
          SizedBox(
            height: 24,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Text(
                value,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: lang == 'en' ? 18 : 16,
                  color: widget.primaryBlue,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: Colors.grey,
              fontSize: lang == 'en' ? 12 : 10.5,
              height: 1.1,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
