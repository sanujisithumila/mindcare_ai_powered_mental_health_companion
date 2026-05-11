import 'package:flutter/material.dart';

/// Shared subtle animated background used by Profile, Resources, and Booking
/// headers to keep a consistent calming visual language.
class CalmingHeaderBackground extends StatelessWidget {
  final Animation<double> animation;

  const CalmingHeaderBackground({super.key, required this.animation});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final t = animation.value;
        return Stack(
          children: [
            Positioned(
              left: -42 + (26 * t),
              top: 8,
              child: _blurCircle(
                size: 84,
                color: Colors.white.withValues(alpha: 0.24),
              ),
            ),
            Positioned(
              right: 24,
              top: 14 + (10 * (1 - t)),
              child: _blurCircle(
                size: 56,
                color: const Color(0xFF9FE7DE).withValues(alpha: 0.30),
              ),
            ),
            Positioned(
              right: 92 - (20 * t),
              bottom: 10,
              child: _blurCircle(
                size: 42,
                color: Colors.white.withValues(alpha: 0.20),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _blurCircle({required double size, required Color color}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
