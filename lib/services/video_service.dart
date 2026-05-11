import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/video_model.dart';

class VideoService {
  static final VideoService _instance = VideoService._internal();
  factory VideoService() => _instance;
  VideoService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final Map<String, int> _durationCache = <String, int>{};

  String? get _userId => _auth.currentUser?.uid;
  static String _categoryDocId(String name) =>
      name.toLowerCase().trim().replaceAll(' ', '_');

  Future<void> seedSampleVideos() async {
    try {
      final existing = await _firestore
          .collectionGroup('videos')
          .limit(1)
          .get();
      if (existing.docs.isNotEmpty) return;

      final now = DateTime.now();
      final batch = _firestore.batch();

      for (final sample in _sampleVideos) {
        final categoryKey = sample['categoryKey'] as String;
        final id = sample['id'] as String;
        final youtubeUrl = sample['youtubeUrl'] as String;
        final videoId = VideoModel.extractVideoIdFromUrl(youtubeUrl) ?? '';
        final thumb = videoId.isEmpty
            ? ''
            : 'https://img.youtube.com/vi/$videoId/hqdefault.jpg';

        final ref = _firestore
            .collection('resources')
            .doc(categoryKey)
            .collection('videos')
            .doc(id);

        batch.set(ref, {
          'id': id,
          'title': sample['title'],
          'description': sample['description'],
          'youtubeUrl': youtubeUrl,
          'thumbnailUrl': thumb,
          'category': sample['categoryLabel'],
          'durationSeconds': sample['durationSeconds'],
          'createdAt': Timestamp.fromDate(now),
          'isActive': true,
          'order': sample['order'],
          'sessionNumber': sample['sessionNumber'],
          'videoTime': sample['videoTime'],
        }, SetOptions(merge: true));
      }

      await batch.commit();
    } catch (e) {
      debugPrint('Error seeding sample videos: $e');
    }
  }

  Future<List<VideoModel>> getVideos({String? category}) async {
    try {
      final QuerySnapshot<Map<String, dynamic>> snapshot;
      if (category == null || category == 'All') {
        snapshot = await _firestore.collectionGroup('videos').get();
      } else {
        snapshot = await _firestore
            .collection('resources')
            .doc(_categoryDocId(category))
            .collection('videos')
            .get();
      }

      final videos = snapshot.docs
          .map((doc) => VideoModel.fromMap({'docId': doc.id, ...doc.data()}))
          .where((v) => v.isActive)
          .toList();

      videos.sort((a, b) {
        final byOrder = a.order.compareTo(b.order);
        if (byOrder != 0) return byOrder;
        return b.createdAt.compareTo(a.createdAt);
      });

      return videos;
    } catch (e) {
      debugPrint('Error fetching videos: $e');
      return [];
    }
  }

