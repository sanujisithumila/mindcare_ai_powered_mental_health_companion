import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mindcare_ai_powered_mental_health_companion/l10n/app_localizations.dart';

class TrackingCard extends StatefulWidget {
  const TrackingCard({super.key});

  @override
  State<TrackingCard> createState() => _TrackingCardState();
}

class _TrackingCardState extends State<TrackingCard> {
  List<String> _activeIds = [];
  bool _isLoading = true;

  // Metadata for each tracker id
  static const Map<String, _TrackerMeta> _meta = {
    'mood': _TrackerMeta(
      label: 'Mood',
      icon: Icons.mood_rounded,
      color: Color(0xFF26A69A),
      bg: Color(0xFFE8F5F3),
    ),
    'sleep': _TrackerMeta(
      label: 'Sleep',
      icon: Icons.bedtime_rounded,
      color: Color(0xFF5C7CFA),
      bg: Color(0xFFF0F0FF),
    ),
    'stress': _TrackerMeta(
      label: 'Stress',
      icon: Icons.self_improvement_rounded,
      color: Color(0xFFE57373),
      bg: Color(0xFFFFEEEE),
    ),
    'water': _TrackerMeta(
      label: 'Water',
      icon: Icons.local_drink_rounded,
      color: Color(0xFF4A90E2),
      bg: Color(0xFFEBF3FD),
    ),
    'exercise': _TrackerMeta(
      label: 'Exercise',
      icon: Icons.directions_run_rounded,
      color: Color(0xFF4CAF50),
      bg: Color(0xFFE8F5E9),
    ),
    'journal': _TrackerMeta(
      label: 'Journal',
      icon: Icons.edit_note_rounded,
      color: Color(0xFFF4A261),
      bg: Color(0xFFFFF4EC),
    ),
    'meditation': _TrackerMeta(
      label: 'Meditation',
      icon: Icons.spa_rounded,
      color: Color(0xFF9C6EFA),
      bg: Color(0xFFF3EEFF),
    ),
    'nutrition': _TrackerMeta(
      label: 'Nutrition',
      icon: Icons.restaurant_rounded,
      color: Color(0xFFE76F51),
      bg: Color(0xFFFFF1EC),
    ),
  };

  @override
  void initState() {
    super.initState();
    _loadActiveTrackers();
  }

  Future<void> _loadActiveTrackers() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      setState(() => _isLoading = false);
      return;
    }
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();
      if (doc.exists) {
        final ids = List<String>.from(doc.data()?['activeTrackers'] ?? []);
        setState(() {
          _activeIds = ids;
          _isLoading = false;
        });
        return;
      }
    } catch (_) {}
    setState(() => _isLoading = false);
  }

  void _navigateToCustomize(BuildContext context) {
    Navigator.pushNamed(context, '/personalize_tracking').then((_) {
      // Reload after user saves preferences
      if (mounted) _loadActiveTrackers();
    });
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF0F4FF),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF4A90E2).withValues(alpha: 0.07),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  localizations.yourTracking.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0E365E),
                    letterSpacing: 0.8,
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _navigateToCustomize(context),
                  icon: const Icon(
                    Icons.tune_rounded,
                    size: 17,
                    color: Color(0xFF4A90E2),
                  ),
                  label: Text(
                    localizations.customize,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF4A90E2),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_isLoading)
              const Center(
                child: SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Color(0xFF4A90E2),
                  ),
                ),
              )
            else if (_activeIds.isEmpty) ...[
              Text(
                localizations.noWidgetsActive,
                style: const TextStyle(
                  fontSize: 13.5,
                  color: Color(0xFF7A8FAD),
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () => _navigateToCustomize(context),
                child: Text(
                  localizations.addSome,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: Color(0xFF4A90E2),
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ] else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _activeIds
                    .where((id) => _meta.containsKey(id))
                    .map((id) => _TrackerChip(id: id, meta: _meta[id]!))
                    .toList(),
              ),
          ],
        ),
      ),
    );
  }
}

class _TrackerMeta {
  final String label;
  final IconData icon;
  final Color color;
  final Color bg;
  const _TrackerMeta({
    required this.label,
    required this.icon,
    required this.color,
    required this.bg,
  });
}

class _TrackerChip extends StatelessWidget {
  final String id;
  final _TrackerMeta meta;

  const _TrackerChip({required this.id, required this.meta});

  Future<void> _logValue(BuildContext context) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    double? value;

    switch (id) {
      case 'mood':
      case 'stress':
        value = await _showSliderDialog(
          context,
          title: 'Log ${meta.label}',
          label: id == 'mood'
              ? 'How is your mood? (1–10)'
              : 'Stress level? (1–10)',
          min: 1,
          max: 10,
          initial: 5,
          divisions: 9,
          color: meta.color,
        );
        break;
      case 'sleep':
        value = await _showSliderDialog(
          context,
          title: 'Log Sleep',
          label: 'Hours slept?',
          min: 0,
          max: 12,
          initial: 7,
          divisions: 24,
          color: meta.color,
        );
        break;
      case 'water':
        value = await _showSliderDialog(
          context,
          title: 'Log Water',
          label: 'Glasses of water?',
          min: 0,
          max: 15,
          initial: 8,
          divisions: 15,
          color: meta.color,
        );
        break;
      case 'exercise':
        value = await _showSliderDialog(
          context,
          title: 'Log Exercise',
          label: 'Minutes exercised?',
          min: 0,
          max: 120,
          initial: 30,
          divisions: 24,
          color: meta.color,
        );
        break;
      case 'meditation':
        value = await _showSliderDialog(
          context,
          title: 'Log Meditation',
          label: 'Minutes meditated?',
          min: 0,
          max: 60,
          initial: 10,
          divisions: 12,
          color: meta.color,
        );
        break;
      default:
        return;
    }

    if (value == null) return;

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('tracking_logs')
          .add({
            'type': id,
            'value': value,
            'createdAt': FieldValue.serverTimestamp(),
          });

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${meta.label} logged!'),
            backgroundColor: meta.color,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to save. Please try again.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<double?> _showSliderDialog(
    BuildContext context, {
    required String title,
    required String label,
    required double min,
    required double max,
    required double initial,
    required int divisions,
    required Color color,
  }) async {
    double current = initial;
    return showDialog<double>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 16),
              Text(
                current % 1 == 0
                    ? current.toInt().toString()
                    : current.toStringAsFixed(1),
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Slider(
                value: current,
                min: min,
                max: max,
                divisions: divisions,
                activeColor: color,
                onChanged: (v) => setDialogState(() => current = v),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, current),
              style: ElevatedButton.styleFrom(
                backgroundColor: color,
                foregroundColor: Colors.white,
              ),
              child: const Text('Log'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _logValue(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: meta.bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: meta.color.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(meta.icon, color: meta.color, size: 16),
            const SizedBox(width: 6),
            Text(
              meta.label,
              style: TextStyle(
                color: meta.color,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.add_circle_outline,
              color: meta.color.withValues(alpha: 0.6),
              size: 13,
            ),
          ],
        ),
      ),
    );
  }
}
