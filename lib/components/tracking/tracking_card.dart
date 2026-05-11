import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:mindcare_ai_powered_mental_health_companion/l10n/app_localizations.dart';

class TrackingCard extends StatefulWidget {
  const TrackingCard({super.key});

  @override
  State<TrackingCard> createState() => _TrackingCardState();
}

class _TrackingCardState extends State<TrackingCard> {
  List<String> _activeIds = [];
  bool _isLoading = true;
  static const List<String> _preferredOrder = [
    'sleep',
    'power',
    'water',
    'exercise',
    'meditation',
    'nutrition',
  ];

  static const Map<String, _TrackerMeta> _meta = {
    'sleep': _TrackerMeta(
      label: 'Sleep',
      icon: Icons.bedtime_rounded,
      color: Color(0xFF5C7CFA),
      bg: Color(0xFFF0F0FF),
      unit: 'h',
    ),
    'power': _TrackerMeta(
      label: 'Power',
      icon: Icons.bolt_rounded,
      color: Color(0xFFF4A261),
      bg: Color(0xFFFFF2E7),
      unit: '/10',
    ),
    'water': _TrackerMeta(
      label: 'Water Intake',
      icon: Icons.local_drink_rounded,
      color: Color(0xFF4A90E2),
      bg: Color(0xFFEBF3FD),
      unit: 'glass',
    ),
    'exercise': _TrackerMeta(
      label: 'Exercise',
      icon: Icons.directions_run_rounded,
      color: Color(0xFF4CAF50),
      bg: Color(0xFFE8F5E9),
      unit: 'min',
    ),
    'meditation': _TrackerMeta(
      label: 'Meditation',
      icon: Icons.spa_rounded,
      color: Color(0xFF26A69A),
      bg: Color(0xFFE8F5F3),
      unit: 'min',
    ),
    'nutrition': _TrackerMeta(
      label: 'Nutrition',
      icon: Icons.restaurant_rounded,
      color: Color(0xFF8E7CC3),
      bg: Color(0xFFF2EDFA),
      unit: '/5',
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
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();
      final ids = List<String>.from(doc.data()?['activeTrackers'] ?? const []);
      if (!mounted) return;
      setState(() {
        _activeIds = ids.where(_meta.containsKey).toList()
          ..sort(
            (a, b) => _preferredOrder
                .indexOf(a)
                .compareTo(_preferredOrder.indexOf(b)),
          );
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  void _openCustomize(BuildContext context) {
    Navigator.pushNamed(context, '/personalize_tracking').then((_) {
      if (mounted) _loadActiveTrackers();
    });
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final localizations = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
        decoration: BoxDecoration(
          color: const Color(0xFFF0F4FF),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFDCE6F2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    localizations.yourTracking.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0E365E),
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _openCustomize(context),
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
            const SizedBox(height: 4),
            Text(
              localizations.tapTrackerCardToLog,
              style: TextStyle(
                color: Color(0xFF607D8B),
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 10),
            if (_isLoading)
              const Center(
                child: SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            else if (uid == null || _activeIds.isEmpty)
              _emptyState(context)
            else
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .doc(uid)
                    .collection('tracking_logs')
                    .orderBy('createdAt', descending: true)
                    .limit(120)
                    .snapshots(),
                builder: (context, snapshot) {
                  final latestValues = <String, double>{};
                  for (final doc in snapshot.data?.docs ?? const []) {
                    final data = doc.data();
                    final type = (data['type'] as String?) ?? '';
                    if (type.isEmpty || latestValues.containsKey(type)) {
                      continue;
                    }
                    latestValues[type] =
                        (data['value'] as num?)?.toDouble() ?? 0;
                  }

                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _activeIds.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                          childAspectRatio: 2.15,
                        ),
                    itemBuilder: (context, index) {
                      final id = _activeIds[index];
                      final meta = _meta[id]!;
                      return _QuickTrackerCard(
                        uid: uid,
                        trackerId: id,
                        meta: meta,
                        latestValue: latestValues[id],
                      );
                    },
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFDCE6F2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            localizations.noWidgetsActive,
            style: const TextStyle(fontSize: 13.5, color: Color(0xFF7A8FAD)),
          ),
          const SizedBox(height: 6),
          GestureDetector(
            onTap: () => _openCustomize(context),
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
        ],
      ),
    );
  }
}

class _QuickTrackerCard extends StatelessWidget {
  final String uid;
  final String trackerId;
  final _TrackerMeta meta;
  final double? latestValue;

  const _QuickTrackerCard({
    required this.uid,
    required this.trackerId,
    required this.meta,
    required this.latestValue,
  });

  String _t(BuildContext context, String en, String si, String ta) {
    final code = Localizations.localeOf(context).languageCode;
    if (code == 'si') return si;
    if (code == 'ta') return ta;
    return en;
  }

  String _label(BuildContext context) {
    switch (trackerId) {
      case 'sleep':
        return AppLocalizations.of(context)!.sleep;
      case 'meditation':
        return AppLocalizations.of(context)!.meditation;
      case 'exercise':
        return _t(context, 'Exercise', 'ව්‍යායාම', 'உடற்பயிற்சி');
      case 'water':
        return _t(context, 'Water Intake', 'ජලය පානය', 'நீர் உட்கொள்வது');
      case 'power':
        return _t(context, 'Power', 'ශක්තිය', 'சக்தி');
      case 'nutrition':
        return _t(context, 'Nutrition', 'පෝෂණය', 'ஊட்டச்சத்து');
      default:
        return meta.label;
    }
  }

  String _unit(BuildContext context) {
    switch (trackerId) {
      case 'sleep':
        return _t(context, 'h', 'පැ', 'மணி');
      case 'power':
        return '/10';
      case 'water':
        return _t(context, 'glass', 'ග්ලාස්', 'கிளாஸ்');
      case 'exercise':
      case 'meditation':
        return _t(context, 'min', 'මිනි', 'நிமி');
      case 'nutrition':
        return '/5';
      default:
        return meta.unit;
    }
  }

  Future<void> _logValue(BuildContext context) async {
    final value = await _showInput(context);
    if (value == null) return;

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('tracking_logs')
          .add({
            'type': trackerId,
            'value': value,
            'createdAt': FieldValue.serverTimestamp(),
          });

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${_label(context)} ${_t(context, 'logged.', 'සටහන් කළා.', 'பதிவு செய்யப்பட்டது.')}',
          ),
          backgroundColor: const Color(0xFFF2C94C),
          duration: const Duration(seconds: 1),
        ),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _t(
              context,
              'Failed to save. Please try again.',
              'සුරැකීම අසාර්ථකයි. නැවත උත්සාහ කරන්න.',
              'சேமிக்க முடியவில்லை. மீண்டும் முயற்சிக்கவும்.',
            ),
          ),
          backgroundColor: Color(0xFFF2C94C),
        ),
      );
    }
  }

  Future<double?> _showInput(BuildContext context) {
    switch (trackerId) {
      case 'sleep':
        return _slider(
          context,
          0,
          12,
          7,
          24,
          _t(context, 'Hours slept', 'නිදාගත් පැය', 'தூங்கிய மணிநேரம்'),
        );
      case 'power':
        return _slider(
          context,
          1,
          10,
          6,
          9,
          _t(context, 'Energy level', 'ශක්ති මට්ටම', 'சக்தி நிலை'),
        );
      case 'water':
        return _slider(
          context,
          0,
          16,
          8,
          16,
          _t(
            context,
            'Glasses of water',
            'ජල ග්ලාස් ගණන',
            'தண்ணீர் கிளாஸ் எண்ணிக்கை',
          ),
        );
      case 'exercise':
        return _slider(
          context,
          0,
          120,
          30,
          24,
          _t(
            context,
            'Minutes exercised',
            'ව්‍යායාම කළ මිනිත්තු',
            'உடற்பயிற்சி நிமிடங்கள்',
          ),
        );
      case 'meditation':
        return _slider(
          context,
          0,
          60,
          10,
          12,
          _t(
            context,
            'Minutes meditated',
            'භාවනා කළ මිනිත්තු',
            'தியான நிமிடங்கள்',
          ),
        );
      case 'nutrition':
      default:
        return _slider(
          context,
          1,
          5,
          3,
          4,
          _t(
            context,
            'Meal quality rating',
            'ආහාර ගුණාත්මක ඇගයීම',
            'உணவுத் தர மதிப்பீடு',
          ),
        );
    }
  }

  Future<double?> _slider(
    BuildContext context,
    double min,
    double max,
    double initial,
    int divisions,
    String label,
  ) async {
    double current = initial;
    return showDialog<double>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateDialog) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          title: Text(
            _label(context),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, style: const TextStyle(color: Color(0xFF607D8B))),
              const SizedBox(height: 12),
              Text(
                current % 1 == 0
                    ? current.toInt().toString()
                    : current.toStringAsFixed(1),
                style: TextStyle(
                  color: meta.color,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Slider(
                value: current,
                min: min,
                max: max,
                divisions: divisions,
                activeColor: meta.color,
                onChanged: (v) => setStateDialog(() => current = v),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(AppLocalizations.of(context)!.cancel),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, current),
              style: ElevatedButton.styleFrom(backgroundColor: meta.color),
              child: Text(AppLocalizations.of(context)!.log),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final display = latestValue == null
        ? _t(
            context,
            'Tap to log',
            'සටහන් කිරීමට තට්ටු කරන්න',
            'பதிவு செய்ய தட்டவும்',
          )
        : latestValue! % 1 == 0
        ? '${latestValue!.toInt()} ${_unit(context)}'
        : '${latestValue!.toStringAsFixed(1)} ${_unit(context)}';

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => _logValue(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: meta.color.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: meta.bg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(meta.icon, color: meta.color, size: 20),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _label(context),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF0E365E),
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    display,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: latestValue == null
                          ? const Color(0xFF78909C)
                          : meta.color,
                      fontWeight: FontWeight.w600,
                      fontSize: 10.8,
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

class _TrackerMeta {
  final String label;
  final IconData icon;
  final Color color;
  final Color bg;
  final String unit;

  const _TrackerMeta({
    required this.label,
    required this.icon,
    required this.color,
    required this.bg,
    required this.unit,
  });
}
