import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

class GuidedAudioScreen extends StatefulWidget {
  const GuidedAudioScreen({super.key});

  @override
  State<GuidedAudioScreen> createState() => _GuidedAudioScreenState();
}

class _GuidedAudioScreenState extends State<GuidedAudioScreen>
    with SingleTickerProviderStateMixin {
  static const Color _navy = Color(0xFF0E365E);
  static const Color _teal = Color(0xFF00BFA5);
  static const Color _amber = Color(0xFFF4A261);
  static const Color _softYellow = Color(0xFFFFD166);

  final AudioPlayer _player = AudioPlayer();
  final List<_AudioTrack> _tracks = const [
    _AudioTrack(
      title: 'Calming Breath Session',
      subtitle: 'Slow breathing with gentle guidance',
      assetPath: 'sounds/audio1.mp3',
    ),
    _AudioTrack(
      title: 'Grounding Body Scan',
      subtitle: 'Release tension from head to toe',
      assetPath: 'sounds/audio2.mp3',
    ),
    _AudioTrack(
      title: 'Mindful Reset',
      subtitle: 'Settle your thoughts and breathe easy',
      assetPath: 'sounds/audio3.mp3',
    ),
    _AudioTrack(
      title: 'Deep Rest Wind-down',
      subtitle: 'Soft guidance for a restful mind',
      assetPath: 'sounds/audio4.mp3',
    ),
  ];

  int _currentIndex = 0;
  bool _isPlaying = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  late final StreamSubscription<Duration> _positionSub;
  late final StreamSubscription<Duration> _durationSub;
  late final StreamSubscription<void> _completeSub;
  late final AnimationController _visualizerCtrl;

  @override
  void initState() {
    super.initState();
    _visualizerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _positionSub = _player.onPositionChanged.listen((value) {
      if (!mounted) return;
      setState(() => _position = value);
    });
    _durationSub = _player.onDurationChanged.listen((value) {
      if (!mounted) return;
      setState(() => _duration = value);
    });
    _completeSub = _player.onPlayerComplete.listen((_) {
      _playNext();
    });
    _playCurrent();
  }

  @override
  void dispose() {
    _positionSub.cancel();
    _durationSub.cancel();
    _completeSub.cancel();
    _visualizerCtrl.dispose();
    _player.dispose();
    super.dispose();
  }

  Future<void> _playCurrent() async {
    final track = _tracks[_currentIndex];
    await _player.stop();
    await _player.play(AssetSource(track.assetPath));
    if (!mounted) return;
    setState(() {
      _isPlaying = true;
      _position = Duration.zero;
    });
    _visualizerCtrl.repeat();
  }

  Future<void> _playNext() async {
    final next = (_currentIndex + 1) % _tracks.length;
    setState(() => _currentIndex = next);
    await _playCurrent();
  }

  Future<void> _togglePlay() async {
    if (_isPlaying) {
      await _player.pause();
      if (!mounted) return;
      setState(() => _isPlaying = false);
      _visualizerCtrl.stop();
      return;
    }
    await _player.resume();
    if (!mounted) return;
    setState(() => _isPlaying = true);
    _visualizerCtrl.repeat();
  }

  Future<void> _seek(double value) async {
    final ms = (_duration.inMilliseconds * value).round();
    await _player.seek(Duration(milliseconds: ms));
  }

  @override
  Widget build(BuildContext context) {
    final track = _tracks[_currentIndex];
    final progress = _duration.inMilliseconds == 0
        ? 0.0
        : _position.inMilliseconds / _duration.inMilliseconds;

    return Scaffold(
      backgroundColor: const Color(0xFFFFFCF5),
      appBar: AppBar(
        title: const Text('Guided Audio'),
        backgroundColor: _navy,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [_navy, _teal, _softYellow],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.0, 0.62, 1.0],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const SizedBox(height: 4),
                const Spacer(flex: 1),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 190,
                      height: 190,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.15),
                      ),
                    ),
                    Container(
                      width: 168,
                      height: 168,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.55),
                          width: 1.3,
                        ),
                        gradient: RadialGradient(
                          colors: [
                            Colors.white.withValues(alpha: 0.24),
                            Colors.white.withValues(alpha: 0.09),
                          ],
                        ),
                      ),
                      child: _AudioVisualizer(
                        animation: _visualizerCtrl,
                        isPlaying: _isPlaying,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  track.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  track.subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _format(_position),
                      style: const TextStyle(color: Colors.white70),
                    ),
                    Text(
                      _format(_duration),
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
                Slider(
                  value: progress.clamp(0.0, 1.0),
                  onChanged: (value) => _seek(value),
                  activeColor: _amber,
                  inactiveColor: Colors.white.withValues(alpha: 0.35),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: _playNext,
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: 0.26),
                        foregroundColor: _navy,
                      ),
                      icon: const Icon(Icons.skip_next_rounded),
                      label: const Text('Next'),
                    ),
                    const SizedBox(width: 12),
                    FilledButton(
                      onPressed: _togglePlay,
                      style: FilledButton.styleFrom(
                        backgroundColor: _amber,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(60, 48),
                      ),
                      child: Icon(
                        _isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'Plays continuously. Next calming audio starts automatically.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.92),
                    fontSize: 12.5,
                  ),
                ),
                const Spacer(flex: 1),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _format(Duration value) {
    final minutes = value.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = value.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}

class _AudioVisualizer extends StatelessWidget {
  final Animation<double> animation;
  final bool isPlaying;

  const _AudioVisualizer({required this.animation, required this.isPlaying});

  @override
  Widget build(BuildContext context) {
    final bars = <double>[0.35, 0.62, 0.9, 0.7, 0.45];
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final t = animation.value;
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: List.generate(bars.length, (i) {
            final wave = (0.5 + 0.5 * (i.isEven ? (1 - t) : t));
            final height = isPlaying ? (20 + (38 * bars[i] * wave)) : 16.0;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                width: 7,
                height: height,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

class _AudioTrack {
  final String title;
  final String subtitle;
  final String assetPath;

  const _AudioTrack({
    required this.title,
    required this.subtitle,
    required this.assetPath,
  });
}
