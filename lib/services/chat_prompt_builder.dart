import 'package:mindcare_ai_powered_mental_health_companion/models/chat_message_model.dart';

class ChatPromptBuildResult {
  final String prompt;
  final int charCount;
  final int estimatedTokens;

  const ChatPromptBuildResult({
    required this.prompt,
    required this.charCount,
    required this.estimatedTokens,
  });
}

class ChatPromptBuilder {
  const ChatPromptBuilder();

  ChatPromptBuildResult build({
    required String systemInstruction,
    required Map<String, dynamic> profileSummary,
    required List<ChatMessage> recentMessages,
    required String currentUserMessage,
    List<String> userFacts = const <String>[],
    int maxChars = 2400,
  }) {
    final assembledRaw = profileSummary['assembledContext'];
    final assembled = assembledRaw is Map
        ? Map<String, dynamic>.from(assembledRaw)
        : const <String, dynamic>{};

    final mentalScoresRaw = assembled['mentalScores'];
    final mentalScores = mentalScoresRaw is Map
        ? Map<String, dynamic>.from(mentalScoresRaw)
        : const <String, dynamic>{};

    // Build a compact, token-efficient context using only safe summaries.
    final userName = (profileSummary['userName'] ?? 'there').toString();
    final currentMood =
        (assembled['currentMood'] ??
                profileSummary['currentMood'] ??
                'moderate')
            .toString();
    final tone =
        (assembled['tonePreference'] ??
                profileSummary['tonePreference'] ??
                profileSummary['toneMode'] ??
                'friendly')
            .toString();
    final lastSession =
        (assembled['lastSessionSummary'] ??
                profileSummary['lastSessionSummary'] ??
                profileSummary['chatSummary'] ??
                'No recent session summary')
            .toString();
    final journalThemes =
        (profileSummary['journalThemes'] as List?) ?? <String>[];
    final journalSentiment = (profileSummary['journalSentiment'] ?? 'neutral')
        .toString();
    final journalSummary =
        (assembled['journalSummary'] ?? profileSummary['journalSummary'] ?? '')
            .toString();
    final avgMood7 =
        (assembled['averageMood7Days'] ??
                profileSummary['weeklyAverageMood'] ??
                3.0)
            .toString();
    final stress =
        (mentalScores['stress'] ?? profileSummary['stressScore'] ?? 3.0)
            .toString();
    final anxiety =
        (mentalScores['anxiety'] ?? profileSummary['anxietyScore'] ?? 3.0)
            .toString();
    final loneliness =
        (mentalScores['loneliness'] ?? profileSummary['lonelinessScore'] ?? 3.0)
            .toString();
    final overall =
        (mentalScores['overall'] ?? profileSummary['overallMentalScore'] ?? 3.0)
            .toString();

    final importantEvents =
        (assembled['upcomingEvents'] as List?) ??
        (profileSummary['upcomingEvents'] as List?) ??
        (profileSummary['importantEvents'] as List?) ??
        <Map<String, dynamic>>[];
    final preferences =
        (assembled['preferences'] as List?) ??
        (profileSummary['preferences'] as List?) ??
        (profileSummary['preferredActivities'] as List?) ??
        <String>[];
    final facts =
        (assembled['facts'] as List?) ??
        (profileSummary['facts'] as List?) ??
        userFacts;
    final favoriteVideos =
        (assembled['favoriteVideos'] as List?) ??
        (profileSummary['favoriteVideos'] as List?) ??
        <Map<String, dynamic>>[];
    final profileNarrative =
        (assembled['profileSummary'] ?? profileSummary['profileSummary'] ?? '')
            .toString();

    final eventsText = importantEvents
        .take(4)
        .map((e) {
          final title = (e['eventTitle'] ?? e['title'] ?? '').toString();
          final date = e['eventDate'] is DateTime
              ? (e['eventDate'] as DateTime).toIso8601String().split('T').first
              : e['eventDate']?.toString() ?? '';
          return title.isEmpty ? '' : '$title (${date})';
        })
        .where((s) => s.isNotEmpty)
        .join(', ');

    final factsText = facts.isNotEmpty
        ? ' | userFacts:${facts.take(3).join(", ")}'
        : '';

    final profileLine =
        'userName:$userName | mood:$currentMood | avgMood7:$avgMood7 | mentalScores:{stress:$stress, anxiety:$anxiety, loneliness:$loneliness, overall:$overall} | tone:$tone | lastSession:${_trim(lastSession, 220)} | journalSummary:${_trim(journalSummary, 180)} | journals:${journalThemes.take(4).join(', ')} | journalSentiment:$journalSentiment | preferences:${preferences.take(4).join(', ')} | favorites:${favoriteVideos.take(4).map((e) => (e is Map ? (e['videoId'] ?? '').toString() : e.toString())).where((v) => v.isNotEmpty).join(', ')} | events:$eventsText$factsText';

    final promptBuffer = StringBuffer()
      ..writeln('SYSTEM: ${_trim(systemInstruction, 350)}')
      ..writeln('PROFILE_SUMMARY: $profileLine')
      ..writeln('PROFILE_NARRATIVE: ${_trim(profileNarrative, 350)}')
      ..writeln('ASSEMBLED_CONTEXT: ${_trim(assembled.toString(), 500)}')
      ..writeln('CURRENT_USER_MESSAGE: ${_trim(currentUserMessage, 400)}')
      ..writeln(
        'REPLY_RULES: empathetic, supportive, and complete; address the user by first name when available; acknowledge one relevant remembered fact when available; match the user\'s tone preference; do not expose raw analytics.',
      );

    final prompt = promptBuffer.toString();

    final clipped = prompt.length > maxChars
        ? prompt.substring(0, maxChars)
        : prompt;

    final tokens = (clipped.length / 4).ceil();
    return ChatPromptBuildResult(
      prompt: clipped,
      charCount: clipped.length,
      estimatedTokens: tokens,
    );
  }

  String _trim(String value, int maxLen) {
    if (value.length <= maxLen) return value;
    return '${value.substring(0, maxLen)}...';
  }
}
