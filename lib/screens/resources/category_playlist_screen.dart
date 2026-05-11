import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/video_model.dart';
import '../../services/video_service.dart';
import 'video_player_screen.dart';

class CategoryPlaylistScreen extends StatefulWidget {
  final String category; // localized display name shown in the header
  final String categoryKey; // stable Firestore doc ID, e.g. "self_motivation"
  final Color cardColor;
  final IconData categoryIcon;

  const CategoryPlaylistScreen({
    super.key,
    required this.category,
    required this.categoryKey,
    required this.cardColor,
    required this.categoryIcon,
  });

  @override
  State<CategoryPlaylistScreen> createState() => _CategoryPlaylistScreenState();
}

class _CategoryPlaylistScreenState extends State<CategoryPlaylistScreen> {
  static const Color _dark = Color(0xFF0E365E);
  static const Color _teal = Color(0xFF00BFA5);
  final VideoService _videoService = VideoService();

  final Set<String> _favorites = {};

  /// IDs of videos completed by the user, used for session unlocking.
  Set<String> _completedIds = {};

  @override
  void initState() {
    super.initState();
    _loadFavorites();
    _loadCompleted();
    _videoService.refreshMissingVideoMetadata();
  }

  Future<void> _loadFavorites() async {
    final favVideos = await _videoService.getFavoriteVideos();
    if (mounted) {
      setState(() {
        _favorites.addAll(favVideos.map((v) => v.id));
      });
    }
  }

