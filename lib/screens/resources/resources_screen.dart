import 'dart:async';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mindcare_ai_powered_mental_health_companion/l10n/app_localizations.dart';
import 'package:mindcare_ai_powered_mental_health_companion/models/video_model.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/resources/category_playlist_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/resources/dynamic_playlist_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/resources/events_workshops_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/resources/progress_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/resources/video_player_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/resources_launch_service.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/video_service.dart';

// ResourcesScreen – library-style wellness resources with chip filters
class ResourcesScreen extends StatefulWidget {
  const ResourcesScreen({super.key});

  @override
  State<ResourcesScreen> createState() => _ResourcesScreenState();
}

extension _ResourcesLocaleText on _ResourcesScreenState {
  String _t(String en, String si, String ta) {
    final code = Localizations.localeOf(context).languageCode;
    if (code == 'si') return si;
    if (code == 'ta') return ta;
    return en;
  }
}

class _ResourcesScreenState extends State<ResourcesScreen>
    with SingleTickerProviderStateMixin {
  static const Color _dark = Color(0xFF136074);
  static const Color _teal = Color(0xFF00BFA5);

  String _searchQuery = '';
  String _selectedCategoryKey = 'all';
  bool _compactHeader = false;
  Map<String, int> _categoryCounts = {};
  int _favCount = 0;
  int _recentCount = 0;
  Set<String> _favoriteVideoIds = <String>{};
  Set<String> _completedVideoIds = <String>{};
  late final PageController _awarenessPageController;
  Timer? _awarenessAutoTimer;
  int _awarenessEventCount = 0;
  final TextEditingController _searchCtrl = TextEditingController();
  late final AnimationController _headerGlowCtrl;

  @override
  void initState() {
    super.initState();
    final pendingCategory = ResourcesLaunchService.consumePendingCategory();
    if (pendingCategory != null && pendingCategory.isNotEmpty) {
      _selectedCategoryKey = pendingCategory;
    }
    _headerGlowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);
    _awarenessPageController = PageController(viewportFraction: 0.9);
    _seedIfEmptyAndRefreshMetadata();
    _loadStats();
    _loadVideoUserState();
    _loadCompletedVideoState();
    _startAwarenessAutoSlide();
  }

  @override
  void dispose() {
    _awarenessAutoTimer?.cancel();
    _awarenessPageController.dispose();
    _searchCtrl.dispose();
    _headerGlowCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadVideoUserState() async {
    final favorites = await VideoService().getFavoriteVideos();
    if (!mounted) return;
    setState(() {
      _favoriteVideoIds = favorites.map((v) => v.id).toSet();
    });
  }

  Future<void> _loadCompletedVideoState() async {
    final completed = await VideoService().getCompletedVideoIds();
    if (!mounted) return;
    setState(() {
      _completedVideoIds = completed.toSet();
    });
  }

  void _startAwarenessAutoSlide() {
    _awarenessAutoTimer?.cancel();
    if (_awarenessEventCount <= 1) return;
    _awarenessAutoTimer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (!mounted) return;
      if (_awarenessEventCount <= 1) return;
      if (!_awarenessPageController.hasClients) return;
      final nextPage =
          ((_awarenessPageController.page ?? 0).round() + 1) %
          _awarenessEventCount;
      _awarenessPageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
      );
    });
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

  String _localizedAwarenessTitle(String title) {
    final normalized = title.trim();
    switch (normalized) {
      case 'Creative Arts Therapy Workshop':
        return _t(
          normalized,
          'නිර්මාණාත්මක කලා චිකිත්සා වැඩමුළුව',
          'படைப்பாற்றல் கலை சிகிச்சை பணிப்பயிற்சி',
        );
      case 'Mindfulness for Busy Days':
        return _t(
          normalized,
          'කාර්යබහුල දවස් සඳහා සිහිය පුහුණුව',
          'பிஸியான நாட்களுக்கு மனக்குவிப்பு',
        );
      case 'Stress Reset Group Session':
        return _t(
          normalized,
          'ආතතිය නිවාරණ කණ්ඩායම් සැසිය',
          'மனஅழுத்தம் குறைக்கும் குழு அமர்வு',
        );
      case 'Breathing and Sleep Masterclass':
        return _t(
          normalized,
          'ශ්වසනය සහ නින්ද මාස්ටර් පන්තිය',
          'மூச்சுப்பயிற்சி மற்றும் தூக்க மேம்பாட்டு வகுப்பு',
        );
      default:
        return normalized;
    }
  }

  String _localizedAwarenessSubtitle(String subtitle) {
    final normalized = subtitle.trim();
    switch (normalized) {
      case 'Online workshop':
        return _t(normalized, 'ඔන්ලයින් වැඩමුළුව', 'ஆன்லைன் பணிப்பயிற்சி');
      case 'In-person event':
        return _t(normalized, 'මුහුණට මුහුණ සිදුවීම', 'நேரடி நிகழ்வு');
      default:
        return normalized;
    }
  }

  String _localizedAwarenessLocation(String location) {
    final normalized = location.trim();
    switch (normalized) {
      case 'Colombo + Online':
        return _t(normalized, 'කොළඹ + ඔන්ලයින්', 'கொழும்பு + ஆன்லைன்');
      case 'Kandy Wellness Center':
        return _t(
          normalized,
          'මහනුවර සුභසාධන මධ්‍යස්ථානය',
          'கண்டி நலவாழ்வு மையம்',
        );
      case 'Online':
        return _t(normalized, 'ඔන්ලයින්', 'ஆன்லைன்');
      default:
        return normalized;
    }
  }

  String _localizedDocField(Map<String, dynamic> data, String baseKey) {
    final lang = Localizations.localeOf(context).languageCode;
    if (lang == 'si') {
      final candidate = data['${baseKey}_si'] ?? data['${baseKey}Si'];
      if (candidate is String && candidate.trim().isNotEmpty) {
        return candidate.trim();
      }
    }
    if (lang == 'ta') {
      final candidate = data['${baseKey}_ta'] ?? data['${baseKey}Ta'];
      if (candidate is String && candidate.trim().isNotEmpty) {
        return candidate.trim();
      }
    }
    final fallback = data[baseKey];
    return fallback == null ? '' : fallback.toString().trim();
  }

  // ── Category definitions ─────────────────────────────────────────────────
  List<Map<String, dynamic>> _getCategories(AppLocalizations l) => [
    {
      'name': l.all,
      'key': 'all',
      'icon': Icons.grid_view_rounded,
      'color': const Color(0xFF9FD7E8),
    },
    {
      'name': l.meditation,
      'key': 'meditation',
      'icon': Icons.self_improvement,
      'color': const Color(0xFFF7C8B6),
    },
    {
      'name': l.therapy,
      'key': 'therapy',
      'icon': Icons.psychology,
      'color': const Color(0xFFC8E6C9),
    },
    {
      'name': l.breathing,
      'key': 'breathing',
      'icon': Icons.air,
      'color': const Color(0xFFC5D9F2),
    },
    {
      'name': l.sleep,
      'key': 'sleep',
      'icon': Icons.nightlight_round,
      'color': const Color(0xFFD6CCF2),
    },
    {
      'name': l.focus,
      'key': 'focus',
      'icon': Icons.center_focus_strong,
      'color': const Color(0xFFE6D6F6),
    },
    {
      'name': l.selfMotivation,
      'key': 'self_motivation',
      'icon': Icons.emoji_events,
      'color': const Color(0xFFFDE2B7),
    },
    {
      'name': l.stress,
      'key': 'stress',
      'icon': Icons.spa,
      'color': const Color(0xFFD1E9D8),
    },
    {
      'name': l.wellness,
      'key': 'wellness',
      'icon': Icons.favorite_border,
      'color': const Color(0xFFFFD9C7),
    },
    {
      'name': l.music,
      'key': 'music',
      'icon': Icons.music_note,
      'color': const Color(0xFFCDE9F2),
    },
  ];

  // ── Special card definitions (My Favorites + Recently Used) ─────────────
  List<Map<String, dynamic>> _getSpecialCards(AppLocalizations l) => [
    {
      'title': l.myFavorites,
      'icon': Icons.favorite_rounded,
      'gradient': const LinearGradient(
        colors: [Color(0xFF8E4E12), Color(0xFFE79B2F)],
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
        colors: [Color(0xFF0E5C8C), Color(0xFF2AA8C8)],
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
      backgroundColor: const Color(0xFFFFFCF5),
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
    return Container(
      decoration: BoxDecoration(
        image: const DecorationImage(
          image: AssetImage('assets/images/Wellness_Resources.jpeg'),
          fit: BoxFit.cover,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(22),
          bottomRight: Radius.circular(22),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(22),
            bottomRight: Radius.circular(22),
          ),
          gradient: LinearGradient(
            colors: [
              Colors.black.withValues(alpha: 0.30),
              Colors.black.withValues(alpha: 0.15),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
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
                        l.wellnessResources,
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: _compactHeader ? 16 : 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ProgressScreen(),
                        ),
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
                SizedBox(height: _compactHeader ? 8 : 12),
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
      ),
    );
  }

  // ignore: unused_element
  Future<void> _handleRefresh() async {
    await _seedIfEmptyAndRefreshMetadata();
    await _loadStats();
    await _loadVideoUserState();
    await _loadCompletedVideoState();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Stats refreshed',
            style: TextStyle(color: Color(0xFF0E365E)),
          ),
          backgroundColor: Color(0xFFF2C94C),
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
        if (_searchQuery.isEmpty && _selectedCategoryKey == 'all')
          const SizedBox(height: 16),
        if (_searchQuery.isEmpty && _selectedCategoryKey == 'all')
          _buildAwarenessEventsSlider(),
        const SizedBox(height: 18),
        _buildCategoryChips(categories),
        const SizedBox(height: 18),
        Expanded(
          child: (_searchQuery.isEmpty && _selectedCategoryKey == 'all')
              ? _buildAllGrid(l, categories)
              : _buildVideoList(l, categories),
        ),
      ],
    );
  }

  Widget _buildAwarenessEventsSlider() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('awareness_events')
          .snapshots(),
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs ?? const [];

        final activeEvents =
            docs.where((d) => (d.data()['isActive'] as bool?) != false).toList()
              ..sort((a, b) {
                final aOrder = (a.data()['order'] as num?)?.toInt() ?? 9999;
                final bOrder = (b.data()['order'] as num?)?.toInt() ?? 9999;
                return aOrder.compareTo(bOrder);
              });

        _awarenessEventCount = activeEvents.length;

        if (activeEvents.isEmpty) {
          return _buildFallbackEventsBanner();
        }

        return SizedBox(
          height: 104,
          child: PageView.builder(
            controller: _awarenessPageController,
            padEnds: false,
            itemCount: activeEvents.length,
            itemBuilder: (context, index) {
              final data = activeEvents[index].data();
              final title = _localizedDocField(data, 'title');
              final subtitle = _localizedDocField(data, 'subtitle');
              final imageUrl = (data['imageUrl'] as String?)?.trim() ?? '';
              final location = _localizedDocField(data, 'location');

              return Padding(
                padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const EventsWorkshopsScreen(),
                      ),
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7F1E8),
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(
                            0xFF0E365E,
                          ).withValues(alpha: 0.25),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: imageUrl.isNotEmpty
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(18),
                                  child: Image.network(
                                    imageUrl,
                                    fit: BoxFit.cover,
                                    gaplessPlayback: true,
                                    filterQuality: FilterQuality.low,
                                    loadingBuilder: (context, child, progress) {
                                      if (progress == null) return child;
                                      return Container(
                                        color: const Color(0xFFF0E7DA),
                                        alignment: Alignment.center,
                                        child: const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Color(0xFF0E365E),
                                          ),
                                        ),
                                      );
                                    },
                                    errorBuilder: (_, __, ___) => Container(
                                      color: const Color(0xFFF0E7DA),
                                    ),
                                  ),
                                )
                              : Container(
                                  decoration: const BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Color(0xFFF0E7DA),
                                        Color(0xFFF8D9C4),
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                  ),
                                ),
                        ),
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18),
                              gradient: LinearGradient(
                                colors: [
                                  Colors.black.withValues(alpha: 0.42),
                                  Colors.black.withValues(alpha: 0.18),
                                ],
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          right: -14,
                          bottom: -10,
                          child: Icon(
                            Icons.campaign_rounded,
                            size: 96,
                            color: Colors.white.withValues(alpha: 0.08),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                title.isNotEmpty
                                    ? _localizedAwarenessTitle(title)
                                    : 'Awareness Event',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              if (subtitle.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  _localizedAwarenessSubtitle(subtitle),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                              if (location.isNotEmpty) ...[
                                const SizedBox(height: 3),
                                Text(
                                  _localizedAwarenessLocation(location),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildFallbackEventsBanner() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const EventsWorkshopsScreen()),
          );
        },
        child: AnimatedBuilder(
          animation: _headerGlowCtrl,
          builder: (context, child) {
            final t = _headerGlowCtrl.value;
            return Container(
              height: 92,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0E365E), Color(0xFF00BFA5)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0E365E).withValues(alpha: 0.25),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Positioned(
                    left: -24 + (20 * t),
                    top: 14,
                    child: _softCircle(
                      82,
                      Colors.white.withValues(alpha: 0.12),
                    ),
                  ),
                  Positioned(
                    right: 20,
                    bottom: -16 + (14 * (1 - t)),
                    child: _softCircle(
                      74,
                      Colors.white.withValues(alpha: 0.10),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _t(
                                  'Upcoming Events & Workshops',
                                  'එන සිදුවීම් සහ වැඩමුළු',
                                  'வரவிருக்கும் நிகழ்வுகள் மற்றும் பணிப்பயிற்சிகள்',
                                ),
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _t(
                                  'Click to see mental health events near you.',
                                  'ඔබ අසල මානසික සෞඛ්‍ය සිදුවීම් බැලීමට තට්ටු කරන්න.',
                                  'அருகிலுள்ள மனநல நிகழ்வுகளைப் பார்க்கத் தட்டவும்.',
                                ),
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.event_available_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _softCircle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }

  Widget _buildCategoryChips(List<Map<String, dynamic>> categories) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: SizedBox(
        height: 40,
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
              },
              child: Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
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
                      size: 13,
                      color: selected ? _dark : const Color(0xFF2A5A7A),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      cat['name'] as String,
                      style: TextStyle(
                        fontSize: 11,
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

  // ignore: unused_element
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

  // ignore: unused_element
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
                              video.localizedTitle(
                                Localizations.localeOf(context).languageCode,
                              ),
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

    return RefreshIndicator(
      onRefresh: _handleRefresh,
      color: _teal,
      child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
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
      ),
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
    final imagePath = _imageForCategoryKey(key);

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
      child: _imageCard(
        imagePath: imagePath,
        icon: cat['icon'] as IconData,
        title: name,
        badge: '$count ${l.exercises}',
        accentColor: color,
      ),
    );
  }

  Widget _imageCard({
    required String imagePath,
    required IconData icon,
    required String title,
    required String badge,
    required Color accentColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            accentColor.withValues(alpha: 0.95),
            accentColor.withValues(alpha: 0.70),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: accentColor.withValues(alpha: 0.35),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withValues(alpha: 0.08),
                    Colors.black.withValues(alpha: 0.16),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: LinearGradient(
                  colors: [
                    accentColor.withValues(alpha: 0.18),
                    Colors.black.withValues(alpha: 0.16),
                  ],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
              ),
            ),
          ),
          Positioned(
            right: -10,
            top: 0,
            bottom: 0,
            child: SizedBox(
              width: 96,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: ColorFiltered(
                  colorFilter: const ColorFilter.matrix([
                    0.78,
                    0,
                    0,
                    0,
                    32,
                    0,
                    0.78,
                    0,
                    0,
                    32,
                    0,
                    0,
                    0.78,
                    0,
                    32,
                    0,
                    0,
                    0,
                    1,
                    0,
                  ]),
                  child: Image.asset(
                    imagePath,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) {
                      return Container(
                        color: Colors.white.withValues(alpha: 0.08),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: Colors.white, size: 26),
                const SizedBox(height: 8),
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
                .snapshots()
          : FirebaseFirestore.instance
                .collection('resources')
                .doc(selectedKey)
                .collection('videos')
                .snapshots(),
      builder: (context, snapshot) {
        final locale = Localizations.localeOf(context).languageCode;
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: _teal));
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return _buildErrorWidget(l);
        }

        final allVideos =
            snapshot.data!.docs
                .map((doc) {
                  try {
                    final data = doc.data() as Map<String, dynamic>;
                    final video = VideoModel.fromMap({'docId': doc.id, ...data});
                    final isActiveRaw = data['isActive'];
                    final isActive =
                        isActiveRaw is bool ? isActiveRaw : video.isActive;
                    if (!isActive) return null;

                    final hasPlayableVideo =
                        video.videoId.trim().isNotEmpty ||
                        video.youtubeUrl.trim().isNotEmpty;
                    if (!hasPlayableVideo) return null;

                    return video;
                  } catch (_) {
                    return null;
                  }
                })
                .whereType<VideoModel>()
                .toList()
              ..sort((a, b) {
                final bySession = VideoService.resolveSessionOrder(
                  a,
                ).compareTo(VideoService.resolveSessionOrder(b));
                if (bySession != 0) return bySession;
                return a.title.toLowerCase().compareTo(b.title.toLowerCase());
              });

        final normalizedQuery = _normalizedSearchValue(_searchQuery);
        final videos = allVideos.where((v) {
          if (normalizedQuery.isEmpty) return true;
          final searchPool = <String>[
            v.localizedTitle(locale),
            v.localizedDescription(locale),
            v.title,
            v.description,
            v.category,
            'session ${v.sessionNumber}',
          ].map(_normalizedSearchValue).join(' ');

          return searchPool.contains(normalizedQuery);
        }).toList();

        if (videos.isEmpty) {
          return _buildNoResults(l, l.wellnessResources);
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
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
            final isLocked = _isVideoLocked(v, allVideos);
            return _buildVideoCard(
              v,
              catColor,
              isFavorite: _favoriteVideoIds.contains(v.id),
              isLocked: isLocked,
            );
          },
        );
      },
    );
  }

  String _displayVideoTime(VideoModel video) {
    final explicit = video.videoTime.trim();
    if (explicit.isNotEmpty) {
      return explicit;
    }
    if (video.durationSeconds > 0) {
      return video.formattedDuration;
    }
    return 'Time not set';
  }

  String _normalizedSearchValue(String input) {
    return input.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  // ─── Video card (list) ───────────────────────────────────────────────────
  Widget _buildVideoCard(
    VideoModel video,
    Color catColor, {
    required bool isFavorite,
    required bool isLocked,
  }) {
    return GestureDetector(
      onTap: isLocked
          ? () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text(
                    'Watch the previous session to unlock this one.',
                    style: TextStyle(color: Color(0xFF0E365E)),
                  ),
                  backgroundColor: const Color(0xFFF2C94C),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              );
            }
          : () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => VideoPlayerScreen(video: video),
                ),
              );
              await _loadVideoUserState();
              await _loadStats();
            },
      child: Container(
        height: 90,
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: isLocked
              ? const Color(0xFFF3F6F8)
              : catColor.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: catColor.withValues(alpha: 0.32), width: 1),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0E365E).withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Stack(
          children: [
            Row(
              children: [
                Container(
                  width: 76,
                  height: 90,
                  margin: const EdgeInsets.only(left: 8),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        video.resolvedThumbnailUrl.isNotEmpty
                            ? Image.network(
                                video.resolvedThumbnailUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  color: catColor.withValues(alpha: 0.12),
                                ),
                              )
                            : Container(
                                color: catColor.withValues(alpha: 0.12),
                              ),
                        Container(color: Colors.black.withValues(alpha: 0.18)),
                        Center(
                          child: Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.9),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isLocked
                                  ? Icons.lock_rounded
                                  : Icons.play_arrow_rounded,
                              color: isLocked
                                  ? const Color(0xFF78909C)
                                  : catColor,
                              size: 18,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Info
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          video.localizedTitle(
                            Localizations.localeOf(context).languageCode,
                          ),
                          style: const TextStyle(
                            color: Color(0xFF0E365E),
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            height: 1.2,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          video.localizedDescription(
                            Localizations.localeOf(context).languageCode,
                          ),
                          style: TextStyle(
                            fontSize: 9,
                            color: const Color(0xFF607D8B),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: catColor.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'Session ${video.sessionNumber}',
                                style: TextStyle(
                                  color: catColor,
                                  fontSize: 8.8,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                _displayVideoTime(video),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFF607D8B),
                                  fontSize: 9.2,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            GestureDetector(
                              onTap: () async {
                                await VideoService().toggleFavorite(video.id);
                                if (!mounted) return;
                                setState(() {
                                  if (isFavorite) {
                                    _favoriteVideoIds.remove(video.id);
                                  } else {
                                    _favoriteVideoIds.add(video.id);
                                  }
                                });
                                _loadStats();
                              },
                              child: Icon(
                                isFavorite
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                color: isFavorite
                                    ? const Color(0xFFDB7A1D)
                                    : const Color(0xFF8FA2B5),
                                size: 16,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (isLocked)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0E365E).withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.lock_rounded, color: Colors.white, size: 12),
                        SizedBox(width: 4),
                        Text(
                          'Locked',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorWidget(AppLocalizations l) => ListView(
    physics: const AlwaysScrollableScrollPhysics(
      parent: BouncingScrollPhysics(),
    ),
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
    children: [
      const SizedBox(height: 120),
      const Icon(Icons.error_outline, size: 60, color: Color(0xFFB0BEC5)),
      const SizedBox(height: 12),
      Text(
        l.errorLoadingVideos,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Color(0xFF607D8B)),
      ),
      TextButton.icon(
        onPressed: () => setState(() {}),
        icon: const Icon(Icons.refresh, color: _teal),
        label: Text(l.retry, style: const TextStyle(color: _teal)),
      ),
    ],
  );

  Widget _buildNoResults(AppLocalizations l, String category) => ListView(
    physics: const AlwaysScrollableScrollPhysics(
      parent: BouncingScrollPhysics(),
    ),
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
    children: [
      const SizedBox(height: 120),
      const Icon(Icons.search_off, size: 64, color: Color(0xFFB0BEC5)),
      const SizedBox(height: 16),
      Text(
        _searchQuery.isNotEmpty ? l.noVideosFound : l.noVideosAvailable,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Color(0xFF607D8B), fontSize: 16),
      ),
    ],
  );

  String _imageForCategoryKey(String key) {
    switch (key) {
      case 'meditation':
        return 'assets/images/Meditation.jpeg';
      case 'therapy':
        return 'assets/images/Therapy.jpeg';
      case 'breathing':
        return 'assets/images/Breathing.jpeg';
      case 'sleep':
        return 'assets/images/Sleep.jpeg';
      case 'focus':
        return 'assets/images/Focus.jpeg';
      case 'self_motivation':
        return 'assets/images/Self Motivation.jpeg';
      case 'stress':
        return 'assets/images/Stress.jpeg';
      case 'wellness':
        return 'assets/images/Wellness.jpeg';
      case 'music':
        return 'assets/images/Music.jpeg';
      default:
        return 'assets/images/Wellness.jpeg';
    }
  }

  bool _isVideoLocked(VideoModel video, List<VideoModel> allVideos) {
    final sessionOrder = VideoService.resolveSessionOrder(video);
    if (sessionOrder <= 1) return false;

    final categoryKey = _categoryKeyForVideo(video.category);
    final categoryVideos =
        allVideos
            .where(
              (candidate) =>
                  _categoryKeyForVideo(candidate.category) == categoryKey,
            )
            .toList()
          ..sort((a, b) {
            final bySession = VideoService.resolveSessionOrder(
              a,
            ).compareTo(VideoService.resolveSessionOrder(b));
            if (bySession != 0) return bySession;
            return a.title.toLowerCase().compareTo(b.title.toLowerCase());
          });

    final previous = categoryVideos.where((candidate) {
      return VideoService.resolveSessionOrder(candidate) == sessionOrder - 1;
    }).toList();

    if (previous.isEmpty) return false;
    return !_completedVideoIds.contains(previous.first.id);
  }

  String _categoryKeyForVideo(String categoryLabel) {
    switch (categoryLabel.toLowerCase().trim()) {
      case 'meditation':
        return 'meditation';
      case 'therapy':
        return 'therapy';
      case 'breathing':
        return 'breathing';
      case 'sleep':
        return 'sleep';
      case 'focus':
        return 'focus';
      case 'self motivation':
      case 'self_motivation':
        return 'self_motivation';
      case 'stress':
        return 'stress';
      case 'wellness':
        return 'wellness';
      case 'music':
        return 'music';
      default:
        return categoryLabel.toLowerCase().replaceAll(
          RegExp(r'[^a-z0-9]+'),
          '_',
        );
    }
  }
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
