class ChatbotLaunchRequest {
  final String? prompt;
  final bool skipIntro;
  final bool skipGreeting;

  const ChatbotLaunchRequest({
    required this.prompt,
    required this.skipIntro,
    required this.skipGreeting,
  });
}

class ChatbotLaunchService {
  static String? _pendingPrompt;
  static bool _skipIntroForNextLaunch = false;
  static bool _skipGreetingForNextLaunch = false;

  static void setPendingPrompt(
    String prompt, {
    bool skipIntro = false,
    bool skipGreeting = false,
  }) {
    _pendingPrompt = prompt.trim().isEmpty ? null : prompt.trim();
    _skipIntroForNextLaunch = skipIntro;
    _skipGreetingForNextLaunch = skipGreeting;
  }

  static ChatbotLaunchRequest consumeLaunchRequest() {
    final prompt = _pendingPrompt;
    final skipIntro = _skipIntroForNextLaunch;
    final skipGreeting = _skipGreetingForNextLaunch;
    _pendingPrompt = null;
    _skipIntroForNextLaunch = false;
    _skipGreetingForNextLaunch = false;
    return ChatbotLaunchRequest(
      prompt: prompt,
      skipIntro: skipIntro,
      skipGreeting: skipGreeting,
    );
  }
}
