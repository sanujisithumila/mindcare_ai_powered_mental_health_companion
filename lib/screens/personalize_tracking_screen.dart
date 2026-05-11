import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class TrackerItem {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  bool isSelected;

  TrackerItem({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.isSelected,
  });

  TrackerItem copyWith({bool? isSelected}) => TrackerItem(
    id: id,
    title: title,
    description: description,
    icon: icon,
    iconColor: iconColor,
    iconBg: iconBg,
    isSelected: isSelected ?? this.isSelected,
  );
}

class PersonalizeTrackingScreen extends StatefulWidget {
  const PersonalizeTrackingScreen({super.key});

  @override
  State<PersonalizeTrackingScreen> createState() =>
      _PersonalizeTrackingScreenState();
}

class _PersonalizeTrackingScreenState extends State<PersonalizeTrackingScreen> {
  static const Color _gold = Color(0xFFF2C66F);
  static const Color _sage = Color(0xFFB9D8B3);
  static const Color _bg = Color(0xFFFFFCF5);

  final TextEditingController _searchController = TextEditingController();
  bool _isSaving = false;

  List<TrackerItem> _allTrackers = [];
  String? _lastLocaleCode;
  bool _loadedSaved = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final localeCode = Localizations.localeOf(context).languageCode;
    if (_lastLocaleCode == localeCode) return;

    final previouslySelected = _allTrackers
        .where((t) => t.isSelected)
        .map((t) => t.id)
        .toSet();

    _allTrackers = _buildTrackers(selectedIds: previouslySelected);
    _lastLocaleCode = localeCode;