  Future<void> _loadCompleted() async {
    final ids = await _videoService.getCompletedVideoIds();
    if (mounted) {
      setState(() {
        _completedIds = ids.toSet();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFCF5),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('resources')
            .doc(widget.categoryKey)
            .collection('videos')
            .where('isActive', isEqualTo: true)
            .snapshots(),
        builder: (context, snapshot) {
          final videos = <VideoModel>[];
          if (snapshot.hasData) {
            for (var doc in snapshot.data!.docs) {
              try {
                final data = doc.data() as Map<String, dynamic>;
                videos.add(VideoModel.fromMap({'docId': doc.id, ...data}));
              } catch (_) {}
            }
            videos.sort((a, b) {
              final bySession = VideoService.resolveSessionOrder(
                a,
              ).compareTo(VideoService.resolveSessionOrder(b));
              if (bySession != 0) return bySession;
              return a.title.toLowerCase().compareTo(b.title.toLowerCase());
            });
          }

          // Build a map: order → videoId for reverse lookup
          final orderToId = {
            for (final v in videos) VideoService.resolveSessionOrder(v): v.id,
          };

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: _buildHeader(
                  videos.length,
                  videos.where((v) => _completedIds.contains(v.id)).length,
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                sliver: snapshot.connectionState == ConnectionState.waiting
                    ? SliverToBoxAdapter(child: _buildLoading())
                    : videos.isEmpty
                    ? SliverToBoxAdapter(child: _buildEmpty())
                    : SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) =>
                              _buildVideoTile(videos[index], index, orderToId),
                          childCount: videos.length,
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader(int count, int completedCount) {
    final completionRate = count == 0
        ? 0
        : ((completedCount / count) * 100).round();
    final headerImage = _imageForCategoryKey(widget.categoryKey);
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [_dark, Color(0xFF0D4F6B), _teal],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(0),
              child: Image.asset(
                headerImage,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withValues(alpha: 0.45),
                    Colors.black.withValues(alpha: 0.2),
                  ],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: CustomPaint(painter: _BirdsSilhouettePainter()),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Align(
                    alignment: Alignment.topLeft,
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    '$count EXERCISES',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 13,
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.category,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Complete at least 80% of each session to unlock the next one.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.82),
                      fontSize: 12,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$completionRate% completed',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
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
    );
  }

  Widget _buildVideoTile(
    VideoModel video,
    int index,
    Map<int, String> orderToId,
  ) {
    final isFav = _favorites.contains(video.id);

    // A video is locked if its order > 1 AND the previous video hasn't been watched
    final sessionOrder = VideoService.resolveSessionOrder(video);
    final bool isLocked =
        sessionOrder > 1 &&
        !_completedIds.contains(orderToId[sessionOrder - 1]);

    return GestureDetector(
      onTap: isLocked
          ? () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text(
                    'Watch at least 80% of the previous session to unlock this one.',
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
                  builder: (context) => VideoPlayerScreen(video: video),
                ),
              );
              // Reload completed IDs so newly-completed session unlocks next one.
              _loadCompleted();
            },
      child: Stack(
        children: [
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: isLocked ? const Color(0xFFF1F5F9) : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: widget.cardColor.withValues(alpha: 0.22),
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0E365E).withValues(alpha: 0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                // ── Thumbnail ──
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
                              width: 92,
                              height: 80,
                              fit: BoxFit.cover,
                              gaplessPlayback: true,
                              filterQuality: FilterQuality.low,
                              loadingBuilder:
                                  (context, child, loadingProgress) {
                                    if (loadingProgress == null) return child;
                                    return _thumbPlaceholder();
                                  },
                              errorBuilder: (_, __, ___) => _thumbPlaceholder(),
                            )
                          : _thumbPlaceholder(),
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.black.withValues(alpha: 0.4),
                                Colors.transparent,
                              ],
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Info ──
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.category,
                          style: TextStyle(
                            color: _teal,
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          video.localizedTitle(
                            Localizations.localeOf(context).languageCode,
                          ),
                          style: const TextStyle(
                            color: Color(0xFF0E365E),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _displayVideoTime(video),
                          style: TextStyle(
                            color: const Color(0xFF607D8B),
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Session ${video.sessionNumber}',
                          style: TextStyle(
                            color: widget.cardColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // ── Actions ──
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () async {
                          await _videoService.toggleFavorite(video.id);
                          setState(() {
                            if (isFav) {
                              _favorites.remove(video.id);
                            } else {
                              _favorites.add(video.id);
                            }
                          });
                        },
                        child: Icon(
                          isFav ? Icons.favorite : Icons.favorite_border,
                          color: isFav
                              ? const Color(0xFFFF5D73)
                              : const Color(0xFF8FA2B5),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: () => _showVideoInfo(context, video),
                        child: const Icon(
                          Icons.info_outline,
                          color: Color(0xFF8FA2B5),
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ), // ← closes inner Container
          // ── Lock overlay ──────────────────────────────────────────────────
          if (isLocked)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.34),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0E365E).withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.lock_rounded,
                            color: Colors.white,
                            size: 13,
                          ),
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
                    const SizedBox(height: 6),
                    const Text(
                      'Watch previous video\nto unlock',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10.5,
                        height: 1.35,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ], // ← closes Stack children
      ), // ← closes Stack
    );
  }

  void _showVideoInfo(BuildContext context, VideoModel video) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFD8E2EA),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              video.title,
              style: const TextStyle(
                color: Color(0xFF0E365E),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              video.description,
              style: TextStyle(
                color: const Color(0xFF4A6577),
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                _infoBadge(video.category, _teal),
                const SizedBox(width: 8),
                _infoBadge(
                  '${(video.durationSeconds / 60).round()} min',
                  const Color(0xFF6E8799),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _thumbPlaceholder() {
    return Container(
      width: 110,
      height: 80,
      color: const Color(0xFFE2EEF3),
      child: Icon(
        widget.categoryIcon,
        color: _teal.withValues(alpha: 0.75),
        size: 32,
      ),
    );
  }

  Widget _buildLoading() {
    return const Padding(
      padding: EdgeInsets.only(top: 60),
      child: Center(child: CircularProgressIndicator(color: _teal)),
    );
  }

  Widget _buildEmpty() {
    return Padding(
      padding: const EdgeInsets.only(top: 80),
      child: Column(
        children: [
          Icon(widget.categoryIcon, size: 64, color: const Color(0xFF9BB1BF)),
          const SizedBox(height: 16),
          Text(
            'No ${widget.category} videos yet',
            style: const TextStyle(color: Color(0xFF6F8595), fontSize: 16),
          ),
        ],
      ),
    );
  }

  String _displayVideoTime(VideoModel video) {
    final raw = video.videoTime.trim();
    if (raw.isNotEmpty) {
      final numeric = int.tryParse(raw);
      if (numeric != null) return '$numeric mins';
      if (raw.toLowerCase().contains('min')) return raw;
      return '$raw mins';
    }
    return '${(video.durationSeconds / 60).round()} mins';
  }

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
}

// ── Decorative silhouette painter ─────────────────────────────────────────────
class _BirdsSilhouettePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..style = PaintingStyle.fill;

    // Mountain/hills silhouette at the bottom
    final path = Path();
    path.moveTo(0, size.height);
    path.lineTo(0, size.height * 0.65);
    path.quadraticBezierTo(
      size.width * 0.15,
      size.height * 0.45,
      size.width * 0.3,
      size.height * 0.55,
    );
    path.quadraticBezierTo(
      size.width * 0.45,
      size.height * 0.65,
      size.width * 0.5,
      size.height * 0.5,
    );
    path.quadraticBezierTo(
      size.width * 0.65,
      size.height * 0.3,
      size.width * 0.8,
      size.height * 0.45,
    );
    path.quadraticBezierTo(
      size.width * 0.9,
      size.height * 0.55,
      size.width,
      size.height * 0.5,
    );
    path.lineTo(size.width, size.height);
    path.close();
    canvas.drawPath(path, paint);

    // Small bird shapes
    final birdPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    void drawBird(double x, double y, double scale) {
      final bird = Path();
      bird.moveTo(x, y);
      bird.quadraticBezierTo(x + 6 * scale, y - 5 * scale, x + 12 * scale, y);
      bird.moveTo(x, y);
      bird.quadraticBezierTo(x - 6 * scale, y - 5 * scale, x - 12 * scale, y);
      canvas.drawPath(bird, birdPaint);
    }

    drawBird(size.width * 0.6, size.height * 0.15, 1.2);
    drawBird(size.width * 0.7, size.height * 0.1, 0.9);
    drawBird(size.width * 0.75, size.height * 0.2, 1.0);
    drawBird(size.width * 0.55, size.height * 0.22, 0.7);
    drawBird(size.width * 0.82, size.height * 0.15, 0.8);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
