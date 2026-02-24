class EmotionProfile {
  final String dominantEmotion;
  final String dominantEmoji;
  final Map<String, int> emotionCounts;
  final String sentimentLabel; // 'positive' | 'negative' | 'neutral'
  final double sentimentScore; // -1.0 to 1.0
  final List<String> detectedKeywords;
  final String insight;

  const EmotionProfile({
    required this.dominantEmotion,
    required this.dominantEmoji,
    required this.emotionCounts,
    required this.sentimentLabel,
    required this.sentimentScore,
    required this.detectedKeywords,
    required this.insight,
  });

  factory EmotionProfile.neutral() {
    return const EmotionProfile(
      dominantEmotion: 'neutral',
      dominantEmoji: '😐',
      emotionCounts: {},
      sentimentLabel: 'neutral',
      sentimentScore: 0.0,
      detectedKeywords: [],
      insight: 'Your entry has a calm, neutral tone.',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'dominantEmotion': dominantEmotion,
      'dominantEmoji': dominantEmoji,
      'emotionCounts': emotionCounts,
      'sentimentLabel': sentimentLabel,
      'sentimentScore': sentimentScore,
      'detectedKeywords': detectedKeywords,
      'insight': insight,
    };
  }

  factory EmotionProfile.fromMap(Map<String, dynamic> map) {
    return EmotionProfile(
      dominantEmotion: map['dominantEmotion'] ?? 'neutral',
      dominantEmoji: map['dominantEmoji'] ?? '😐',
      emotionCounts: Map<String, int>.from(map['emotionCounts'] ?? {}),
      sentimentLabel: map['sentimentLabel'] ?? 'neutral',
      sentimentScore: (map['sentimentScore'] ?? 0.0).toDouble(),
      detectedKeywords: List<String>.from(map['detectedKeywords'] ?? []),
      insight: map['insight'] ?? '',
    );
  }
}

class EmotionAnalysisService {
  static const Map<String, List<String>> _lexicon = {
    'joy': [
      'happy',
      'happiness',
      'joy',
      'joyful',
      'excited',
      'excitement',
      'ecstatic',
      'great',
      'wonderful',
      'amazing',
      'fantastic',
      'love',
      'smile',
      'smiling',
      'laugh',
      'laughing',
      'bliss',
      'blissful',
      'cheerful',
      'delighted',
      'elated',
      'enthusiastic',
      'fortunate',
      'glad',
      'grateful',
      'gratitude',
      'hopeful',
      'inspired',
      'jubilant',
      'positive',
      'proud',
      'relieved',
      'satisfied',
      'thrilled',
      'blessed',
      'content',
      'celebrate',
      'celebration',
      'fun',
      'pleasure',
      'enjoy',
      'enjoyed',
      'enjoying',
      'good day',
      'wonderful day',
      'beautiful',
      'energized',
      'motivated',
      'accomplished',
      'success',
      'achieved',
      'winning',
      'proud of',
      'looking forward',
    ],
    'sadness': [
      'sad',
      'sadness',
      'depressed',
      'depression',
      'hopeless',
      'hopelessness',
      'cry',
      'crying',
      'tears',
      'lonely',
      'loneliness',
      'alone',
      'isolated',
      'miserable',
      'unhappy',
      'grief',
      'sorrow',
      'heartbroken',
      'down',
      'blue',
      'melancholy',
      'hurt',
      'devastated',
      'empty',
      'lost',
      'broken',
      'worthless',
      'helpless',
      'numb',
      'disappointed',
      'discouraged',
      'drained',
      'gloomy',
      'exhausted',
      'tired',
      'unmotivated',
      'gave up',
      'nothing matters',
      'pointless',
      'miss',
      'missing',
      'miss you',
      'nobody cares',
      'no one cares',
      'dark thoughts',
      'giving up',
    ],
    'anxiety': [
      'anxious',
      'anxiety',
      'worried',
      'worry',
      'worrying',
      'nervous',
      'stress',
      'stressed',
      'stressful',
      'panic',
      'panicking',
      'overwhelmed',
      'tense',
      'tension',
      'uneasy',
      'restless',
      'apprehensive',
      'dread',
      'overthinking',
      'uncertain',
      'insecure',
      'unsure',
      'afraid',
      'scary',
      'terrified',
      'scared',
      'trembling',
      'shaking',
      'heart racing',
      'racing thoughts',
      'cant sleep',
      "can't sleep",
      'insomnia',
      'what if',
      'afraid of',
      'too much',
      'too many',
      'falling apart',
      'not coping',
      'losing control',
      'spiraling',
    ],
    'anger': [
      'angry',
      'anger',
      'frustrated',
      'frustration',
      'furious',
      'rage',
      'annoyed',
      'irritated',
      'mad',
      'upset',
      'bitter',
      'resentful',
      'hatred',
      'hate',
      'dislike',
      'bothered',
      'agitated',
      'hostile',
      'provoked',
      'enraged',
      'outraged',
      'infuriated',
      'sick of',
      'fed up',
      'not fair',
      'unfair',
      'why me',
      'so unfair',
      'really angry',
    ],
    'fear': [
      'afraid',
      'fear',
      'scared',
      'terrified',
      'terror',
      'horror',
      'frightened',
      'phobia',
      'nightmare',
      'danger',
      'threat',
      'unsafe',
      'vulnerable',
      'helpless',
      'powerless',
    ],
    'calm': [
      'calm',
      'peaceful',
      'relaxed',
      'serene',
      'tranquil',
      'at ease',
      'comfortable',
      'secure',
      'stable',
      'balanced',
      'centered',
      'mindful',
      'present',
      'grounded',
      'restful',
      'quiet',
      'still',
      'okay',
      'fine',
      'grateful day',
      'good mood',
      'at peace',
      'breathe',
      'breathing',
      'meditation',
      'meditated',
      'yoga',
      'healthy',
      'rested',
      'refreshed',
    ],
  };

