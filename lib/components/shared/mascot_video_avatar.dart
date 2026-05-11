import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class MascotVideoAvatar extends StatefulWidget {
  final double size;
  final String assetPath;
  final BoxFit fit;

  const MascotVideoAvatar({
    super.key,
    required this.size,
    this.assetPath = 'assets/lottie/Mascot_Animation.mp4',
    this.fit = BoxFit.cover,
  });

  @override
  State<MascotVideoAvatar> createState() => _MascotVideoAvatarState();
}

class _MascotVideoAvatarState extends State<MascotVideoAvatar> {
  late final VideoPlayerController _controller;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset(widget.assetPath)
      ..setLooping(true)
      ..setVolume(0);

    _controller.initialize().then((_) {
      if (!mounted) return;
      setState(() => _ready = true);
      _controller.play();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    return ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: _ready
            ? FittedBox(
                fit: widget.fit,
                child: SizedBox(
                  width: _controller.value.size.width,
                  height: _controller.value.size.height,
                  child: VideoPlayer(_controller),
                ),
              )
            : Container(color: const Color(0x1400BFA5)),
      ),
    );
  }
}
