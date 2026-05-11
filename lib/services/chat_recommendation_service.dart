import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:mindcare_ai_powered_mental_health_companion/models/video_model.dart';

/// Fetches and ranks recommendations (counselors, resources, meditation videos)
/// Based on user's mood, stress, anxiety, and journal themes
class ChatRecommendationService {
  ChatRecommendationService._();
  static final ChatRecommendationService instance =
      ChatRecommendationService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _uid => _auth.currentUser?.uid ?? 'anonymous';

  /// Get 2-3 recommended counselors based on user's primary concern
  Future<List<Map<String, dynamic>>> getRecommendedCounselors(
    Map<String, dynamic> userContext,
  ) async {
    final concern = _identifyPrimaryConcern(userContext);

    QuerySnapshot<Map<String, dynamic>> snap;
    try {
      snap = await _firestore.collection('counselors').limit(6).get();
      if (snap.docs.isEmpty) {
        snap = await _firestore.collection('counsellors').limit(6).get();
      }
    } catch (_) {
      return [];
    }

    final all = snap.docs.map((d) => {'id': d.id, ...d.data()}).toList();
    all.sort((a, b) {
      final sa = ((a['specialization'] ?? a['specialisation'] ?? '') as String)
          .toLowerCase();
      final sb = ((b['specialization'] ?? b['specialisation'] ?? '') as String)
          .toLowerCase();
      final ma = sa.contains(concern) ? 1 : 0;
      final mb = sb.contains(concern) ? 1 : 0;
      return mb.compareTo(ma);
    });

    return all.take(2).toList(); // Return only 2 to reduce verbosity
  }

  /// Get 2-3 recommended resources/meditation videos based on emotional state
  /// Fetches from 'resources' collection instead of collectionGroup
  Future<List<Map<String, dynamic>>> getRecommendedResources(
    Map<String, dynamic> userContext,
  ) async {
    try {
      final stressLevel = (userContext['stressLevel'] as String? ?? 'moderate')
          .toLowerCase();
      final anxietyLevel =
          (userContext['anxietyLevel'] as String? ?? 'moderate').toLowerCase();
      final lonelinessLevel =
          (userContext['lonelinessLevel'] as String? ?? 'moderate')
              .toLowerCase();
      final journalSentiment =
          (userContext['journalSentiment'] as String? ?? 'neutral')
              .toLowerCase();

      var mood = '';
      var emotionalState = '';
      if (_uid != 'anonymous') {
        final userDoc = await _firestore.collection('users').doc(_uid).get();
        final userData = userDoc.data() ?? const <String, dynamic>{};
        mood = (userData['currentMood'] as String? ?? '').toLowerCase();
        emotionalState = (userData['emotionalState'] as String? ?? '')
            .toLowerCase();
      }

      final signals = <String>{};
      if (stressLevel == 'high' || anxietyLevel == 'high') {
        signals.addAll(const [
          'calm',
          'breathing',
          'grounding',
          'anxiety relief',
        ]);
      }
      if (lonelinessLevel == 'high') {
        signals.addAll(const ['connection', 'self-compassion', 'community']);
      }
      if (journalSentiment == 'negative') {
        signals.addAll(const ['soothing', 'gentle', 'meditation', 'peaceful']);
      }
      if (mood.contains('sad') || emotionalState.contains('sad')) {
        signals.addAll(const ['uplifting', 'meditation music', 'healing']);
      }

        final rootResourcesSnap = await _firestore
          .collection('resources')
          .limit(30)
          .get();
        final rootItems = rootResourcesSnap.docs
          .map((d) => {'id': d.id, ...d.data()})
          .toList();

        final videosSnap = await _firestore
          .collectionGroup('videos')
          .limit(30)
          .get();
        final videoItems = videosSnap.docs
          .map((d) => {'id': d.id, ...d.data()})
          .toList();

        final items = <Map<String, dynamic>>[
        ...rootItems,
        ...videoItems,
        ];

        if (items.isEmpty) {
        return [];
      }

      int scoreResource(Map<String, dynamic> item) {
        final title = ((item['title'] ?? '') as String).toLowerCase();
        final description = ((item['description'] ?? '') as String)
            .toLowerCase();
        final category = ((item['category'] ?? '') as String).toLowerCase();
        final type = ((item['type'] ?? '') as String).toLowerCase();
        final tags = List<String>.from(
          item['tags'] as List? ?? const [],
        ).map((e) => e.toLowerCase()).toList();

        var value = 0;

        // Prioritize meditation and breathing content
        if (title.contains('breathing') || category.contains('breathing')) {
          value += 5;
        }
        if (title.contains('meditation') || category.contains('meditation')) {
          value += 5;
        }
        if (type == 'audio' || type == 'music' || title.contains('music')) {
          value += 3;
        }
        if (category == 'exercise' || category == 'workout') {
          value += 2;
        }

        // Match user signals
        for (final signal in signals) {
          if (signal.isNotEmpty &&
              (title.contains(signal) ||
                  description.contains(signal) ||
                  category.contains(signal) ||
                  tags.any((t) => t.contains(signal)))) {
            value += 2;
          }
        }

        // Boost for positive sentiment content
        if (journalSentiment == 'negative' &&
            (title.contains('calm') ||
                title.contains('relief') ||
                category.contains('relaxation'))) {
          value += 2;
        }

        return value;
      }

      final playableItems = items
          .map(_normalizeResourcePayload)
          .where((item) =>
              ((item['youtubeUrl'] ?? '').toString().trim().isNotEmpty) ||
              ((item['videoId'] ?? '').toString().trim().isNotEmpty))
          .toList();

      final scoredPlayableItems = playableItems.toList()
        ..sort((a, b) => scoreResource(b).compareTo(scoreResource(a)));

      if (scoredPlayableItems.isNotEmpty) {
        return scoredPlayableItems.take(2).toList();
      }

      // Last fallback: normalize root docs again and synthesize a usable URL
      final synthetic = rootItems
          .map(_normalizeResourcePayload)
          .where((item) =>
              ((item['youtubeUrl'] ?? '').toString().trim().isNotEmpty) ||
              ((item['videoId'] ?? '').toString().trim().isNotEmpty))
          .take(2)
          .toList();

      return synthetic;
    } catch (e) {
      debugPrint('Recommendation fetch error: $e');
      return [];
    }
  }