  static const Map<String, double> _sentimentWeights = {
    'joy': 1.0,
    'calm': 0.4,
    'sadness': -0.8,
    'anxiety': -0.75,
    'anger': -0.65,
    'fear': -0.7,
  };

  static const Map<String, String> _emotionEmojis = {
    'joy': '😊',
    'sadness': '😢',
    'anxiety': '😰',
    'anger': '😠',
    'fear': '😨',
    'calm': '😌',
    'neutral': '😐',
  };

  static EmotionProfile analyze(String text) {
    if (text.trim().length < 10) return EmotionProfile.neutral();

    final lowerText = text.toLowerCase();
    final emotionCounts = <String, int>{};
    final detectedKeywords = <String>[];

    for (final entry in _lexicon.entries) {
      int count = 0;
      for (final keyword in entry.value) {
        if (lowerText.contains(keyword)) {
          count++;
          if (!detectedKeywords.contains(keyword)) {
            detectedKeywords.add(keyword);
          }
        }
      }
      if (count > 0) emotionCounts[entry.key] = count;
    }

    if (emotionCounts.isEmpty) return EmotionProfile.neutral();

    final dominant = emotionCounts.entries
        .reduce((a, b) => a.value > b.value ? a : b)
        .key;

    double sentimentScore = 0;
    double totalCount = 0;
    emotionCounts.forEach((emotion, count) {
      sentimentScore += (_sentimentWeights[emotion] ?? 0) * count;
      totalCount += count;
    });
    if (totalCount > 0) {
      sentimentScore = (sentimentScore / totalCount).clamp(-1.0, 1.0);
    }

    final sentimentLabel = sentimentScore > 0.15
        ? 'positive'
        : sentimentScore < -0.15
        ? 'negative'
        : 'neutral';

    final insight = _generateInsight(dominant, sentimentLabel);

    return EmotionProfile(
      dominantEmotion: dominant,
      dominantEmoji: _emotionEmojis[dominant] ?? '😐',
      emotionCounts: emotionCounts,
      sentimentLabel: sentimentLabel,
      sentimentScore: double.parse(sentimentScore.toStringAsFixed(3)),
      detectedKeywords: detectedKeywords.take(6).toList(),
      insight: insight,
    );
  }

  static String _generateInsight(String emotion, String sentiment) {
    switch (emotion) {
      case 'joy':
        return 'Your entry radiates positive energy! Savoring these moments helps build emotional resilience.';
      case 'sadness':
        return "It sounds like you're going through something heavy. Writing it down is a brave and healthy first step.";
      case 'anxiety':
        return "Your entry reflects some worry or uncertainty. Try grounding yourself — 5 slow breaths can shift your state.";
      case 'anger':
        return "Frustration is valid. Journaling this is a healthy outlet — it helps process and release difficult feelings.";
      case 'fear':
        return "Your entry suggests you're facing something that feels scary. Remember — you've navigated hard moments before.";
      case 'calm':
        return 'Your entry reflects a sense of calm and balance. This is a great foundation for your mental wellbeing.';
      default:
        return 'Thank you for expressing yourself. Every emotion you experience is a valid part of your journey.';
    }
  }

  static String emotionToColor(String emotion) {
    switch (emotion) {
      case 'joy':
        return '#FFB74D';
      case 'sadness':
        return '#5C6BC0';
      case 'anxiety':
        return '#EF5350';
      case 'anger':
        return '#E53935';
      case 'fear':
        return '#7E57C2';
      case 'calm':
        return '#26A69A';
      default:
        return '#78909C';
    }
  }
}
