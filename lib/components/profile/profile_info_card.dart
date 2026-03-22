import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../../services/journal_service.dart';
import '../../services/mood_service.dart';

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
  // â”€â”€ Inline-edit state â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  bool _editingName = false;
  bool _editingPhone = false;
  bool _isSaving = false;

  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;

  // â”€â”€ Stats â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  int _journalStreak = 0;
  double _avgMood = 0;
  bool _statsLoaded = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController();
    _phoneCtrl = TextEditingController();
    _loadStats();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  // â”€â”€ Load journal streak + avg mood â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  Future<void> _loadStats() async {
    final journalStats = await JournalService().getJournalStats();
    final weeklyMoods = await MoodService().getWeeklyMoods();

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
        _statsLoaded = true;
      });
    }
  }

  // â”€â”€ Save handler â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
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
            '$field updated!',
            style: TextStyle(color: widget.primaryBlue),
          ),
          backgroundColor: const Color(0xFFE0F7FA),
        ),
      );
    }
  }

  // â”€â”€ Build â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  @override
  Widget build(BuildContext context) {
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
                    'Profile Info',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: widget.primaryBlue,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 15),

                  // â”€â”€ Full Name â”€â”€
                  _buildInlineField(
                    context: context,
                    label: 'Full Name',
                    controller: _nameCtrl,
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

                  // â”€â”€ Phone â”€â”€
                  _buildInlineField(
                    context: context,
                    label: 'Phone Number',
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

                  // â”€â”€ Stats row â”€â”€
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _statBox('12', 'Sessions'),
                      _statBox(
                        _statsLoaded ? '$_journalStreak' : '”',
                        'Journal Streak',
                      ),
                      _statBox(
                        _statsLoaded
                            ? (_avgMood == 0
                                  ? '—' // Corrected dash
                                  : _avgMood.toStringAsFixed(1))
                            : '—', // Corrected dash
                        'Avg Mood',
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

  // â”€â”€ Inline-editable field â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  Widget _buildInlineField({
    required BuildContext context,
    required String label,
    required TextEditingController controller,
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
                        controller.text,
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
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: widget.primaryBlue,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(color: Colors.grey, fontSize: 12),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
