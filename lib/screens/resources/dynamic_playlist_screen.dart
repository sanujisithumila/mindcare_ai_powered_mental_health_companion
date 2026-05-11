import 'package:flutter/material.dart';
import 'package:mindcare_ai_powered_mental_health_companion/models/video_model.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/resources/video_player_screen.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/video_service.dart';

class DynamicPlaylistScreen extends StatefulWidget {
  final String title;
  final IconData icon;
  final List<Color> gradientColors;
  final Future<List<VideoModel>> Function() loader;

  const DynamicPlaylistScreen({
    super.key,
    required this.title,
    required this.icon,
    required this.gradientColors,
    required this.loader,
  });

  @override
  State<DynamicPlaylistScreen> createState() => _DynamicPlaylistScreenState();
}

class _DynamicPlaylistScreenState extends State<DynamicPlaylistScreen> {
  static const Color _teal = Color(0xFF00BFA5);

  late Future<List<VideoModel>> _future;
  final Set<String> _favorites = {};

  @override
  void initState() {
    super.initState();
    _future = widget.loader();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final favs = await VideoService().getFavoriteVideos();
    if (mounted) {
      setState(() {
        _favorites
          ..clear()
          ..addAll(favs.map((v) => v.id));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFCF5),
      body: FutureBuilder<List<VideoModel>>(
        future: _future,
        builder: (context, snapshot) {
          final videos = snapshot.data ?? [];
          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _buildHeader(videos.length)),
              if (snapshot.connectionState == ConnectionState.waiting)
                const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator(color: _teal)),
                )
              else if (videos.isEmpty)
                SliverFillRemaining(child: _buildEmpty())
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, i) => _buildVideoTile(videos[i]),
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

  Widget _buildHeader(int count) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: widget.gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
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
              Icon(
                widget.icon,
                color: Colors.white.withValues(alpha: 0.9),
                size: 44,
              ),
              const SizedBox(height: 12),
              Text(
                widget.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '$count EXERCISES',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.75),
                  fontSize: 12,
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVideoTile(VideoModel video) {
    final isFav = _favorites.contains(video.id);
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => VideoPlayerScreen(video: video)),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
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
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(14),
                bottomLeft: Radius.circular(14),
              ),
              child: video.thumbnailUrl.isNotEmpty
                  ? Image.network(
                      video.thumbnailUrl,
                      width: 110,
                      height: 80,
                      fit: BoxFit.cover,
                      gaplessPlayback: true,
                      filterQuality: FilterQuality.low,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return _thumb();
                      },
                      errorBuilder: (_, __, ___) => _thumb(),
                    )
                  : _thumb(),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      video.category,
                      style: const TextStyle(
                        color: _teal,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      video.localizedTitle(
                        Localizations.localeOf(context).languageCode,
                      ),
                      style: const TextStyle(
                        color: Color(0xFF0E365E),
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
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
                        color: _teal,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () async {
                      await VideoService().toggleFavorite(video.id);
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
      ),
    );
  }

  void _showVideoInfo(BuildContext context, VideoModel video) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF152232),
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
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              video.localizedTitle(
                Localizations.localeOf(context).languageCode,
              ),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              video.localizedDescription(
                Localizations.localeOf(context).languageCode,
              ),
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.65),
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
                  Colors.white54,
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

  Widget _thumb() => Container(
    width: 110,
    height: 80,
    color: const Color(0xFFE2EEF3),
    child: Icon(widget.icon, color: _teal.withValues(alpha: 0.6), size: 32),
  );

  Widget _buildEmpty() => Center(
    child: Padding(
      padding: const EdgeInsets.only(top: 80),
      child: Column(
        children: [
          Icon(widget.icon, size: 64, color: const Color(0xFF9BB1BF)),
          const SizedBox(height: 16),
          Text(
            'No ${widget.title.toLowerCase()} yet',
            style: const TextStyle(color: Color(0xFF6F8595), fontSize: 16),
          ),
        ],
      ),
    ),
  );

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
}
