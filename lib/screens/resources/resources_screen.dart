import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mindcare_ai_powered_mental_health_companion/l10n/app_localizations.dart';
import 'package:mindcare_ai_powered_mental_health_companion/models/video_model.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/resources/progress_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/resources/video_player_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/video_service.dart';

class ResourcesScreen extends StatefulWidget {
  const ResourcesScreen({Key? key}) : super(key: key);

  @override
  State<ResourcesScreen> createState() => _ResourcesScreenState();
}

class _ResourcesScreenState extends State<ResourcesScreen> {
  final Color primaryTeal = const Color(0xFF00897B);
  final Color accentGreen = const Color(0xFF00BFA5);
  final Color lightTeal = const Color(0xFF26A69A);
  final Color softTeal = const Color(0xFF4DD0E1);

  int selectedIndex = 0;
  String searchQuery = '';
  Map<String, dynamic> _stats = {};

  @override
  void initState() {
    super.initState();
    _loadStats();
    _checkAndSeedVideos();
  }

  Future<void> _checkAndSeedVideos() async {
    try {
      final hasVideos = await VideoService().hasVideos();
      if (!hasVideos) {
        print('📹 No videos found. Auto-seeding database...');
        await VideoService().seedSampleVideos();
        print('✅ Auto-seed completed!');
      }
    } catch (e) {
      print('❌ Error in auto-seed: $e');
    }
  }

  Future<void> _loadStats() async {
    final stats = await VideoService().getWatchStats();
    setState(() => _stats = stats);
  }

