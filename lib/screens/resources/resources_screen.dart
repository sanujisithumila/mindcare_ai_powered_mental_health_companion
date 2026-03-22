import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mindcare_ai_powered_mental_health_companion/l10n/app_localizations.dart';
import 'package:mindcare_ai_powered_mental_health_companion/models/video_model.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/resources/category_playlist_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/resources/dynamic_playlist_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/resources/progress_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/resources/video_player_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/video_service.dart';

// ResourcesScreen – library-style wellness resources with chip filters
class ResourcesScreen extends StatefulWidget {
  const ResourcesScreen({super.key});

  @override
  State<ResourcesScreen> createState() => _ResourcesScreenState();
}

class _ResourcesScreenState extends State<ResourcesScreen>
    with SingleTickerProviderStateMixin {
  static const Color _dark = Color(0xFF0E365E);
  static const Color _teal = Color(0xFF00BFA5);

  String _searchQuery = '';
  String _selectedCategoryKey = 'all';
  bool _compactHeader = false;
  Map<String, int> _categoryCounts = {};
  int _favCount = 0;
  int _recentCount = 0;
  final TextEditingController _searchCtrl = TextEditingController();
  late final AnimationController _headerGlowCtrl;

  @override
  void initState() {
    super.initState();
    _headerGlowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);
    _seedIfEmptyAndRefreshMetadata();
    _loadStats();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _headerGlowCtrl.dispose();
    super.dispose();
  }

  Future<void> _seedIfEmptyAndRefreshMetadata() async {
    try {
      final empty = !(await VideoService().hasVideos());
      if (empty) await VideoService().seedSampleVideos();
      await VideoService().refreshMissingVideoMetadata();
    } catch (_) {}
  }

  Future<void> _loadStats() async {
    final counts = await VideoService().getVideosCountByCategory();
    final favs = await VideoService().getFavoriteVideos();
    final recents = await VideoService().getRecentlyWatchedVideos();
    if (mounted) {
      setState(() {
        _categoryCounts = counts;
        _favCount = favs.length;
        _recentCount = recents.length;
      });
    }
  }

  // ── Category definitions ─────────────────────────────────────────────────
  List<Map<String, dynamic>> _getCategories(AppLocalizations l) => [
    {
      'name': l.all,
      'key': 'all',
      'icon': Icons.grid_view_rounded,
      'color': _teal,
    },
    {
      'name': l.meditation,
      'key': 'meditation',
      'icon': Icons.self_improvement,
      'color': const Color(0xFF5C6BC0),
    },
    {
      'name': l.therapy,
      'key': 'therapy',
      'icon': Icons.psychology,
      'color': const Color(0xFF26A69A),
    },
    {
      'name': l.breathing,
      'key': 'breathing',
      'icon': Icons.air,
      'color': const Color(0xFF29B6F6),
    },
    {
      'name': l.sleep,
      'key': 'sleep',
      'icon': Icons.nightlight_round,
      'color': const Color(0xFF7E57C2),
    },
    {
      'name': l.focus,
      'key': 'focus',
      'icon': Icons.center_focus_strong,
      'color': const Color(0xFF00897B),
    },
    {
      'name': l.selfMotivation,
      'key': 'self_motivation',
      'icon': Icons.emoji_events,
      'color': const Color(0xFFFF7043),
    },
    {
      'name': l.stress,
      'key': 'stress',
      'icon': Icons.spa,
      'color': const Color(0xFF66BB6A),
    },
    {
      'name': l.wellness,
      'key': 'wellness',
      'icon': Icons.favorite_border,
      'color': const Color(0xFFFF8A65),
    },
    {
      'name': l.music,
      'key': 'music',
      'icon': Icons.music_note,
      'color': const Color(0xFFBA68C8),
    },
  ];

  // ── Special card definitions (My Favorites + Recently Used) ─────────────
  List<Map<String, dynamic>> _getSpecialCards(AppLocalizations l) => [
    {
      'title': l.myFavorites,
      'icon': Icons.favorite_rounded,
      'gradient': const LinearGradient(
        colors: [Color(0xFF880E4F), Color(0xFFE91E63)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      'watermarkIcon': Icons.favorite,
      'badge': '$_favCount saved',
      'type': 'favorites',
    },
    {
      'title': l.recentlyUsed,
      'icon': Icons.history_rounded,
      'gradient': const LinearGradient(
        colors: [Color(0xFF004D40), Color(0xFF1DE9B6)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      'watermarkIcon': Icons.access_time_rounded,
      'badge': '$_recentCount recent',
      'type': 'recent',
    },
  ];

  // ─── MAIN BUILD ──────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          _buildHeader(l),
          Expanded(
            child: NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                final shouldCompact = notification.metrics.pixels > 24;
                if (shouldCompact != _compactHeader && mounted) {
                  setState(() => _compactHeader = shouldCompact);
                }
                return false;
              },
              child: _buildBody(l),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(AppLocalizations l) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [_dark, _teal],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(22),
          bottomRight: Radius.circular(22),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, _compactHeader ? 8 : 10, 16, 12),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Wellness Resources',
                      textAlign: TextAlign.left,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: _compactHeader ? 18 : 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  // ── Analytics icon ──────────────────────────────
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ProgressScreen()),
                    ),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.2),
                      ),
                      child: const Icon(
                        Icons.bar_chart_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
              if (!_compactHeader)
                SizedBox(
                  height: 16,
                  child: AnimatedBuilder(
                    animation: _headerGlowCtrl,
                    builder: (context, child) {
                      final t = _headerGlowCtrl.value;
                      return Stack(
                        children: [
                          Positioned(
                            left: -24 + (26 * t),
                            child: _floatingBubble(58, Colors.white24),
                          ),
                          Positioned(
                            right: 58,
                            top: 1 + (4 * (1 - t)),
                            child: _floatingBubble(30, Colors.white12),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              SizedBox(height: _compactHeader ? 4 : 8),
              Container(
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => _searchQuery = v),
                  style: const TextStyle(color: _dark, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: l.searchResources,
                    hintStyle: const TextStyle(
                      color: Color(0xFF8090A0),
                      fontSize: 13,
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: _dark,
                      size: 20,
                    ),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(
                              Icons.clear,
                              color: Color(0xFF8090A0),
                              size: 18,
                            ),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _floatingBubble(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }

  // ignore: unused_element
  Future<void> _handleRefresh() async {
    await _loadStats();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Stats refreshed',
            style: TextStyle(color: Color(0xFF0E365E)),
          ),
          backgroundColor: Color(0xFFE8F5F3),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  // ─── BODY ────────────────────────────────────────────────────────────────
  Widget _buildBody(AppLocalizations l) {
    final categories = _getCategories(l);
    return Column(
      children: [
        _buildCategoryChips(categories),
        if (_searchQuery.isEmpty && _selectedCategoryKey == 'all')
          _buildInsightsPanel(),
        if (_searchQuery.isEmpty && _selectedCategoryKey == 'all')
          _buildRecent7DaysPanel(),
        Expanded(
          child: _searchQuery.isEmpty
              ? _buildAllGrid(l, categories)
              : _buildVideoList(l, categories),
        ),
      ],
    );
  }

  Widget _buildCategoryChips(List<Map<String, dynamic>> categories) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: SizedBox(
        height: 46,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: categories.length,
          itemBuilder: (context, i) {
            final cat = categories[i];
            final key = cat['key'] as String;
            final selected = key == _selectedCategoryKey;
            return GestureDetector(
              onTap: () {
                setState(() => _selectedCategoryKey = key);
                if (key != 'all') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CategoryPlaylistScreen(
                        category: cat['name'] as String,
                        categoryKey: key,
                        cardColor: cat['color'] as Color,
                        categoryIcon: cat['icon'] as IconData,
                      ),
                    ),
                  );
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: selected
                      ? const Color(0xFF8CDCCB)
                      : (key == 'all'
                            ? const Color(0xFFD9F7FF)
                            : const Color(0xFFE8F8F5)),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: selected
                        ? const Color(0xFF47B9A8)
                        : const Color(0xFFBDE9E0),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: _dark.withValues(alpha: 0.07),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(
                      cat['icon'] as IconData,
                      size: 14,
                      color: selected ? _dark : const Color(0xFF2A5A7A),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      cat['name'] as String,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: selected ? _dark : const Color(0xFF2A5A7A),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildInsightsPanel() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return const SizedBox.shrink();
    }

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('video_analytics')
          .where('userId', isEqualTo: uid)
          .snapshots(),
      builder: (context, snapshot) {
        int watched = 0;
        int completed = 0;
        int watchSeconds = 0;

        if (snapshot.hasData) {
          for (final doc in snapshot.data!.docs) {
            final data = doc.data();
            watched += (data['watchCount'] as num?)?.toInt() ?? 0;
            completed += (data['completionCount'] as num?)?.toInt() ?? 0;
            watchSeconds +=
                (data['totalWatchTimeSeconds'] as num?)?.toInt() ?? 0;
          }
        }

        return Container(
          margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF8FF),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFCFE6FA)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _analyticsItem('Watched', '$watched'),
              _analyticsItem('Completed', '$completed'),
              _analyticsItem('Minutes', '${(watchSeconds / 60).round()}'),
            ],
          ),
        );
      },
    );
  }

  Widget _analyticsItem(String label, String value) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: const TextStyle(
            color: _dark,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF2A5A7A),
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildRecent7DaysPanel() {
    return FutureBuilder<List<VideoModel>>(
      future: VideoService().getRecentlyWatchedVideos(limit: 5),
      builder: (context, snapshot) {
        final items = snapshot.data ?? const <VideoModel>[];
        if (items.isEmpty) {
          return const SizedBox.shrink();
        }

        return Container(
          height: 88,
          margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, i) {
              final video = items[i];
              return GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => VideoPlayerScreen(video: video),
                  ),
                ),
                child: Container(
                  width: 210,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF7F5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFCDE8E2)),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: video.resolvedThumbnailUrl.isNotEmpty
                            ? Image.network(
                                video.resolvedThumbnailUrl,
                                width: 72,
                                height: 68,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  width: 72,
                                  height: 68,
                                  color: _teal.withValues(alpha: 0.12),
                                  child: Icon(
                                    Icons.play_circle_outline,
                                    color: _teal.withValues(alpha: 0.45),
                                    size: 24,
                                  ),
                                ),
                              )
                            : Container(
                                width: 72,
                                height: 68,
                                color: _teal.withValues(alpha: 0.12),
                                child: Icon(
                                  Icons.play_circle_outline,
                                  color: _teal.withValues(alpha: 0.45),
                                  size: 24,
                                ),
                              ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              video.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: _dark,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Viewed in last 7 days',
                              style: TextStyle(
                                color: _dark.withValues(alpha: 0.7),
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  // ─── ALL TAB – gradient card grid ────────────────────────────────────────
  Widget _buildAllGrid(
    AppLocalizations l,
    List<Map<String, dynamic>> categories,
  ) {
    final special = _getSpecialCards(l);
    var catCards = categories.sublist(1); // skip "All"
    if (_selectedCategoryKey != 'all') {
      catCards = catCards
          .where((c) => c['key'].toString() == _selectedCategoryKey)
          .toList();
    }

    final includeSpecial = _selectedCategoryKey == 'all';
    final totalCount = (includeSpecial ? special.length : 0) + catCards.length;

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
      physics: const BouncingScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        childAspectRatio: 0.95,
      ),
      itemCount: totalCount,
      itemBuilder: (context, index) {
        if (includeSpecial && index < special.length) {
          return _buildSpecialCard(special[index], l);
        }
        final categoryIndex = includeSpecial ? index - special.length : index;
        return _buildCategoryCard(catCards[categoryIndex], l);
      },
    );
  }

  // ── Special card (My Favorites / Recently Used) ───────────────────────────
  Widget _buildSpecialCard(Map<String, dynamic> card, AppLocalizations l) {
    final gradient = card['gradient'] as LinearGradient;
    final icon = card['icon'] as IconData;
    final watermarkIcon = card['watermarkIcon'] as IconData;
    final title = card['title'] as String;
    final badge = card['badge'] as String;
    final type = card['type'] as String;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DynamicPlaylistScreen(
              title: title,
              icon: icon,
              gradientColors: gradient.colors.cast<Color>(),
              loader: type == 'favorites'
                  ? VideoService().getFavoriteVideos
                  : () => VideoService().getRecentlyWatchedVideos(),
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -14,
              bottom: -14,
              child: Icon(
                watermarkIcon,
                size: 100,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
            Positioned(
              right: 10,
              top: 10,
              child: Icon(
                watermarkIcon,
                size: 28,
                color: Colors.white.withValues(alpha: 0.18),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, color: Colors.white, size: 26),
                  const Spacer(),
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      badge,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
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

  // ── Category card ──────────────────────────────────────────────────────────
  Widget _buildCategoryCard(Map<String, dynamic> cat, AppLocalizations l) {
    final color = cat['color'] as Color;
    final name = cat['name'] as String;
    final key = cat['key'] as String;
    final count = _categoryCounts[key] ?? 0;

    final gradientPairs = <String, List<Color>>{
      l.meditation: [const Color(0xFF1A237E), const Color(0xFF5C6BC0)],
      l.therapy: [const Color(0xFF006064), const Color(0xFF26A69A)],
      l.breathing: [const Color(0xFF01579B), const Color(0xFF29B6F6)],
      l.sleep: [const Color(0xFF311B92), const Color(0xFF7E57C2)],
      l.focus: [const Color(0xFF1B5E20), const Color(0xFF66BB6A)],
      l.selfMotivation: [const Color(0xFF880E4F), const Color(0xFFFF7043)],
      l.stress: [const Color(0xFF0D47A1), const Color(0xFF42A5F5)],
      l.wellness: [const Color(0xFF4E1500), const Color(0xFFFF8A65)],
      l.music: [const Color(0xFF4A148C), const Color(0xFFBA68C8)],
    };

    final gColors =
        gradientPairs[name] ?? [color.withValues(alpha: 0.8), color];

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => CategoryPlaylistScreen(
            category: name,
            categoryKey: key,
            cardColor: color,
            categoryIcon: cat['icon'] as IconData,
          ),
        ),
      ),
      child: _gradientCard(
        gradient: LinearGradient(
          colors: gColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        icon: cat['icon'] as IconData,
        title: name,
        badge: '$count ${l.exercises}',
        accentColor: color.withValues(alpha: 0.3),
      ),
    );
  }

  // ── Shared gradient card widget ────────────────────────────────────────────
  Widget _gradientCard({
    required LinearGradient gradient,
    required IconData icon,
    required String title,
    required String badge,
    required Color accentColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Watermark icon
          Positioned(
            right: -10,
            top: -10,
            child: Icon(
              icon,
              size: 90,
              color: Colors.white.withValues(alpha: 0.1),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: Colors.white70, size: 26),
                const Spacer(),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    badge,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── FILTERED VIDEO LIST ─────────────────────────────────────────────────
  Widget _buildVideoList(
    AppLocalizations l,
    List<Map<String, dynamic>> categories,
  ) {
    final selectedKey = _selectedCategoryKey;

    return StreamBuilder<QuerySnapshot>(
      stream: selectedKey == 'all'
          ? FirebaseFirestore.instance
                .collectionGroup('videos')
                .where('isActive', isEqualTo: true)
                .snapshots()
          : FirebaseFirestore.instance
                .collection('resources')
                .doc(selectedKey)
                .collection('videos')
                .where('isActive', isEqualTo: true)
                .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: _teal));
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return _buildErrorWidget(l);
        }

        List<VideoModel> videos =
            snapshot.data!.docs
                .map((doc) {
                  try {
                    return VideoModel.fromMap(
                      doc.data() as Map<String, dynamic>,
                    );
                  } catch (_) {
                    return null;
                  }
                })
                .whereType<VideoModel>()
                .where((v) {
                  final searchMatch =
                      _searchQuery.isEmpty ||
                      v.title.toLowerCase().contains(
                        _searchQuery.toLowerCase(),
                      ) ||
                      v.description.toLowerCase().contains(
                        _searchQuery.toLowerCase(),
                      );
                  return searchMatch;
                })
                .toList()
              ..sort((a, b) {
                final bySession = VideoService.resolveSessionOrder(
                  a,
                ).compareTo(VideoService.resolveSessionOrder(b));
                if (bySession != 0) return bySession;
                return a.title.toLowerCase().compareTo(b.title.toLowerCase());
              });

        if (videos.isEmpty) {
          return _buildNoResults(l, l.wellnessResources);
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          physics: const BouncingScrollPhysics(),
          itemCount: videos.length,
          itemBuilder: (ctx, i) {
            final v = videos[i];
            final catColor =
                (categories.firstWhere(
                      (c) =>
                          c['name'].toString().toLowerCase() ==
                          v.category.toLowerCase(),
                      orElse: () => categories[0],
                    )['color']
                    as Color);
            return _buildVideoCard(v, catColor);
          },
        );
      },
    );
  }

  // ─── Video card (list) ───────────────────────────────────────────────────
  Widget _buildVideoCard(VideoModel video, Color catColor) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => VideoPlayerScreen(video: video)),
      ),
      child: Container(
        height: 96,
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF1E2A38),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: catColor.withValues(alpha: 0.25), width: 1),
          boxShadow: [
            BoxShadow(
              color: catColor.withValues(alpha: 0.18),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Thumbnail
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(14),
                bottomLeft: Radius.circular(14),
              ),
              child: Stack(
                children: [
                  video.resolvedThumbnailUrl.isNotEmpty
                      ? Image.network(
                          video.resolvedThumbnailUrl,
                          width: 130,
                          height: 96,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _thumb(catColor),
                        )
                      : _thumb(catColor),
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.black.withValues(alpha: 0.45),
                            Colors.transparent,
                          ],
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                        ),
                      ),
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.9),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.play_arrow,
                            color: catColor,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 5,
                    right: 5,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        video.formattedDuration,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      video.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        height: 1.2,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      video.description,
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.white.withValues(alpha: 0.5),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: catColor.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        video.category,
                        style: TextStyle(
                          color: catColor,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _thumb(Color color) => Container(
    width: 130,
    height: 96,
    color: color.withValues(alpha: 0.1),
    child: Icon(
      Icons.play_circle_outline,
      color: color.withValues(alpha: 0.45),
      size: 34,
    ),
  );

  Widget _buildErrorWidget(AppLocalizations l) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.error_outline, size: 60, color: Color(0xFFB0BEC5)),
        const SizedBox(height: 12),
        Text(
          l.errorLoadingVideos,
          style: const TextStyle(color: Color(0xFF607D8B)),
        ),
        TextButton.icon(
          onPressed: () => setState(() {}),
          icon: const Icon(Icons.refresh, color: _teal),
          label: Text(l.retry, style: const TextStyle(color: _teal)),
        ),
      ],
    ),
  );

  Widget _buildNoResults(AppLocalizations l, String category) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.search_off, size: 64, color: Color(0xFFB0BEC5)),
        const SizedBox(height: 16),
        Text(
          _searchQuery.isNotEmpty
              ? l.noVideosFound
              : 'No $category videos available',
          style: const TextStyle(color: Color(0xFF607D8B), fontSize: 16),
        ),
      ],
    ),
  );
}

// ─── Subtle mesh background painter ──────────────────────────────────────────
// ignore: unused_element
class _HeaderMeshPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.white.withValues(alpha: 0.045)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(size.width * 0.88, size.height * 0.18), 58, p);
    canvas.drawCircle(Offset(size.width * 0.08, size.height * 0.72), 44, p);
    canvas.drawCircle(Offset(size.width * 0.6, size.height * 0.9), 32, p);

    final sp = Paint()
      ..color = Colors.white.withValues(alpha: 0.03)
      ..strokeWidth = 80
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(size.width * 0.55, 0),
      Offset(size.width * 1.1, size.height),
      sp,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter _) => false;
}