  Future<void> trackVideoStarted(String videoId) async {
    if (_userId == null) return;

    try {
      final docRef = _firestore
          .collection('video_analytics')
          .doc('${_userId}_$videoId');

      final doc = await docRef.get();

      if (doc.exists) {
        await docRef.update({
          'watchCount': FieldValue.increment(1),
          'lastWatched': FieldValue.serverTimestamp(),
        });
      } else {
        await docRef.set({
          'userId': _userId,
          'videoId': videoId,
          'watchCount': 1,
          'completionCount': 0,
          'lastWatched': FieldValue.serverTimestamp(),
          'totalWatchTimeSeconds': 0,
        });
      }

      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('recently_viewed')
          .doc(videoId)
          .set({
            'videoId': videoId,
            'viewedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));

      await _firestore
          .collection('resources')
          .doc('recently_used')
          .collection('videos')
          .doc('${_userId}_$videoId')
          .set({
            'userId': _userId,
            'videoId': videoId,
            'viewedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error tracking video start: $e');
    }
  }

  Future<void> trackVideoProgress({
    required String videoId,
    required int watchedSeconds,
    required int totalDurationSeconds,
  }) async {
    if (_userId == null || totalDurationSeconds <= 0) return;

    final clampedWatched = watchedSeconds.clamp(0, totalDurationSeconds);
    final progress = clampedWatched / totalDurationSeconds;

    try {
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('video_progress')
          .doc(videoId)
          .set({
            'userId': _userId,
            'videoId': videoId,
            'watchedSeconds': clampedWatched,
            'durationSeconds': totalDurationSeconds,
            'progress': progress,
            'isCompleted': progress >= 0.8,
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error tracking progress: $e');
    }
  }

  Future<void> trackVideoCompleted(String videoId, int watchTimeSeconds) async {
    if (_userId == null) return;

    try {
      final docRef = _firestore
          .collection('video_analytics')
          .doc('${_userId}_$videoId');

      await docRef.update({
        'completionCount': FieldValue.increment(1),
        'totalWatchTimeSeconds': FieldValue.increment(watchTimeSeconds),
        'lastWatched': FieldValue.serverTimestamp(),
      });

      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('video_progress')
          .doc(videoId)
          .set({
            'userId': _userId,
            'videoId': videoId,
            'isCompleted': true,
            'completedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));

      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('recently_viewed')
          .doc(videoId)
          .set({
            'videoId': videoId,
            'viewedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));

      await _firestore
          .collection('resources')
          .doc('recently_used')
          .collection('videos')
          .doc('${_userId}_$videoId')
          .set({
            'userId': _userId,
            'videoId': videoId,
            'viewedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error tracking completion: $e');
    }
  }

  Future<Map<String, dynamic>> getWatchStats() async {
    if (_userId == null) return {};

    try {
      final analyticsSnapshot = await _firestore
          .collection('video_analytics')
          .where('userId', isEqualTo: _userId)
          .get();

      int totalWatched = 0;
      int totalCompleted = 0;
      int totalWatchTime = 0;

      for (var doc in analyticsSnapshot.docs) {
        final data = doc.data();
        totalWatched += (data['watchCount'] ?? 0) as int;
        totalCompleted += (data['completionCount'] ?? 0) as int;
        totalWatchTime += (data['totalWatchTimeSeconds'] ?? 0) as int;
      }

      final inProgressSnap = await _firestore
          .collection('users')
          .doc(_userId)
          .collection('video_progress')
          .where('isCompleted', isEqualTo: false)
          .get();

      return {
        'totalVideosWatched': analyticsSnapshot.docs.length,
        'totalWatchCount': totalWatched,
        'totalCompleted': totalCompleted,
        'inProgressVideos': inProgressSnap.docs.length,
        'totalWatchTimeMinutes': (totalWatchTime / 60).round(),
        'completionRate': totalWatched > 0
            ? ((totalCompleted / totalWatched) * 100).round()
            : 0,
      };
    } catch (e) {
      debugPrint('Error getting watch stats: $e');
      return {};
    }
  }

  Future<List<String>> getWatchedVideos() async {
    if (_userId == null) return [];

    try {
      final snapshot = await _firestore
          .collection('video_analytics')
          .where('userId', isEqualTo: _userId)
          .get();

      return snapshot.docs.map((doc) {
        // doc id is '{userId}_{videoId}'; strip the prefix
        final raw = doc.id;
        final prefix = '${_userId}_';
        return raw.startsWith(prefix) ? raw.substring(prefix.length) : raw;
      }).toList();
    } catch (e) {
      debugPrint('Error getting watched videos: $e');
      return [];
    }
  }

  Future<List<String>> getCompletedVideoIds() async {
    if (_userId == null) return [];

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(_userId)
          .collection('video_progress')
          .where('isCompleted', isEqualTo: true)
          .get();

      return snapshot.docs.map((doc) => doc.id).toList();
    } catch (e) {
      debugPrint('Error getting completed videos: $e');
      return [];
    }
  }

  Future<void> refreshMissingVideoMetadata() async {
    try {
      final videos = await _firestore.collectionGroup('videos').get();
      for (final doc in videos.docs) {
        final data = doc.data();
        final url = (data['youtubeUrl'] as String?) ?? '';
        if (url.isEmpty) continue;

        final videoId = VideoModel.extractVideoIdFromUrl(url);
        if (videoId == null || videoId.isEmpty) continue;

        final currentThumb = (data['thumbnailUrl'] as String?) ?? '';
        final currentDuration = (data['durationSeconds'] as num?)?.toInt() ?? 0;

        final updated = <String, dynamic>{};
        if (currentThumb.isEmpty) {
          updated['thumbnailUrl'] =
              'https://img.youtube.com/vi/$videoId/hqdefault.jpg';
        }
        if (currentDuration <= 0) {
          final fetchedDuration = await _fetchYoutubeDurationSeconds(videoId);
          if (fetchedDuration > 0) {
            updated['durationSeconds'] = fetchedDuration;
          }
        }

        if (updated.isNotEmpty) {
          await doc.reference.update(updated);
        }
      }
    } catch (e) {
      debugPrint('Error refreshing video metadata: $e');
    }
  }

  Future<int> _fetchYoutubeDurationSeconds(String videoId) async {
    final cached = _durationCache[videoId];
    if (cached != null) return cached;

    try {
      final uri = Uri.parse(
        'https://noembed.com/embed?url=https://www.youtube.com/watch?v=$videoId',
      );
      final response = await http.get(uri);
      if (response.statusCode != 200 || response.body.isEmpty) return 0;

      final parsed = jsonDecode(response.body) as Map<String, dynamic>;
      final duration = (parsed['duration'] as num?)?.toInt() ?? 0;
      if (duration > 0) {
        _durationCache[videoId] = duration;
      }
      return duration;
    } catch (_) {
      return 0;
    }
  }

  Future<bool> isVideoCompleted(String videoId) async {
    if (_userId == null) return false;

    try {
      final doc = await _firestore
          .collection('users')
          .doc(_userId)
          .collection('video_progress')
          .doc(videoId)
          .get();

      if (!doc.exists) return false;
      final data = doc.data() ?? <String, dynamic>{};
      return data['isCompleted'] == true;
    } catch (e) {
      return false;
    }
  }

  static int resolveSessionOrder(VideoModel video) {
    if (video.sessionNumber > 0) return video.sessionNumber;
    if (video.order > 0) return video.order;
    return extractSessionNumber(video.title) ?? 9999;
  }

  @visibleForTesting
  static bool isSessionUnlocked({
    required int sessionOrder,
    required Set<int> completedSessionOrders,
  }) {
    if (sessionOrder <= 1) return true;
    return completedSessionOrders.contains(sessionOrder - 1);
  }

  @visibleForTesting
  static double completionPercentage({
    required int watchedSeconds,
    required int totalDurationSeconds,
  }) {
    if (totalDurationSeconds <= 0) return 0.0;
    final clamped = watchedSeconds.clamp(0, totalDurationSeconds);
    return (clamped / totalDurationSeconds) * 100;
  }

  static int? extractSessionNumber(String title) {
    final m = RegExp(
      r'(?:session|part|episode|ep)\s*[-:#]?\s*(\d+)',
      caseSensitive: false,
    ).firstMatch(title);
    if (m == null) return null;
    return int.tryParse(m.group(1) ?? '');
  }

  Future<List<VideoModel>> getSuggestedVideos() async {
    if (_userId == null) return [];

    try {
      final watchedIds = await getWatchedVideos();
      final allVideos = await getVideos();

      return allVideos
          .where((video) => !watchedIds.contains(video.id))
          .take(5)
          .toList();
    } catch (e) {
      debugPrint('Error getting suggestions: $e');
      return [];
    }
  }

  // ── FAVOURITES ──────────────────────────────────────────────────────────────

  Future<void> toggleFavorite(String videoId) async {
    if (_userId == null) return;
    try {
      final userRef = _firestore
          .collection('users')
          .doc(_userId)
          .collection('favorite_videos')
          .doc(videoId);
      final resourceRef = _firestore
          .collection('resources')
          .doc('video_favourites')
          .collection('videos')
          .doc('${_userId}_$videoId');

      final doc = await userRef.get();
      if (doc.exists) {
        await userRef.delete();
        await resourceRef.delete();
      } else {
        final payload = {
          'videoId': videoId,
          'userId': _userId,
          'createdAt': FieldValue.serverTimestamp(),
        };
        await userRef.set(payload);
        await resourceRef.set(payload);
      }
    } catch (e) {
      debugPrint('Error toggling favourite: $e');
    }
  }

  Future<bool> isFavorite(String videoId) async {
    if (_userId == null) return false;
    try {
      final doc = await _firestore
          .collection('resources')
          .doc('video_favourites')
          .collection('videos')
          .doc('${_userId}_$videoId')
          .get();
      return doc.exists;
    } catch (e) {
      return false;
    }
  }

  Future<List<VideoModel>> getFavoriteVideos() async {
    if (_userId == null) return [];
    try {
      final favSnapshot = await _firestore
          .collection('resources')
          .doc('video_favourites')
          .collection('videos')
          .where('userId', isEqualTo: _userId)
          .get();

      final ids = favSnapshot.docs
          .map((d) => (d.data()['videoId'] as String?) ?? '')
          .where((id) => id.isNotEmpty)
          .toList();

      if (ids.isEmpty) return [];

      final allVideos = await getVideos();
      return allVideos.where((v) => ids.contains(v.id)).toList();
    } catch (e) {
      debugPrint('Error getting favourites: $e');
      return [];
    }
  }

  // ── RECENTLY WATCHED ────────────────────────────────────────────────────────

  Future<List<VideoModel>> getRecentlyWatchedVideos({int limit = 10}) async {
    if (_userId == null) return [];
    try {
      final snapshot = await _firestore
          .collection('resources')
          .doc('recently_used')
          .collection('videos')
          .where('userId', isEqualTo: _userId)
          .get();

      final sortedDocs = [...snapshot.docs]
        ..sort((a, b) {
          final aTs = a.data()['viewedAt'] as Timestamp?;
          final bTs = b.data()['viewedAt'] as Timestamp?;
          return (bTs?.toDate() ?? DateTime.fromMillisecondsSinceEpoch(0))
              .compareTo(
                aTs?.toDate() ?? DateTime.fromMillisecondsSinceEpoch(0),
              );
        });

      final ids = sortedDocs
          .take(limit)
          .map((d) => (d.data()['videoId'] as String?) ?? d.id)
          .toList();

      if (ids.isEmpty) return [];

      final allVideos = await getVideos();
      final map = {for (final v in allVideos) v.id: v};
      return ids.map((id) => map[id]).whereType<VideoModel>().toList();
    } catch (e) {
      debugPrint('Error getting recently watched: $e');
      return [];
    }
  }

  // ── VIDEO COUNT PER CATEGORY ─────────────────────────────────────────────────

  Future<Map<String, int>> getVideosCountByCategory() async {
    try {
      const categoryIds = [
        'meditation',
        'therapy',
        'breathing',
        'sleep',
        'focus',
        'self_motivation',
        'stress',
        'wellness',
        'music',
      ];

      final Map<String, int> counts = {};
      for (final id in categoryIds) {
        final snap = await _firestore
            .collection('resources')
            .doc(id)
            .collection('videos')
            .where('isActive', isEqualTo: true)
            .get();
        counts[id] = snap.docs.length;
      }
      return counts;
    } catch (e) {
      debugPrint('Error getting category counts: $e');
      return {};
    }
  }

  Future<bool> hasVideos() async {
    try {
      final snap = await _firestore.collectionGroup('videos').limit(1).get();
      return snap.docs.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  static const List<Map<String, Object>> _sampleVideos = [
    {
      'id': 'meditation_session_1',
      'categoryKey': 'meditation',
      'categoryLabel': 'Meditation',
      'title': 'Gentle Meditation for Calm',
      'description': 'A short calming meditation for emotional reset.',
      'youtubeUrl': 'https://www.youtube.com/watch?v=inpok4MKVLM',
      'durationSeconds': 310,
      'order': 1,
      'sessionNumber': 1,
      'videoTime': '5 min',
    },
    {
      'id': 'therapy_session_1',
      'categoryKey': 'therapy',
      'categoryLabel': 'Therapy',
      'title': 'CBT Basics for Tough Thoughts',
      'description': 'Learn a simple CBT reframing structure.',
      'youtubeUrl': 'https://www.youtube.com/watch?v=1vx8iUvfyCY',
      'durationSeconds': 420,
      'order': 1,
      'sessionNumber': 1,
      'videoTime': '7 min',
    },
    {
      'id': 'breathing_session_1',
      'categoryKey': 'breathing',
      'categoryLabel': 'Breathing',
      'title': 'Box Breathing for Anxiety',
      'description': 'Guided box breathing to reduce panic intensity.',
      'youtubeUrl': 'https://www.youtube.com/watch?v=tEmt1Znux58',
      'durationSeconds': 360,
      'order': 1,
      'sessionNumber': 1,
      'videoTime': '6 min',
    },
    {
      'id': 'sleep_session_1',
      'categoryKey': 'sleep',
      'categoryLabel': 'Sleep',
      'title': 'Night Wind-Down Routine',
      'description': 'Simple sleep hygiene and night reset steps.',
      'youtubeUrl': 'https://www.youtube.com/watch?v=aEqlQvczMJQ',
      'durationSeconds': 480,
      'order': 1,
      'sessionNumber': 1,
      'videoTime': '8 min',
    },
    {
      'id': 'focus_session_1',
      'categoryKey': 'focus',
      'categoryLabel': 'Focus',
      'title': 'Focus Reset in 5 Minutes',
      'description': 'Short routine to reduce distraction and regain focus.',
      'youtubeUrl': 'https://www.youtube.com/watch?v=WPni755-Krg',
      'durationSeconds': 300,
      'order': 1,
      'sessionNumber': 1,
      'videoTime': '5 min',
    },
    {
      'id': 'self_motivation_session_1',
      'categoryKey': 'self_motivation',
      'categoryLabel': 'Self Motivation',
      'title': 'Tiny Steps to Build Momentum',
      'description': 'Motivation grows after action. Start with tiny steps.',
      'youtubeUrl': 'https://www.youtube.com/watch?v=mgmVOuLgFB0',
      'durationSeconds': 390,
      'order': 1,
      'sessionNumber': 1,
      'videoTime': '6.5 min',
    },
    {
      'id': 'stress_session_1',
      'categoryKey': 'stress',
      'categoryLabel': 'Stress',
      'title': 'Stress Reset During Busy Days',
      'description': 'Quick stress reset for work and study pressure.',
      'youtubeUrl': 'https://www.youtube.com/watch?v=hnpQrMqDoqE',
      'durationSeconds': 360,
      'order': 1,
      'sessionNumber': 1,
      'videoTime': '6 min',
    },
    {
      'id': 'wellness_session_1',
      'categoryKey': 'wellness',
      'categoryLabel': 'Wellness',
      'title': 'Daily Emotional Wellness Habits',
      'description': 'Build a gentle wellness routine you can sustain.',
      'youtubeUrl': 'https://www.youtube.com/watch?v=ZToicYcHIOU',
      'durationSeconds': 420,
      'order': 1,
      'sessionNumber': 1,
      'videoTime': '7 min',
    },
    {
      'id': 'music_session_1',
      'categoryKey': 'music',
      'categoryLabel': 'Music',
      'title': 'Soothing Music for Breathing',
      'description': 'Use calming sound with paced breathing.',
      'youtubeUrl': 'https://www.youtube.com/watch?v=lFcSrYw-ARY',
      'durationSeconds': 600,
      'order': 1,
      'sessionNumber': 1,
      'videoTime': '10 min',
    },
  ];
}