  List<Map<String, dynamic>> _getCategories(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return [
      {
        'name': localizations.all,
        'icon': Icons.grid_view,
        'color': const Color(0xFF00897B),
      },
      {
        'name': localizations.meditation,
        'icon': Icons.self_improvement,
        'color': const Color(0xFF26A69A),
      },
      {
        'name': localizations.sleep,
        'icon': Icons.nightlight_round,
        'color': const Color(0xFF4DD0E1),
      },
      {
        'name': localizations.categoryStress,
        'icon': Icons.spa,
        'color': const Color(0xFF00BFA5),
      },
      {
        'name': localizations.focus,
        'icon': Icons.center_focus_strong,
        'color': const Color(0xFF009688),
      },
      {
        'name': localizations.breathing,
        'icon': Icons.air,
        'color': const Color(0xFF00897B),
      },
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          _buildGradientHeader(),
          Expanded(child: _buildVideoList()),
        ],
      ),
    );
  }

  Widget _buildGradientHeader() {
    final localizations = AppLocalizations.of(context)!;
    final categories = _getCategories(context);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primaryTeal, accentGreen, softTeal],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              localizations.wellnessResources,
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withOpacity(0.2),
                                    offset: const Offset(0, 2),
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              localizations.guidedVideos,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white.withOpacity(0.9),
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () async {
                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (context) => const Center(
                              child: CircularProgressIndicator(
                                color: Colors.white,
                              ),
                            ),
                          );
                          try {
                            await VideoService().refreshVideos();
                            Navigator.pop(context); // Close loading dialog
                            setState(() {});
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  '✅ Videos refreshed with working links!',
                                ),
                                backgroundColor: Colors.green,
                              ),
                            );
                          } catch (e) {
                            Navigator.pop(context); // Close loading dialog
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Error: $e'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.refresh,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ProgressScreen(),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.bar_chart,
                                color: Colors.white,
                                size: 24,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${_stats['totalVideosWatched'] ?? 0}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                localizations.watched,
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.8),
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white.withOpacity(0.3)),
                    ),
                    child: TextField(
                      onChanged: (value) => setState(() => searchQuery = value),
                      style: const TextStyle(color: Colors.white, fontSize: 15),
                      decoration: InputDecoration(
                        hintText: localizations.searchResources,
                        hintStyle: TextStyle(
                          color: Colors.white.withOpacity(0.6),
                          fontSize: 15,
                        ),
                        prefixIcon: Icon(
                          Icons.search,
                          color: Colors.white.withOpacity(0.8),
                          size: 22,
                        ),
                        suffixIcon: searchQuery.isNotEmpty
                            ? IconButton(
                                icon: Icon(
                                  Icons.clear,
                                  color: Colors.white.withOpacity(0.8),
                                  size: 20,
                                ),
                                onPressed: () =>
                                    setState(() => searchQuery = ''),
                              )
                            : null,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(
              height: 46,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final category = categories[index];
                  final isSelected = selectedIndex == index;
                  return GestureDetector(
                    onTap: () => setState(() => selectedIndex = index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.only(right: 10),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.white
                            : Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: isSelected
                              ? Colors.white
                              : Colors.white.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            category['icon'] as IconData,
                            size: 16,
                            color: isSelected
                                ? (category['color'] as Color)
                                : Colors.white,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            category['name'] as String,
                            style: TextStyle(
                              color: isSelected
                                  ? (category['color'] as Color)
                                  : Colors.white,
                              fontSize: 13,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoList() {
    final localizations = AppLocalizations.of(context)!;
    final categories = _getCategories(context);
    String selectedCategory = categories[selectedIndex]['name'] as String;

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('resources')
          .where('isActive', isEqualTo: true)
          .snapshots(),
      builder: (context, snapshot) {
        print('📡 StreamBuilder state: ${snapshot.connectionState}');
        print('📊 Has data: ${snapshot.hasData}');
        print('📊 Docs count: ${snapshot.data?.docs.length ?? 0}');

        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildLoadingSkeleton();
        }

        if (snapshot.hasError) {
          print('❌ StreamBuilder error: ${snapshot.error}');
          return _buildErrorState();
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          print('⚠️ No data or empty docs');
          return _buildEmptyState();
        }

        List<VideoModel> videos = snapshot.data!.docs
            .map((doc) {
              try {
                final data = doc.data() as Map<String, dynamic>;
                print('📹 Parsing video doc: ${doc.id}');
                print('   Data: $data');
                return VideoModel.fromMap(data);
              } catch (e) {
                print('❌ Error parsing video ${doc.id}: $e');
                return null;
              }
            })
            .whereType<VideoModel>()
            .where((video) {
              bool matchesCategory =
                  selectedCategory == localizations.all ||
                  video.category.toLowerCase() ==
                      selectedCategory.toLowerCase();
              bool matchesSearch =
                  searchQuery.isEmpty ||
                  video.title.toLowerCase().contains(
                    searchQuery.toLowerCase(),
                  ) ||
                  video.description.toLowerCase().contains(
                    searchQuery.toLowerCase(),
                  );
              return matchesCategory && matchesSearch;
            })
            .toList();

        print('🎬 Total videos after parsing: ${videos.length}');
        print('🎯 Selected category: $selectedCategory');
        print('🔎 Search query: "$searchQuery"');

        videos.sort((a, b) => b.createdAt.compareTo(a.createdAt));

        if (videos.isEmpty) {
          print('⚠️ No videos after filtering');
          return _buildNoResultsState();
        }

        print('✅ Displaying ${videos.length} videos');

        return ListView.builder(
          itemCount: videos.length,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
          physics: const BouncingScrollPhysics(),
          itemBuilder: (context, index) {
            final video = videos[index];
            final categoryColor =
                categories.firstWhere(
                      (cat) =>
                          cat['name'].toString().toLowerCase() ==
                          video.category.toLowerCase(),
                      orElse: () => categories[0],
                    )['color']
                    as Color;

            return _buildThinVideoCard(video, categoryColor);
          },
        );
      },
    );
  }

  Widget _buildThinVideoCard(VideoModel video, Color categoryColor) {
    print('🎨 Building video card: ${video.title}');
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => VideoPlayerScreen(video: video),
          ),
        );
      },
      child: Container(
        height: 100,
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: categoryColor.withOpacity(0.25),
              blurRadius: 15,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: categoryColor.withOpacity(0.3), width: 1.5),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(14),
                bottomLeft: Radius.circular(14),
              ),
              child: Stack(
                children: [
                  video.thumbnailUrl.isNotEmpty
                      ? Image.network(
                          video.thumbnailUrl,
                          width: 140,
                          height: 100,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return _buildThumbnailPlaceholder(categoryColor);
                          },
                        )
                      : _buildThumbnailPlaceholder(categoryColor),

                  Positioned.fill(
                    child: Container(
                      width: 140,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.black.withOpacity(0.3),
                            Colors.transparent,
                          ],
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                        ),
                      ),
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.9),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.play_arrow,
                            color: categoryColor,
                            size: 24,
                          ),
                        ),
                      ),
                    ),
                  ),

                  Positioned(
                    bottom: 6,
                    right: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.75),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '${(video.durationSeconds / 60).round()} min',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      video.title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: primaryTeal,
                        height: 1.2,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      video.description,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey[600],
                        height: 1.3,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: categoryColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            video.category,
                            style: TextStyle(
                              color: categoryColor,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Icon(
                          Icons.chevron_right,
                          color: Colors.grey[400],
                          size: 20,
                        ),
                      ],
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

  Widget _buildThumbnailPlaceholder(Color color) {
    return Container(
      width: 140,
      height: 100,
      color: color.withOpacity(0.1),
      child: Icon(
        _getCategoryIcon(''),
        size: 40,
        color: color.withOpacity(0.4),
      ),
    );
  }

  Widget _buildLoadingSkeleton() {
    final localizations = AppLocalizations.of(context)!;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: accentGreen),
          const SizedBox(height: 16),
          Text(
            localizations.loading,
            style: TextStyle(color: Colors.grey[600], fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    final localizations = AppLocalizations.of(context)!;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            localizations.errorLoadingVideos,
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () => setState(() {}),
            icon: const Icon(Icons.refresh),
            label: Text(localizations.retry),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    final localizations = AppLocalizations.of(context)!;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.video_library_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            localizations.noVideosAvailable,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'No wellness videos found in database',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () async {
              try {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Loading sample videos...'),
                    backgroundColor: accentGreen,
                  ),
                );
                await VideoService().seedSampleVideos();
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('✅ Videos loaded successfully!'),
                    backgroundColor: Colors.green,
                  ),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            icon: const Icon(Icons.download),
            label: const Text('Load Sample Videos'),
            style: ElevatedButton.styleFrom(
              backgroundColor: accentGreen,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoResultsState() {
    final localizations = AppLocalizations.of(context)!;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            localizations.noVideosFound,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'meditation':
        return Icons.self_improvement;
      case 'sleep':
        return Icons.nightlight_round;
      case 'stress':
        return Icons.spa;
      case 'focus':
        return Icons.center_focus_strong;
      case 'breathing':
        return Icons.air;
      default:
        return Icons.play_circle_outline;
    }
  }
}
