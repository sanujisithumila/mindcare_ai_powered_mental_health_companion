import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// â”€â”€â”€ Data model â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class TrackerItem {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final bool isSuggested;
  bool isSelected;

  TrackerItem({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    this.isSuggested = false,
    required this.isSelected,
  });

  TrackerItem copyWith({bool? isSelected}) => TrackerItem(
    id: id,
    title: title,
    description: description,
    icon: icon,
    iconColor: iconColor,
    iconBg: iconBg,
    isSuggested: isSuggested,
    isSelected: isSelected ?? this.isSelected,
  );
}

// â”€â”€â”€ Widget â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class PersonalizeTrackingScreen extends StatefulWidget {
  const PersonalizeTrackingScreen({super.key});

  @override
  State<PersonalizeTrackingScreen> createState() =>
      _PersonalizeTrackingScreenState();
}

class _PersonalizeTrackingScreenState extends State<PersonalizeTrackingScreen> {
  static const Color _navy = Color(0xFF0E365E);
  static const Color _teal = Color(0xFF26A69A);
  static const Color _bg = Color(0xFFF8FAFF);

  final TextEditingController _searchController = TextEditingController();
  bool _isSaving = false;

  final List<TrackerItem> _allTrackers = [
    TrackerItem(
      id: 'mood',
      title: 'Mood Tracker',
      description: 'Track your emotional state daily',
      icon: Icons.mood_rounded,
      iconColor: Color(0xFF26A69A),
      iconBg: Color(0xFFE8F5F3),
      isSuggested: true,
      isSelected: true,
    ),
    TrackerItem(
      id: 'sleep',
      title: 'Sleep Hours',
      description: 'Track your daily sleep duration',
      icon: Icons.bedtime_rounded,
      iconColor: Color(0xFF5C7CFA),
      iconBg: Color(0xFFF0F0FF),
      isSuggested: true,
      isSelected: true,
    ),
    TrackerItem(
      id: 'stress',
      title: 'Stress Level',
      description: 'Rate your stress on a scale of 1–10',
      icon: Icons.self_improvement_rounded,
      iconColor: Color(0xFFE57373),
      iconBg: Color(0xFFFFEEEE),
      isSuggested: true,
      isSelected: true,
    ),
    TrackerItem(
      id: 'water',
      title: 'Water Intake',
      description: 'Track daily hydration goals',
      icon: Icons.local_drink_rounded,
      iconColor: Color(0xFF4A90E2),
      iconBg: Color(0xFFEBF3FD),
      isSelected: false,
    ),
    TrackerItem(
      id: 'exercise',
      title: 'Exercise',
      description: 'Log your physical activity',
      icon: Icons.directions_run_rounded,
      iconColor: Color(0xFF4CAF50),
      iconBg: Color(0xFFE8F5E9),
      isSelected: false,
    ),
    TrackerItem(
      id: 'journal',
      title: 'Journal Entry',
      description: 'Write about your thoughts',
      icon: Icons.edit_note_rounded,
      iconColor: Color(0xFFF4A261),
      iconBg: Color(0xFFFFF4EC),
      isSelected: false,
    ),
    TrackerItem(
      id: 'meditation',
      title: 'Meditation',
      description: 'Track your mindfulness practice',
      icon: Icons.spa_rounded,
      iconColor: Color(0xFF9C6EFA),
      iconBg: Color(0xFFF3EEFF),
      isSelected: false,
    ),
    TrackerItem(
      id: 'nutrition',
      title: 'Nutrition',
      description: 'Track daily meals & nutrition',
      icon: Icons.restaurant_rounded,
      iconColor: Color(0xFFE76F51),
      iconBg: Color(0xFFFFF1EC),
      isSelected: false,
    ),
  ];

  // Home screen widget items
  final List<_WidgetItem> _widgetItems = [
    _WidgetItem(
      id: 'sleep_widget',
      title: 'Sleep Tracker',
      subtitle: 'Shows tonight\'s goal',
      icon: Icons.bedtime_rounded,
      iconColor: Color(0xFF5C7CFA),
      bgColor: Color(0xFFF0F0FF),
      isActive: true,
    ),
    _WidgetItem(
      id: 'hydration_widget',
      title: 'Hydration Tracker',
      subtitle: 'Daily water intake ring',
      icon: Icons.water_drop_rounded,
      iconColor: Color(0xFF4A90E2),
      bgColor: Color(0xFFEBF3FD),
      isActive: false,
    ),
    _WidgetItem(
      id: 'mood_trend',
      title: 'Mood Trend',
      subtitle: 'Weekly mood graph',
      icon: Icons.show_chart_rounded,
      iconColor: Color(0xFF26A69A),
      bgColor: Color(0xFFE8F5F3),
      isActive: true,
    ),
  ];