    if (!_loadedSaved) {
      _loadedSaved = true;
      _loadSavedTrackers();
    } else {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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

      final savedIds = List<String>.from(
        doc.data()?['activeTrackers'] ?? const [],
      );
      if (savedIds.isEmpty) return;

      if (!mounted) return;
      setState(() {
        for (var i = 0; i < _allTrackers.length; i++) {
          _allTrackers[i] = _allTrackers[i].copyWith(
            isSelected: savedIds.contains(_allTrackers[i].id),
          );
        }
      });
    } catch (_) {}
  }

  List<TrackerItem> get _selectedTrackers =>
      _allTrackers.where((t) => t.isSelected).toList();

  List<TrackerItem> get _availableTrackers {
    final q = _searchController.text.trim().toLowerCase();
    return _allTrackers.where((t) {
      if (t.isSelected) return false;
      if (q.isEmpty) return true;
      return t.title.toLowerCase().contains(q) ||
          t.description.toLowerCase().contains(q);
    }).toList();
  }

  String _t(String en, String si, String ta) {
    final code = Localizations.localeOf(context).languageCode;
    if (code == 'si') return si;
    if (code == 'ta') return ta;
    return en;
  }

  List<TrackerItem> _buildTrackers({Set<String>? selectedIds}) {
    final selected = selectedIds ?? {'sleep', 'power', 'water'};
    return [
      TrackerItem(
        id: 'sleep',
        title: _t('Sleep', 'නින්ද', 'தூக்கம்'),
        description: _t(
          'Track your sleep duration',
          'ඔබේ නිදාගන්නා කාලය අනුගමනය කරන්න',
          'உங்கள் தூக்க காலத்தை கண்காணிக்கவும்',
        ),
        icon: Icons.bedtime_rounded,
        iconColor: const Color(0xFF5C7CFA),
        iconBg: const Color(0xFFF0F0FF),
        isSelected: selected.contains('sleep'),
      ),
      TrackerItem(
        id: 'power',
        title: _t('Power', 'ශක්තිය', 'சக்தி'),
        description: _t(
          'Track your daily energy level',
          'ඔබේ දෛනික ශක්ති මට්ටම අනුගමනය කරන්න',
          'உங்கள் தினசரி சக்தி நிலையை கண்காணிக்கவும்',
        ),
        icon: Icons.bolt_rounded,
        iconColor: const Color(0xFFF4A261),
        iconBg: const Color(0xFFFFF2E7),
        isSelected: selected.contains('power'),
      ),
      TrackerItem(
        id: 'water',
        title: _t('Water Intake', 'ජලය පානය', 'நீர் உட்கொள்வது'),
        description: _t(
          'Track your hydration during the day',
          'දිනයේදී ඔබේ ජලය ගන්නා ආකාරය අනුගමනය කරන්න',
          'நாளில் உங்கள் நீர் உட்கொள்ளலை கண்காணிக்கவும்',
        ),
        icon: Icons.local_drink_rounded,
        iconColor: const Color(0xFF4A90E2),
        iconBg: const Color(0xFFEBF3FD),
        isSelected: selected.contains('water'),
      ),
      TrackerItem(
        id: 'exercise',
        title: _t('Exercise', 'ව්‍යායාම', 'உடற்பயிற்சி'),
        description: _t(
          'Track active minutes',
          'ක්‍රියාකාරී මිනිත්තු අනුගමනය කරන්න',
          'செயல்பாட்டில் உள்ள நிமிடங்களை கண்காணிக்கவும்',
        ),
        icon: Icons.directions_run_rounded,
        iconColor: const Color(0xFF4CAF50),
        iconBg: const Color(0xFFE8F5E9),
        isSelected: selected.contains('exercise'),
      ),
      TrackerItem(
        id: 'meditation',
        title: _t('Meditation', 'භාවනා', 'தியானம்'),
        description: _t(
          'Track mindful minutes',
          'සිතන මිනිත්තු අනුගමනය කරන්න',
          'மனதிற்கேற்ப நிமிடங்களை கண்காணிக்கவும்',
        ),
        icon: Icons.spa_rounded,
        iconColor: const Color(0xFF26A69A),
        iconBg: const Color(0xFFE8F5F3),
        isSelected: selected.contains('meditation'),
      ),
      TrackerItem(
        id: 'nutrition',
        title: _t('Nutrition', 'පෝෂණය', 'ஊட்டச்சத்து'),
        description: _t(
          'Track meal quality each day',
          'දිනපතා ආහාර ගුණාත්මකත්වය අනුගමනය කරන්න',
          'தினமும் உணவின் தரத்தை கண்காணிக்கவும்',
        ),
        icon: Icons.restaurant_rounded,
        iconColor: const Color(0xFF8E7CC3),
        iconBg: const Color(0xFFF2EDFA),
        isSelected: selected.contains('nutrition'),
      ),
    ];
  }

  void _setSelected(String id, bool selected) {
    final index = _allTrackers.indexWhere((t) => t.id == id);
    if (index == -1) return;
    setState(() {
      _allTrackers[index] = _allTrackers[index].copyWith(isSelected: selected);
    });
  }

  void _reorderActive(int oldIndex, int newIndex) {
    if (oldIndex < newIndex) newIndex -= 1;
    final selected = _selectedTrackers;
    final item = selected.removeAt(oldIndex);
    selected.insert(newIndex, item);

    setState(() {
      for (final tracker in selected) {
        final idx = _allTrackers.indexWhere((t) => t.id == tracker.id);
        if (idx != -1) {
          _allTrackers.removeAt(idx);
        }
      }
      _allTrackers.insertAll(
        0,
        selected.map((e) => e.copyWith(isSelected: true)),
      );
    });
  }

  Future<void> _save() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    setState(() => _isSaving = true);
    final activeIds = _selectedTrackers.map((e) => e.id).toList();

    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'activeTrackers': activeIds,
      }, SetOptions(merge: true));

      if (!mounted) return;
      Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _t(
              'Could not save tracker setup. Please try again.',
              'ට්‍රැකර් සැකසුම සුරකින නොහැකි විය. නැවත උත්සාහ කරන්න.',
              'கண்காணிப்பு அமைப்பை சேமிக்க முடியவில்லை. மீண்டும் முயற்சிக்கவும்.',
            ),
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: Column(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [_gold, _sage],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: Color(0xFF5D4A1F),
                            size: 18,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            _t(
                              'Customize Tracking',
                              'අරවීක්ෂණ සකස් කරන්න',
                              'கண்காணிப்பை தனிப்பயனாக்கவும்',
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                            style: const TextStyle(
                              color: Color(0xFF5D4A1F),
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Container(
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: _t(
                            'Search trackers',
                            'අරවීක්ෂණ සොයන්න',
                            'கண்காணிப்புகளைத் தேடு',
                          ),
                          prefixIcon: Icon(Icons.search_rounded),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle(
                    _t(
                      'Active Trackers',
                      'සක්‍රිය ට්‍රැකර්',
                      'செயலில் கண்காணிப்பு',
                    ),
                    _t(
                      '${_selectedTrackers.length} selected',
                      'තේරූ ප්‍රමාණය ${_selectedTrackers.length}',
                      '${_selectedTrackers.length} தேர்வு',
                    ),
                  ),
                  if (_selectedTrackers.isEmpty)
                    _emptyHint(
                      _t(
                        'Add trackers below to show quick-glance cards on Home.',
                        'Home පිටුවේ කාඩ් පෙන්වීමට පහතින් ට්‍රැකර් එක් කරන්න.',
                        'Home-இல் கார்டுகளை காட்ட கீழே கண்காணிப்புகளை சேர்க்கவும்.',
                      ),
                    )
                  else
                    ReorderableListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _selectedTrackers.length,
                      onReorder: _reorderActive,
                      itemBuilder: (context, index) {
                        final item = _selectedTrackers[index];
                        return _TrackerTile(
                          key: ValueKey(item.id),
                          tracker: item,
                          selected: true,
                          showDrag: true,
                          dragIndex: index,
                          actionLabel: _t('Remove', 'ඉවත් කරන්න', 'அகற்று'),
                          onAction: () => _setSelected(item.id, false),
                        );
                      },
                    ),
                  const SizedBox(height: 12),
                  _sectionTitle(
                    _t(
                      'Available Trackers',
                      'ලබා ගත හැකි අරවීක්ෂණ',
                      'கிடைக்கும் கண்காணிப்பு',
                    ),
                    null,
                  ),
                  if (_availableTrackers.isEmpty)
                    _emptyHint(
                      _t(
                        'No more trackers match your search.',
                        'ඔබගේ සෙවුමට ගැලපෙන ට්‍රැකර් නැත.',
                        'உங்கள் தேடலுக்கு பொருந்தும் கண்காணிப்புகள் இல்லை.',
                      ),
                    )
                  else
                    ..._availableTrackers.map(
                      (item) => _TrackerTile(
                        key: ValueKey('available_${item.id}'),
                        tracker: item,
                        selected: false,
                        showDrag: false,
                        actionLabel: _t('Add', 'එක් කරන්න', 'சேர்'),
                        onAction: () => _setSelected(item.id, true),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 18),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.07),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5D4A1F),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        _t(
                          'Save Tracking Setup',
                          'අරවීක්ෂණ සුරකින්න',
                          'கண்காணிப்பு அமைப்பைச் சேமிக்கவும்',
                        ),
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, String? badge) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 2, 2, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF5D4A1F),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (badge != null) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFE7F6F4),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                badge,
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF4D7A63),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _emptyHint(String text) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFDDE7F0)),
      ),
      child: Text(
        text,
        style: const TextStyle(color: Color(0xFF607D8B), fontSize: 12.5),
      ),
    );
  }
}

class _TrackerTile extends StatelessWidget {
  final TrackerItem tracker;
  final bool selected;
  final bool showDrag;
  final int? dragIndex;
  final String actionLabel;
  final VoidCallback onAction;

  const _TrackerTile({
    required super.key,
    required this.tracker,
    required this.selected,
    required this.showDrag,
    this.dragIndex,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final tile = Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: selected
              ? tracker.iconColor.withValues(alpha: 0.4)
              : const Color(0xFFDCE6F0),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: tracker.iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(tracker.icon, color: tracker.iconColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tracker.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0E365E),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  tracker.description,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF607D8B),
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: selected
                  ? const Color(0xFFD85A5A)
                  : const Color(0xFF00BFA5),
            ),
            child: Text(
              actionLabel,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
            ),
          ),
          if (showDrag && dragIndex != null)
            ReorderableDragStartListener(
              index: dragIndex!,
              child: const Padding(
                padding: EdgeInsets.all(4),
                child: Icon(
                  Icons.drag_handle_rounded,
                  color: Color(0xFF9CAABC),
                ),
              ),
            ),
        ],
      ),
    );

    return tile;
  }
}
