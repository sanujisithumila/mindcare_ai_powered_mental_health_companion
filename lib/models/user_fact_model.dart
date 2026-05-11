class UserFact {
  final String id;
  final String userId;
  final String
  factCategory; // 'preference', 'schedule', 'concern', 'goal', 'dislike', 'like'
  final String factContent; // The extracted fact
  final String source; // Where it came from (e.g., 'chat_message_123')
  final DateTime extractedAt;
  final int confidenceScore; // 0-100, higher = more confident extraction

  UserFact({
    required this.id,
    required this.userId,
    required this.factCategory,
    required this.factContent,
    required this.source,
    required this.extractedAt,
    this.confidenceScore = 75,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'factCategory': factCategory,
      'factContent': factContent,
      'source': source,
      'extractedAt': extractedAt,
      'confidenceScore': confidenceScore,
    };
  }

  factory UserFact.fromMap(Map<String, dynamic> map) {
    return UserFact(
      id: map['id'] as String,
      userId: map['userId'] as String,
      factCategory: map['factCategory'] as String,
      factContent: map['factContent'] as String,
      source: map['source'] as String,
      extractedAt: (map['extractedAt'] as DateTime?) ?? DateTime.now(),
      confidenceScore: map['confidenceScore'] as int? ?? 75,
    );
  }
}