  Map<String, dynamic> _normalizeResourcePayload(Map<String, dynamic> item) {
    final nested = item['resource'];
    final source = nested is Map
        ? <String, dynamic>{...item, ...Map<String, dynamic>.from(nested)}
        : item;

    String url = (source['youtubeUrl'] ??
            source['youtube_url'] ??
            source['youtubeURL'] ??
            source['videoUrl'] ??
            source['video_url'] ??
            source['videoLink'] ??
            source['video_link'] ??
            source['url'] ??
            source['link'] ??
            '')
        .toString()
        .trim();

    String videoId = (source['videoId'] ??
            source['video_id'] ??
            source['youtubeId'] ??
            source['youtube_id'] ??
            '')
        .toString()
        .trim();

    if (videoId.isEmpty && url.isNotEmpty) {
      videoId = VideoModel.extractVideoIdFromUrl(url) ?? '';
    }

    if (url.isEmpty && videoId.isNotEmpty) {
      url = 'https://www.youtube.com/watch?v=$videoId';
    }

    return {
      ...source,
      'youtubeUrl': url,
      'videoId': videoId,
    };
  }

  String _identifyPrimaryConcern(Map<String, dynamic> userContext) {
    final stressLevel = (userContext['stressLevel'] as String? ?? 'moderate')
        .toLowerCase();
    final anxietyLevel = (userContext['anxietyLevel'] as String? ?? 'moderate')
        .toLowerCase();
    final lonelinessLevel =
        (userContext['lonelinessLevel'] as String? ?? 'moderate').toLowerCase();

    if (stressLevel == 'high') return 'stress';
    if (anxietyLevel == 'high') return 'anxiety';
    if (lonelinessLevel == 'high') return 'loneliness';
    return 'general';
  }
}
