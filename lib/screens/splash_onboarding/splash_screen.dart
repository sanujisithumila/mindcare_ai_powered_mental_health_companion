import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';
import 'package:mindcare_ai_powered_mental_health_companion/l10n/app_localizations.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/audio_service.dart';
import 'package:mindcare_ai_powered_mental_health_companion/screens/auth/auth_state_handler.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  // Letter-by-letter reveal for "Take a deep breath"
  final String _splashText = "Take a deep breath";
  int _visibleLetters = 0;
  Timer? _letterTimer;

  final Random _random = Random();
  final int _numLeaves = 10;

  final List<double> _startX = [];
  final List<double> _size = [];
  final List<double> _speed = [];

  @override
  void initState() {
    super.initState();

    for (int i = 0; i < _numLeaves; i++) {
      _startX.add(_random.nextDouble() * 400);
      _size.add(20 + _random.nextDouble() * 20);
      _speed.add(2 + _random.nextDouble() * 3);
    }

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..repeat();

    // Reduced fade-in from 4s → 2.5s
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..forward();

    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.05).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );

    // Start letter-by-letter text reveal after 800ms
    Future.delayed(const Duration(milliseconds: 800), () {
      if (!mounted) return;
      _letterTimer = Timer.periodic(const Duration(milliseconds: 70), (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }
        setState(() {
          if (_visibleLetters < _splashText.length) {
            _visibleLetters++;
          } else {
            timer.cancel();
          }
        });
      });
    });

    AudioService().play('sounds/calm_sound.mp3');

    // Fade out at 6s, navigate at 7s (reduced from 9s/10s)
    Timer(const Duration(seconds: 6), () {
      if (mounted) {
        _fadeController.reverse();
      }
    });

    Timer(const Duration(seconds: 7), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                const AuthStateHandler(),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return FadeTransition(opacity: animation, child: child);
                },
            transitionDuration: const Duration(milliseconds: 800),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _letterTimer?.cancel();
    _controller.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final lang = Localizations.localeOf(context).languageCode;
    final isIndic = lang == 'si' || lang == 'ta';
    final screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      backgroundColor: const Color(0xFF0E365E),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0E365E), Color(0xFF00BFA5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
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
                        color: Colors.greenAccent.withValues(alpha: 0.6),
                        size: _size[index],
                      ),
                    ),
                  );
                }),
              );
            },
          ),
          Center(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 70),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Splash logo
                      Image.asset(
                        'assets/images/App_Logo1.png',
                        width: 214,
                        height: 214,
                      ),
                      const SizedBox(height: 12),
                      // Letter-by-letter reveal
                      Text(
                        l.welcomeToMindCare,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: isIndic ? 27 : 32,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 30),
                        child: Text(
                          l.yourMentalHealthJourney,
                          style: TextStyle(
                            fontSize: isIndic ? 15.5 : 18,
                            color: Colors.white70,
                            fontWeight: FontWeight.w400,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
