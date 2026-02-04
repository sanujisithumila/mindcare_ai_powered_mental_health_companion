import 'package:flutter/material.dart';

class PersonalizeTrackingScreen extends StatefulWidget {
  const PersonalizeTrackingScreen({super.key});

  @override
  State<PersonalizeTrackingScreen> createState() =>
      _PersonalizeTrackingScreenState();
}

class _PersonalizeTrackingScreenState extends State<PersonalizeTrackingScreen> {
  final List<TrackerItem> _allTrackers = [
    TrackerItem(
      id: 'sleep',
      title: 'Sleep Hours',
      description: 'Track your daily sleep duration',
      isSelected: true,
      icon: Icons.bedtime_outlined,
    ),
    TrackerItem(
      id: 'stress',
      title: 'Stress Level (1–10)',
      description: 'Rate your stress on a scale of 1-10',
      isSelected: true,
      icon: Icons.emoji_emotions_outlined,
    ),
    TrackerItem(
      id: 'exercise',
      title: 'Exercise',
      description: 'Log your physical activity',
      isSelected: false,
      icon: Icons.directions_run_outlined,
    ),
    TrackerItem(
      id: 'journal',
      title: 'Journal Entry',
      description: 'Write about your thoughts and feelings',
      isSelected: false,
      icon: Icons.edit_note_outlined,
    ),
    TrackerItem(
      id: 'water',
      title: 'Water Intake',
      description: 'Track daily hydration',
      isSelected: false,
      icon: Icons.local_drink_outlined,
    ),
    TrackerItem(
      id: 'mood',
      title: 'Mood Tracker',
      description: 'Track your emotional state throughout the day',
      isSelected: true,
      icon: Icons.mood_outlined,
    ),
    TrackerItem(
      id: 'meditation',
      title: 'Meditation',
      description: 'Track your mindfulness practice',
      isSelected: false,
      icon: Icons.self_improvement_outlined,
    ),
    TrackerItem(
      id: 'nutrition',
      title: 'Nutrition',
      description: 'Track your daily meals and nutrition',
      isSelected: false,
      icon: Icons.restaurant_outlined,
    ),
  ];

