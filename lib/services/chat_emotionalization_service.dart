class ChatEmotionalizationService {
  ChatEmotionalizationService._();
  static final ChatEmotionalizationService instance =
      ChatEmotionalizationService._();

  String toneInstruction(String toneMode) {
    switch (toneMode) {
      case 'friendly':
        return 'Tone mode is Friendly. Sound warm, casual, supportive, and natural. Use the user name when it feels comfortable and helpful.';
      case 'counselor':
        return 'Tone mode is Counselor. Sound calm, reflective, structured, and validating. Use the user name naturally and keep the tone emotionally steady.';
      case 'motivational':
        return 'Tone mode is Motivational. Sound encouraging, confident, energizing, and action focused. Use the user name naturally and keep momentum high.';
      default:
        return 'Tone mode is Friendly. Sound warm, supportive, and natural.';
    }
  }

  String finalizeReplyForTone({
    required String reply,
    required String userName,
    required String toneMode,
  }) {
    var output = reply.trim();
    final safeName = userName.trim();

    if (safeName.isNotEmpty) {
      output = output
          .replaceAll(', there', ', $safeName')
          .replaceAll(' there,', ' $safeName,')
          .replaceAll(' there.', ' $safeName.')
          .replaceAll(' there?', ' $safeName?');
      output = _collapseDuplicateGreeting(output, safeName);
    }

    if (!_endsWithTerminalPunctuation(output)) {
      output = '$output. Could you share a little more?';
    }

    if (safeName.isNotEmpty && !_containsUserName(output, safeName)) {
      output = '${_toneOpening(toneMode, safeName)} $output';
    } else if (safeName.isNotEmpty && !_startsWithToneSignature(output, toneMode)) {
      output = '${_toneOpening(toneMode, safeName)} $output';
    }

    return output;
  }

  String _toneOpening(String toneMode, String userName) {
    switch (toneMode) {
      case 'friendly':
        return 'Hi $userName! I am really glad you reached out.';
      case 'counselor':
        return '$userName, I hear you and I want to take this one step at a time.';
      case 'motivational':
        return '$userName, this is a strong step forward and you can absolutely build from here.';
      default:
        return 'Hi $userName!';
    }
  }

  bool _startsWithToneSignature(String text, String toneMode) {
    final lower = text.toLowerCase();
    switch (toneMode) {
      case 'friendly':
        return lower.startsWith('hi ') || lower.startsWith('hey ');
      case 'counselor':
        return lower.startsWith('i hear you') || lower.contains('one step at a time');
      case 'motivational':
        return lower.startsWith('you can') || lower.contains('strong step forward');
      default:
        return false;
    }
  }

  bool _endsWithTerminalPunctuation(String text) {
    return RegExp(r'[.!?]$').hasMatch(text);
  }

  bool _containsUserName(String text, String userName) {
    return RegExp(
      '\\b${RegExp.escape(userName)}\\b',
      caseSensitive: false,
    ).hasMatch(text);
  }

  String _collapseDuplicateGreeting(String text, String userName) {
    final greeting = RegExp(
      '^(?:hi|hello)\\s+${RegExp.escape(userName)}\\s*,?\\s*(?:hi|hello)\\s+${RegExp.escape(userName)}\\s*,?\\s*',
      caseSensitive: false,
    );
    final collapsed = text.replaceFirst(greeting, 'Hi $userName, ');
    if (collapsed != text) return collapsed;

    final repeatedPrefix = RegExp(
      '^((?:hi|hello)\\s+${RegExp.escape(userName)}\\s*,\\s*){2,}',
      caseSensitive: false,
    );
    return text.replaceFirst(repeatedPrefix, 'Hi $userName, ');
  }
}
