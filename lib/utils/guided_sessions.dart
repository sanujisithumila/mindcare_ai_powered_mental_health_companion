/// Guided Sessions — Simple test scripts for UI demos and Q/A
///
/// DESIGN YOUR DAY: Uses context-aware follow-ups based on user input
/// Other sessions: Static flow steps
///
/// Usage in ChatService:
///   - For design_day: Use getDesignYourDayResponse(userInputs, step)
///   - For others: Use getGuidedSessionResponse(sessionType, step)

final Map<String, List<String>> guidedSessions = {
  'cbt_cycle': [
    "Let's work through what's on your mind. What thought is bothering you right now?",
    "What evidence supports this thought? What makes you believe it?",
    "Now, what evidence goes against it? What challenges this thought?",
    "Based on both sides, what's a more balanced way to think about this?",
  ],
  'detach_mindfully': [
    "Let's observe this thought without judgment. What's the thought you're noticing?",
    "Now just notice it—like a cloud passing by. Don't hold onto it. What do you observe?",
    "Good. Take a slow breath. Feel your feet on the ground. How does that feel?",
    "That thought may still be there, but you're not it. How does that shift feel?",
  ],
  'ground_reset': [
    "Let's ground you in the present moment. Look around—name 5 things you can see right now.",
    "Now, what 4 things can you feel? Your feet, your breath, a texture... name them.",
    "Lastly, what 3 sounds can you hear around you?",
    "You're here, you're present. How does that feel now?",
  ],
  'short_walk': [
    "A short walk can reset your mind. Would you rather walk for energy or calm?",
    "Go outside for 2–3 minutes. Notice one thing you see and one thing you hear. I'll be here.",
    "Welcome back! What did you notice during your walk?",
    "Nice. How's your energy shift?",
  ],
  'creative_activity': [
    "A bit of creativity can shift your mood. Pick one: draw, write, or color something for 2 minutes.",
    "Go ahead and create something. Don't worry about being perfect—just let your hands work.",
    "Done! What was it like to create that?",
    "Sometimes making something, anything, reminds us we're still moving forward.",
  ],
};

/// Get a session response by type and step number
/// Returns the next step message, or a completion message if past all steps
String getGuidedSessionResponse(String sessionType, int stepIndex) {
  final session = guidedSessions[sessionType] ?? [];

  if (stepIndex < 0 || stepIndex >= session.length) {
    return "Session complete. You've done great work. How are you feeling now?";
  }

  return session[stepIndex];
}

/// Get the total number of steps for a session
int getSessionStepCount(String sessionType) {
  return guidedSessions[sessionType]?.length ?? 0;
}

// ============================================================================
// DESIGN YOUR DAY — CONTEXT-AWARE RESPONSES
// ============================================================================

/// Intent keywords for context detection
enum DayPlanIntent {
  exam, // study, exam, test, quiz
  work, // meeting, deadline, project, work
  health, // exercise, workout, appointment, doctor
  personal, // errands, shopping, cleanup, chores
  creative, // hobby, art, writing, music
  other,
}

/// Detect intent from user's first priority input
DayPlanIntent _detectDayPlanIntent(String userInput) {
  final lower = userInput.toLowerCase();

  if (lower.contains(RegExp(r'exam|study|test|quiz|class|homework|lecture'))) {
    return DayPlanIntent.exam;
  }
  if (lower.contains(
    RegExp(r'meeting|deadline|project|work|task|report|email'),
  )) {
    return DayPlanIntent.work;
  }
  if (lower.contains(
    RegExp(r'exercise|workout|run|walk|gym|doctor|appointment|health'),
  )) {
    return DayPlanIntent.health;
  }
  if (lower.contains(RegExp(r'garden|clean|shop|errand|chore|laund|grocery'))) {
    return DayPlanIntent.personal;
  }
  if (lower.contains(RegExp(r'draw|paint|write|music|hobby|create|art'))) {
    return DayPlanIntent.creative;
  }

  return DayPlanIntent.other;
}

