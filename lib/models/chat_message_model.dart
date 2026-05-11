import 'package:mindcare_ai_powered_mental_health_companion/services/emotion_analysis_service.dart';

class ChatMessage {
  final String role;
  final String text;
  final DateTime timestamp;
  final String? messageId;
  final EmotionProfile? userEmotion;
  final int? classifiedStressLevel;
  final bool isCrisisResponse;

  const ChatMessage({
    required this.role,
    required this.text,
    required this.timestamp,
    this.messageId,
    this.userEmotion,
    this.classifiedStressLevel,
    this.isCrisisResponse = false,
  });

  bool get isUser => role == 'user';

  Map<String, dynamic> toMap() => {
    'role': role,
    'text': text,
    'timestamp': timestamp.millisecondsSinceEpoch,
    'messageId': messageId,
    'userEmotion': userEmotion?.toMap(),
    'classifiedStressLevel': classifiedStressLevel,
    'isCrisisResponse': isCrisisResponse,
  };

  factory ChatMessage.fromMap(Map<String, dynamic> m) {
    return ChatMessage(
      role: m['role'] ?? 'user',
      text: m['text'] ?? '',
      timestamp: DateTime.fromMillisecondsSinceEpoch(
        (m['timestamp'] ?? 0) as int,
      ),
      messageId: m['messageId'] as String?,
      userEmotion: m['userEmotion'] != null
          ? EmotionProfile.fromMap(
              Map<String, dynamic>.from(m['userEmotion'] as Map),
            )
          : null,
      classifiedStressLevel: m['classifiedStressLevel'] != null
          ? (m['classifiedStressLevel'] as num).toInt()
          : null,
      isCrisisResponse: m['isCrisisResponse'] as bool? ?? false,
    );
  }
}
