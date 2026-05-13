import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:mindcare_ai_powered_mental_health_companion/l10n/app_localizations.dart';
import 'package:mindcare_ai_powered_mental_health_companion/routes/routes.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/audio_service.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, String>> _slides = [
    {
      "titleKey": "welcomeToMindCare",
      "subtitleKey": "yourMentalHealthJourney",
      "title": "Welcome to MindCare",
      "subtitle": "Your Mental Wellness Journey Starts Here",
      "image": "assets/lottie/success.json",
    },
    {
      "titleKey": "connectWithProfessionals",
      "subtitleKey": "scheduleOnlineMeetings",
      "title": "Talk with MindCare AI",
      "subtitle":
          "Chat anytime with your personal AI companion for emotional support",
      "image": "assets/lottie/chatbot.json",
    },
    {
      "titleKey": "connectWithProfessionals",
      "subtitleKey": "scheduleOnlineMeetings",
      "title": "Your 24/7 AI Companion",
      "subtitle":
          "Talk to MindCare AI anytime – for support, guidance, and daily wellness check-ins",
      "image": "assets/lottie/chatbot.json",
    },
    {
      "titleKey": "trackYourProgress",
      "subtitleKey": "monitorYourGrowth",
      "title": "Track Your Progress",
      "subtitle": "Monitor your growth and mental wellness journey with us",
      "image": "assets/lottie/meditation.json",
    },
  ];

  @override
  void initState() {
    super.initState();
    _startAutoSlide();
  }

  void _startAutoSlide() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 3));
      if (!mounted) return false;
      int next = (_currentPage + 1) % _slides.length;
      _pageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeInOut,
      );
      return true;
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    AudioService().stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _slides.length,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemBuilder: (context, index) => _buildSlide(_slides[index]),
              ),
            ),
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildSlide(Map<String, String> slide) {
    final l = AppLocalizations.of(context)!;
    final titleKey = slide['titleKey'] ?? '';
    final subtitleKey = slide['subtitleKey'] ?? '';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            height: 220,
            child: Center(
              child: Lottie.asset(slide["image"]!, fit: BoxFit.contain),
            ),
          ),
          const SizedBox(height: 30),
          Text(
            titleKey == 'welcomeToMindCare'
                ? 'Welcome to MindCare'
                : titleKey == 'connectWithProfessionals'
                ? l.connectWithProfessionals
                : titleKey == 'trackYourProgress'
                ? l.trackYourProgress
                : titleKey == 'getStarted'
                ? l.getStarted
                : slide["title"]!,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 24,
              color: Color(0xFF0E365E),
              fontWeight: FontWeight.bold,
              letterSpacing: 1.1,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: Text(
              subtitleKey == 'yourMentalHealthJourney'
                  ? l.yourMentalHealthJourney
                  : subtitleKey == 'scheduleOnlineMeetings'
                  ? l.scheduleOnlineMeetings
                  : subtitleKey == 'monitorYourGrowth'
                  ? l.monitorYourGrowth
                  : slide["subtitle"]!,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black54,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 16),
          _buildDotIndicator(),
        ],
      ),
    );
  }

  Widget _buildDotIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_slides.length, (index) {
        bool isActive = _currentPage == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          height: 8,
          width: isActive ? 20 : 8,
          decoration: BoxDecoration(
            color: isActive ? const Color(0xFF00BFA5) : Colors.black26,
            borderRadius: BorderRadius.circular(10),
          ),
        );
      }),
    );
  }

  Widget _buildActionButtons() {
    final l = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(40, 20, 40, 30),
      child: Column(
        children: [
          _buildButton(
            text: l.register,
            onPressed: () => Navigator.pushNamed(context, AppRoutes.signup),
            isPrimary: true,
          ),
          const SizedBox(height: 16),
          _buildButton(
            text: l.login,
            onPressed: () => Navigator.pushNamed(context, AppRoutes.login),
            isPrimary: false,
          ),
        ],
      ),
    );
  }

  Widget _buildButton({
    required String text,
    required VoidCallback onPressed,
    required bool isPrimary,
  }) {
    return isPrimary
        ? ElevatedButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00BFA5),
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 55),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 3,
            ),
            child: Text(
              text,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          )
        : OutlinedButton(
            onPressed: onPressed,
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.white,
              side: const BorderSide(color: Color(0xFF00BFA5), width: 1.5),
              foregroundColor: const Color(0xFF00BFA5),
              minimumSize: const Size(double.infinity, 55),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: Text(
              text,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
            ),
          );
  }
}
