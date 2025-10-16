import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';
import 'package:audioplayers/audioplayers.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final Random _random = Random();
  final AudioPlayer _player = AudioPlayer();
  final int _numLeaves = 10;

  List<double> _startX = [];
  List<double> _size = [];
  List<double> _speed = [];

  @override
  void initState() {
    super.initState();

    // Initialize random positions, sizes, speed for leaves
    for (int i = 0; i < _numLeaves; i++) {
      _startX.add(_random.nextDouble() * 400);
      _size.add(20 + _random.nextDouble() * 20);
      _speed.add(2 + _random.nextDouble() * 3);
    }

    // Animation controller
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    // Play calm sound
    _playCalmSound();

    // Navigate after 5 seconds
    Timer(const Duration(seconds: 5), () {
      Navigator.pushReplacementNamed(context, '/onboarding');
    });
  }

  void _playCalmSound() async {
    await _player.play(AssetSource('sounds/calm_sound.mp3'));
  }

  @override
  void dispose() {
    _controller.dispose();
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      body: Stack(
        children: [
          // Gradient Background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFB2EBF2), Color(0xFFC8E6C9)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          // Falling leaves animation
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Stack(
                children: List.generate(_numLeaves, (index) {
                  double top =
                      (_controller.value * 800 * _speed[index]) % screenHeight;
                  return Positioned(
                    top: top,
                    left: _startX[index],
                    child: Transform.rotate(
                      angle: top / 100,
                      child: Icon(
                        Icons.local_florist,
                        color: Colors.greenAccent.withOpacity(0.6),
                        size: _size[index],
                      ),
                    ),
                  );
                }),
              );
            },
          ),

          // Center Text
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Text(
                  "Take a deep breath",
                  style: TextStyle(
                    fontSize: 32,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  "Your mental wellness journey starts here",
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.white70,
                    fontWeight: FontWeight.w400,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