  final List<TrackerItem> _selectedTrackers = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initializeSelectedTrackers();
  }

  void _initializeSelectedTrackers() {
    _selectedTrackers.clear();
    _selectedTrackers.addAll(
      _allTrackers.where((tracker) => tracker.isSelected),
    );
  }

  List<TrackerItem> get _filteredTrackers {
    final searchText = _searchController.text.toLowerCase();
    if (searchText.isEmpty) {
      return _allTrackers;
    }
    return _allTrackers.where((tracker) {
      return tracker.title.toLowerCase().contains(searchText) ||
          tracker.description.toLowerCase().contains(searchText);
    }).toList();
  }

  void _toggleTrackerSelection(TrackerItem tracker) {
    setState(() {
      final index = _allTrackers.indexWhere((t) => t.id == tracker.id);
      if (index != -1) {
        _allTrackers[index] = tracker.copyWith(isSelected: !tracker.isSelected);
        _initializeSelectedTrackers();
      }
    });
  }

  void _reorderTracker(int oldIndex, int newIndex) {
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }
    setState(() {
      final item = _selectedTrackers.removeAt(oldIndex);
      _selectedTrackers.insert(newIndex, item);
    });
  }

  void _savePreferences() {
    // Save to Firebase or local storage
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      appBar: AppBar(
        title: const Text(
          'Personalize Your Tracking',
          style: TextStyle(
            color: Color(0xFF0E365E),
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Color(0xFF0E365E),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.info_outline_rounded,
              color: Color(0xFF0E365E),
            ),
            onPressed: () {
              _showInfoDialog(context);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Header Section
          Container(
            padding: const EdgeInsets.all(20),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Customize Mood Tracker',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF0E365E),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Select and organize the metrics you want to track daily',
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                ),
                const SizedBox(height: 20),
                // Search Bar
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F8FF),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFF0E365E).withOpacity(0.1),
                    ),
                  ),
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      hintText: 'Search trackers...',
                      border: InputBorder.none,
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: Color(0xFF0E365E),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),

          // Selected Trackers Section
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  if (_selectedTrackers.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.all(20),
                      color: Colors.white,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.check_circle_rounded,
                                color: Color(0xFF00BFA5),
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'Selected Trackers',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF0E365E),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFF00BFA5,
                                  ).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${_selectedTrackers.length} selected',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF00BFA5),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Drag and drop to reorder your tracking priority',
                            style: TextStyle(fontSize: 13, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    ReorderableListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _selectedTrackers.length,
                      onReorder: _reorderTracker,
                      itemBuilder: (context, index) {
                        final tracker = _selectedTrackers[index];
                        return _buildTrackerCard(
                          tracker,
                          isSelected: true,
                          index: index,
                          key: ValueKey(tracker.id),
                        );
                      },
                    ),
                    const SizedBox(height: 4),
                  ],

                  // Available Trackers Section
                  Container(
                    padding: const EdgeInsets.all(20),
                    color: Colors.white,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Available Trackers',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF0E365E),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${_allTrackers.length - _selectedTrackers.length} more available',
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _filteredTrackers.length,
                    itemBuilder: (context, index) {
                      final tracker = _filteredTrackers[index];
                      if (_selectedTrackers.contains(tracker)) {
                        return const SizedBox.shrink();
                      }
                      return _buildTrackerCard(
                        tracker,
                        isSelected: false,
                        key: ValueKey(tracker.id),
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildTrackerCard(
    TrackerItem tracker, {
    required bool isSelected,
    int? index,
    required ValueKey<String> key,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0E365E).withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: isSelected
          ? ReorderableDragStartListener(
              index: index!,
              key: ValueKey(tracker.id),
              child: _buildTrackerContent(tracker, isSelected),
            )
          : _buildTrackerContent(tracker, isSelected),
    );
  }

  Widget _buildTrackerContent(TrackerItem tracker, bool isSelected) {
    return ListTile(
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF00BFA5).withOpacity(0.1)
              : const Color(0xFFF3F8FF),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          tracker.icon,
          color: isSelected ? const Color(0xFF00BFA5) : const Color(0xFF0E365E),
        ),
      ),
      title: Text(
        tracker.title,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: const Color(0xFF0E365E),
        ),
      ),
      subtitle: Text(
        tracker.description,
        style: const TextStyle(fontSize: 13, color: Colors.grey),
      ),
      trailing: isSelected
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.drag_handle_rounded, color: Colors.grey),
                const SizedBox(width: 16),
                IconButton(
                  icon: const Icon(
                    Icons.check_circle_rounded,
                    color: Color(0xFF00BFA5),
                  ),
                  onPressed: () => _toggleTrackerSelection(tracker),
                ),
              ],
            )
          : IconButton(
              icon: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFF0E365E).withOpacity(0.3),
                  ),
                ),
                child: const Icon(Icons.add_rounded, size: 18),
              ),
              onPressed: () => _toggleTrackerSelection(tracker),
            ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SizedBox(
        height: 56,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0E365E),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
            elevation: 4,
          ),
          onPressed: _savePreferences,
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.save_rounded, color: Colors.white),
              SizedBox(width: 10),
              Text(
                'Save Preferences',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.info_outline_rounded, color: Color(0xFF0E365E)),
            SizedBox(width: 10),
            Text('Tracking Tips'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '• Select 3-5 trackers for best results\n'
              '• Reorder trackers based on priority\n'
              '• Track consistently for better insights\n'
              '• You can change preferences anytime',
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }
}

class TrackerItem {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  bool isSelected;

  TrackerItem({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.isSelected,
  });

  TrackerItem copyWith({
    String? id,
    String? title,
    String? description,
    IconData? icon,
    bool? isSelected,
  }) {
    return TrackerItem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      isSelected: isSelected ?? this.isSelected,
    );
  }
}
