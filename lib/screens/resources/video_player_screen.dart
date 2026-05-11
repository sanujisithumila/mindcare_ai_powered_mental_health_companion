import 'package:flutter/material.dart';
import 'package:pod_player/pod_player.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../services/video_service.dart';
import '../../models/video_model.dart';

class VideoPlayerScreen extends StatefulWidget {
  final VideoModel video;

  const VideoPlayerScreen({super.key, required this.video});

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  PodPlayerController? _controller;
  bool _hasError = false;
  bool _isInitialized = false;
  int _watchStartTime = 0;
  bool _completionTracked = false;
  int _lastProgressSyncSecond = -1;

  String _t(String en, String si, String ta) {
    final code = Localizations.localeOf(context).languageCode;
    if (code == 'si') return si;
    if (code == 'ta') return ta;
    return en;
  }

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    final videoId = widget.video.videoId;

    if (videoId.isEmpty || videoId.length != 11) {
      if (mounted) setState(() => _hasError = true);
      return;
    }

    _watchStartTime = DateTime.now().millisecondsSinceEpoch;

    try {
      _controller = PodPlayerController(
        playVideoFrom: PlayVideoFrom.youtube(
          'https://www.youtube.com/watch?v=$videoId',
        ),
        podPlayerConfig: const PodPlayerConfig(
          autoPlay: false,
          isLooping: false,
        ),
      );
      await _controller!.initialise();
      if (mounted) {
        setState(() => _isInitialized = true);
        VideoService().trackVideoStarted(widget.video.id);
        _controller!.addListener(_playerListener);
      }
    } catch (e) {
      if (mounted) setState(() => _hasError = true);
    }
  }

  void _playerListener() {
    if (!mounted || _controller == null) return;
    final value = _controller!.videoPlayerValue;
    if (value != null && value.isInitialized) {
      final duration = value.duration;
      final position = value.position;
      final totalSeconds = duration.inSeconds;
      final watchedSeconds = position.inSeconds;
      if (totalSeconds > 0) {
        if (watchedSeconds >= 0 &&
            watchedSeconds % 5 == 0 &&
            watchedSeconds != _lastProgressSyncSecond) {
          _lastProgressSyncSecond = watchedSeconds;
          VideoService().trackVideoProgress(
            videoId: widget.video.id,
            watchedSeconds: watchedSeconds,
            totalDurationSeconds: totalSeconds,
          );
        }

        final progress = watchedSeconds / totalSeconds;
        if (!_completionTracked && progress >= 0.8) {
          _completionTracked = true;
          final watchTime =
              (DateTime.now().millisecondsSinceEpoch - _watchStartTime) ~/ 1000;
          VideoService().trackVideoCompleted(widget.video.id, watchTime);
        }
      }

      if (duration.inSeconds > 0 &&
          position.inSeconds >= duration.inSeconds - 1 &&
          !_controller!.isVideoPlaying) {
        final watchTime =
            (DateTime.now().millisecondsSinceEpoch - _watchStartTime) ~/ 1000;
        if (!_completionTracked) {
          _completionTracked = true;
          VideoService().trackVideoCompleted(widget.video.id, watchTime);
        }
        _controller!.removeListener(_playerListener);
        _showCompletionDialog();
      }
    }
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Color(0xFFE0F7FA),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle,
                color: Color(0xFF00BFA5),
                size: 48,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Video Completed!',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              _t(
                'Great job! Keep practicing for better mental wellness.',
                'හොඳ වැඩක්! මනස සුවයට දිගටම පුහුණු වන්න.',
                'அற்புதம்! மனநலத்திற்கு தொடர்ந்து பயிற்சி செய்யுங்கள்.',
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00BFA5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 12,
                ),
              ),
              child: Text(
                _t('Done', 'හරි', 'முடிந்தது'),
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    final value = _controller?.videoPlayerValue;
    if (value != null && value.isInitialized) {
      VideoService().trackVideoProgress(
        videoId: widget.video.id,
        watchedSeconds: value.position.inSeconds,
        totalDurationSeconds: value.duration.inSeconds,
      );
    }
    _controller?.removeListener(_playerListener);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return Scaffold(
        backgroundColor: const Color(0xFF0E365E),
        appBar: AppBar(
          backgroundColor: const Color(0xFF0E365E),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.white, size: 64),
              const SizedBox(height: 20),
              Text(
                _t(
                  'Cannot Play In-App',
                  'යෙදුම තුළ වාදනය කළ නොහැක',
                  'பயன்பாட்டில் இயக்க முடியாது',
                ),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Text(
                  _t(
                    'This video is restricted from in-app playback. Tap below to watch it in YouTube.',
                    'මෙම වීඩියෝව යෙදුම තුළ වාදනයට සීමා කර ඇත. YouTube තුළ බැලීමට පහළ බොත්තම තට්ටු කරන්න.',
                    'இந்த வீடியோ பயன்பாட்டில் இயக்கப்பட முடியாது. YouTube-ல் பார்க்க கீழே அழுத்தவும்.',
                  ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () async {
                  final url = Uri.parse(widget.video.youtubeUrl);
                  if (await canLaunchUrl(url)) {
                    await launchUrl(url, mode: LaunchMode.externalApplication);
                  }
                },
                icon: const Icon(Icons.open_in_new, color: Colors.white),
                label: Text(
                  _t(
                    'Open in YouTube',
                    'YouTube තුළ විවෘත කරන්න',
                    'YouTube-ல் திறக்கவும்',
                  ),
                  style: TextStyle(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF0000),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00BFA5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  _t('Go Back', 'ආපසු යන්න', 'திரும்பிச் செல்ல'),
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0E365E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0E365E),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.video.localizedTitle(
            Localizations.localeOf(context).languageCode,
          ),
          style: const TextStyle(color: Colors.white, fontSize: 16),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: Column(
        children: [
          if (_isInitialized && _controller != null)
            PodVideoPlayer(controller: _controller!)
          else
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Container(
                color: Colors.black,
                child: const Center(
                  child: CircularProgressIndicator(color: Color(0xFF00BFA5)),
                ),
              ),
            ),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xFFF8FAFF),
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 20),
                    _buildDescription(),
                    const SizedBox(height: 20),
                    _buildTips(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.video.localizedTitle(
            Localizations.localeOf(context).languageCode,
          ),
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0E365E),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF00BFA5).withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                widget.video.category,
                style: const TextStyle(
                  color: Color(0xFF00BFA5),
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Icon(Icons.timer, size: 16, color: Colors.grey[600]),
            const SizedBox(width: 4),
            Text(
              '${(widget.video.durationSeconds / 60).round()} ${_t('min', 'මිනි', 'நிமி')}',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDescription() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _t('About this video', 'මෙම වීඩියෝව පිළිබඳව', 'இந்த வீடியோ பற்றி'),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0E365E),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          widget.video.localizedDescription(
            Localizations.localeOf(context).languageCode,
          ),
          style: const TextStyle(
            fontSize: 14,
            height: 1.6,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildTips() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE0F7FA),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.lightbulb_outline, color: Color(0xFF00BFA5)),
              const SizedBox(width: 8),
              Text(
                _t(
                  'Mental Wellness Tips',
                  'මානසික සුවතා උපදෙස්',
                  'மனநல குறிப்புகள்',
                ),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF0E365E),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildTip(
            _t(
              'Tap the fullscreen button for a better viewing experience',
              'හොඳ නැරඹීමක් සඳහා fullscreen බොත්තම භාවිත කරන්න',
              'சிறந்த பார்வைக்காக முழுத்திரை பொத்தானை அழுத்தவும்',
            ),
          ),
          _buildTip(
            _t(
              'Find a quiet, comfortable space',
              'නිශ්ශබ්ද සහ සැප පහසු ස්ථානයක් තෝරන්න',
              'அமைதியான, வசதியான இடத்தைத் தேர்வுசெய்க',
            ),
          ),
          _buildTip(
            _t(
              'Use headphones for better immersion',
              'වඩා හොඳ අත්දැකීමක් සඳහා හෙඩ්ෆෝන් භාවිත කරන්න',
              'சிறந்த அனுபவத்திற்காக ஹெட்போன் பயன்படுத்தவும்',
            ),
          ),
          _buildTip(
            _t(
              'Practice regularly for lasting benefits',
              'දිගුකාලීන ප්‍රතිලාභ සඳහා නිතිපතා පුහුණු වන්න',
              'நீடித்த பலன்களுக்கு தொடர்ந்து பயிற்சி செய்யுங்கள்',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTip(String tip) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle, size: 18, color: Color(0xFF00BFA5)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              tip,
              style: const TextStyle(fontSize: 14, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }
}