/// Generate a context-aware follow-up question based on user's first priority
String _getContextFollowup(String userInput) {
  final intent = _detectDayPlanIntent(userInput);

  switch (intent) {
    case DayPlanIntent.exam:
      return "What subject is the exam for, and how long do you have to study?";
    case DayPlanIntent.work:
      return "How much time do you need for this, and are there any other deadlines?";
    case DayPlanIntent.health:
      return "How long does this take? Any other health or wellness tasks today?";
    case DayPlanIntent.personal:
      return "How long will these tasks take? What else is on your plate?";
    case DayPlanIntent.creative:
      return "How much free time do you want for this? Any other priorities first?";
    case DayPlanIntent.other:
      return "Got it. How much time does this need? What else should we fit in?";
  }
}

/// Generate a personalized plan based on collected inputs
String _generatePersonalizedPlan(String firstPriority, String secondInput) {
  final intent = _detectDayPlanIntent(firstPriority);
  final detail = secondInput.trim();

  // Extract key details if available
  String taskName = firstPriority.length > 50
      ? firstPriority.substring(0, 47) + '...'
      : firstPriority;

  switch (intent) {
    case DayPlanIntent.exam:
      return "Here's your study plan:\n"
          "1. Start with $detail first\n"
          "2. Take a 5-min break every 25 minutes\n"
          "3. Review one more time before bed\n"
          "You've got this! Focus on understanding, not perfection.";

    case DayPlanIntent.work:
      return "Here's your work plan:\n"
          "1. Start with $detail first\n"
          "2. Do a quick check-in mid-day\n"
          "3. Wrap up early to avoid burnout\n"
          "Set boundaries—you don't have to finish everything today.";

    case DayPlanIntent.health:
      return "Here's your wellness plan:\n"
          "1. Do $detail as planned\n"
          "2. Stay hydrated throughout the day\n"
          "3. Take a proper break after\n"
          "Taking care of yourself is the best priority.";

    case DayPlanIntent.personal:
      return "Here's your task plan:\n"
          "1. Start with $detail\n"
          "2. Start with the quickest wins first\n"
          "3. Leave time for rest after\n"
          "Small progress is still progress.";

    case DayPlanIntent.creative:
      return "Here's your creative plan:\n"
          "1. Do your main priority first\n"
          "2. Reserve time for $detail without pressure\n"
          "3. Let it flow, no perfectionism needed\n"
          "Creativity is medicine—don't rush it.";

    case DayPlanIntent.other:
      return "Here's your simple plan:\n"
          "1. Start with: $taskName\n"
          "2. Handle one more important task after\n"
          "3. Build in a reset break\n"
          "Break it into small wins. You've got time.";
  }
}

/// Get Design Your Day response with context awareness
///
/// Call this instead of getGuidedSessionResponse() for the 'design_day' session.
///
/// Usage:
///   step 0: User first enters priority
///   step 1: Use getDesignYourDayResponse([firstPriority], 1) → asks context follow-up
///   step 2: Use getDesignYourDayResponse([firstPriority, secondInput], 2) → generates plan
String getDesignYourDayResponse(List<String> userInputs, int step) {
  switch (step) {
    case 0:
      return "Let's design your day together. What's your first priority?";

    case 1:
      // Ask a context-aware follow-up based on their first priority
      if (userInputs.isEmpty) return "What else needs to happen today?";
      return _getContextFollowup(userInputs[0]);

    case 2:
      // Generate a personalized plan using both inputs
      if (userInputs.length < 2) {
        return "Perfect. Let's build a simple plan:\n"
            "1. Handle your top priority first\n"
            "2. Do one other important task\n"
            "3. Take a real break\n"
            "You've got this!";
      }
      return _generatePersonalizedPlan(userInputs[0], userInputs[1]);

    case 3:
      return "Sounds like a solid plan. Now go make it happen—you've got this!";

    default:
      return "Session complete. You did great work planning! How are you feeling?";
  }
}