  // Load saved tracker preferences from Firestore on init
  @override
  void initState() {
    super.initState();
    _loadSavedTrackers();
  }

  Future<void> _loadSavedTrackers() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();
      if (!doc.exists) return;
      final savedIds = List<String>.from(doc.data()?['activeTrackers'] ?? []);
      if (savedIds.isEmpty) return;
      if (mounted) {
        setState(() {
          for (int i = 0; i < _allTrackers.length; i++) {
            _allTrackers[i] = _allTrackers[i].copyWith(
              isSelected: savedIds.contains(_allTrackers[i].id),
            );
          }
        });
      }
    } catch (_) {}
  }

  List<TrackerItem> get _selectedTrackers =>
      _allTrackers.where((t) => t.isSelected).toList();

  List<TrackerItem> get _filteredTrackers {
    final q = _searchController.text.toLowerCase();
    if (q.isEmpty) return _allTrackers;
    return _allTrackers
        .where(
          (t) =>
              t.title.toLowerCase().contains(q) ||
              t.description.toLowerCase().contains(q),
        )
        .toList();
  }

  void _toggle(TrackerItem tracker) {
    setState(() {
      final idx = _allTrackers.indexWhere((t) => t.id == tracker.id);
      if (idx != -1) {
        _allTrackers[idx] = tracker.copyWith(isSelected: !tracker.isSelected);
      }
    });
  }

  void _reorder(int oldIndex, int newIndex) {
    if (oldIndex < newIndex) newIndex -= 1;
    setState(() {
      final sel = _selectedTrackers;
      final item = sel.removeAt(oldIndex);
      sel.insert(newIndex, item);
      // Reflect reorder in _allTrackers
      for (final t in sel) {
        final idx = _allTrackers.indexWhere((a) => a.id == t.id);
        if (idx != -1) _allTrackers[idx] = t;
      }
    });
  }

  void _save() async {
    setState(() => _isSaving = true);
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      final activeIds = _selectedTrackers.map((t) => t.id).toList();
      try {
        await FirebaseFirestore.instance.collection('users').doc(uid).set({
          'activeTrackers': activeIds,
        }, SetOptions(merge: true));
      } catch (_) {}
    }
    if (!mounted) return;
    setState(() => _isSaving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Preferences saved!'),
        backgroundColor: _teal,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: Column(
        children: [
          // â”€â”€ Gradient header â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [_navy, _teal],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                          onPressed: () => Navigator.pop(context),
                          padding: EdgeInsets.zero,
                        ),
                        const Spacer(),
                        // Info button
                        GestureDetector(
                          onTap: () => _showInfo(),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.info_outline_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Customize Tracking',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Pick what you want to track daily',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    const SizedBox(height: 16),
                    // Search bar
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: 'Search trackers…',
                          hintStyle: TextStyle(
                            color: Colors.grey[400],
                            fontSize: 14,
                          ),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: _navy,
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // â”€â”€ Scrollable body â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // â”€ Selected / reorderable trackers â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
                  if (_selectedTrackers.isNotEmpty) ...[
                    _sectionHeader(
                      Icons.check_circle_rounded,
                      'Active Trackers',
                      '${_selectedTrackers.length} selected',
                      _teal,
                    ),
                    ReorderableListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _selectedTrackers.length,
                      onReorder: _reorder,
                      proxyDecorator: (child, index, animation) => child,
                      itemBuilder: (context, index) {
                        final t = _selectedTrackers[index];
                        return _TrackerTile(
                          key: ValueKey(t.id),
                          tracker: t,
                          isSelected: true,
                          isDraggable: true,
                          dragIndex: index,
                          onToggle: () => _toggle(t),
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                  ],

                  // â”€ Available trackers â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
                  if (_filteredTrackers.any((t) => !t.isSelected)) ...[
                    _sectionHeader(
                      Icons.add_circle_outline_rounded,
                      'Available Trackers',
                      null,
                      _navy,
                    ),
                    ..._filteredTrackers
                        .where((t) => !t.isSelected)
                        .map(
                          (t) => _TrackerTile(
                            key: ValueKey(t.id),
                            tracker: t,
                            isSelected: false,
                            isDraggable: false,
                            onToggle: () => _toggle(t),
                          ),
                        ),
                    const SizedBox(height: 8),
                  ],

                  // â”€ Home Screen Widgets â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
                  _sectionHeader(
                    Icons.widgets_rounded,
                    'Home Screen Widgets',
                    null,
                    const Color(0xFF5C7CFA),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'These appear as quick-glance cards on your home screen.',
                      style: TextStyle(fontSize: 12.5, color: Colors.grey[500]),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...List.generate(_widgetItems.length, (i) {
                    final w = _widgetItems[i];
                    return Container(
                      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: w.isActive
                              ? w.iconColor.withValues(alpha: 0.4)
                              : Colors.grey.withValues(alpha: 0.15),
                          width: w.isActive ? 1.5 : 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: w.bgColor,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(w.icon, color: w.iconColor, size: 28),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  w.title,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: _navy,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  w.subtitle,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[500],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch.adaptive(
                            value: w.isActive,
                            activeThumbColor: w.iconColor,
                            onChanged: (val) => setState(
                              () => _widgetItems[i] = w.copyWith(isActive: val),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),

          // â”€â”€ Save Preferences button â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
            child: Container(
              width: double.infinity,
              height: 54,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [_navy, _teal],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: _teal.withValues(alpha: 0.35),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: _isSaving ? null : _save,
                  child: _isSaving
                      ? const Center(
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          ),
                        )
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.save_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Save Preferences',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(
    IconData icon,
    String title,
    String? badge,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: _navy,
              letterSpacing: 0.3,
            ),
          ),
          if (badge != null) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                badge,
                style: TextStyle(
                  fontSize: 11,
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showInfo() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.tips_and_updates_rounded, color: _teal),
            SizedBox(width: 8),
            Text('Tracking Tips'),
          ],
        ),
        content: const Text(
          '• Select 3–5 trackers for the best results\n'
          '• Drag to reorder by priority\n'
          '• Enable Home Screen Widgets for quick access\n'
          '• Consistent tracking leads to better insights',
          style: TextStyle(fontSize: 14, height: 1.6),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Got it',
              style: TextStyle(color: _teal, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

// â”€â”€â”€ Tracker tile widget â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _TrackerTile extends StatelessWidget {
  final TrackerItem tracker;
  final bool isSelected;
  final bool isDraggable;
  final int? dragIndex;
  final VoidCallback onToggle;

  const _TrackerTile({
    required super.key,
    required this.tracker,
    required this.isSelected,
    required this.isDraggable,
    this.dragIndex,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final tile = Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isSelected
              ? tracker.iconColor.withValues(alpha: 0.35)
              : Colors.grey.withValues(alpha: 0.15),
          width: isSelected ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: tracker.iconBg,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(tracker.icon, color: tracker.iconColor, size: 22),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                tracker.title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF0E365E),
                ),
              ),
            ),
            if (tracker.isSuggested)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF4EC),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: const Color(0xFFF4A261).withValues(alpha: 0.4),
                  ),
                ),
                child: const Text(
                  'Suggested',
                  style: TextStyle(
                    fontSize: 10,
                    color: Color(0xFFF4A261),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(
            tracker.description,
            style: TextStyle(fontSize: 12, color: Colors.grey[500]),
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Checkbox
            GestureDetector(
              onTap: onToggle,
              child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: isSelected ? tracker.iconColor : Colors.transparent,
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(
                    color: isSelected
                        ? tracker.iconColor
                        : Colors.grey.withValues(alpha: 0.4),
                    width: 1.5,
                  ),
                ),
                child: isSelected
                    ? const Icon(
                        Icons.check_rounded,
                        color: Colors.white,
                        size: 16,
                      )
                    : null,
              ),
            ),
            // Drag handle (selected only)
            if (isDraggable && dragIndex != null) ...[
              const SizedBox(width: 8),
              ReorderableDragStartListener(
                index: dragIndex!,
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    Icons.drag_handle_rounded,
                    color: Color(0xFFBBBBBB),
                    size: 20,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
    return tile;
  }
}

// â”€â”€â”€ Home screen widget item model â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _WidgetItem {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  bool isActive;

  _WidgetItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.isActive,
  });

  _WidgetItem copyWith({bool? isActive}) => _WidgetItem(
    id: id,
    title: title,
    subtitle: subtitle,
    icon: icon,
    iconColor: iconColor,
    bgColor: bgColor,
    isActive: isActive ?? this.isActive,
  );
}
