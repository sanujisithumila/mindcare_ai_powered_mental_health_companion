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

  // Converts a display-name like "Self Motivation" → "self_motivation" (Firestore doc ID)
  static String _categoryDocId(String name) =>
      name.toLowerCase().trim().replaceAll(' ', '_');

  Future<List<VideoModel>> getVideos({String? category}) async {
    try {
      final QuerySnapshot<Map<String, dynamic>> snapshot;
      if (category == null || category == 'All') {
        // collectionGroup WITHOUT a where-clause avoids needing a
        // COLLECTION_GROUP_ASC index; we filter isActive in Dart instead.
        snapshot = await _firestore.collectionGroup('videos').get();
      } else {
        snapshot = await _firestore
            .collection('resources')
            .doc(_categoryDocId(category))
            .collection('videos')
            .get();
      }

      final videos = snapshot.docs
          .map((doc) => VideoModel.fromMap(doc.data()))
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

      return {
        'totalVideosWatched': analyticsSnapshot.docs.length,
        'totalWatchCount': totalWatched,
        'totalCompleted': totalCompleted,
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
      final docRef = _firestore
          .collection('users')
          .doc(_userId)
          .collection('favorite_videos')
          .doc(videoId);
      final doc = await docRef.get();
      if (doc.exists) {
        await docRef.delete();
      } else {
        await docRef.set({
          'videoId': videoId,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      debugPrint('Error toggling favourite: $e');
    }
  }

  Future<bool> isFavorite(String videoId) async {
    if (_userId == null) return false;
    try {
      final doc = await _firestore
          .collection('users')
          .doc(_userId)
          .collection('favorite_videos')
          .doc(videoId)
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
          .collection('users')
          .doc(_userId)
          .collection('favorite_videos')
          .get();

      final ids = favSnapshot.docs.map((d) => d.id).toList();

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
      final cutoff = DateTime.now().subtract(const Duration(days: 7));
      final snapshot = await _firestore
          .collection('users')
          .doc(_userId)
          .collection('recently_viewed')
          .where('viewedAt', isGreaterThanOrEqualTo: Timestamp.fromDate(cutoff))
          .orderBy('viewedAt', descending: true)
          .limit(limit)
          .get();

      final ids = snapshot.docs
          .map((d) => (d.data()['videoId'] as String?) ?? d.id)
          .toList();

      if (ids.isEmpty) return [];

      final allVideos = await getVideos();
      return allVideos.where((v) => ids.contains(v.id)).toList();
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

  /// Seeds the Firestore structure:
  ///   resources/{categoryId}           ← category document
  ///   resources/meditation/videos/med_v1..med_v4  ← 4 meditation videos
  ///   All other categories get an empty 'videos' subcollection
  ///   (Firestore doesn't store empty subcollections — you just won't need
  ///    to seed placeholder docs.  Add real videos later via Firebase Console.)
  Future<void> seedSampleVideos() async {
    final batch = _firestore.batch();

    // ── 1. Create 9 category documents under resources/ ──────────────────
    const categoryDefs = [
      {'id': 'meditation', 'name': 'Meditation'},
      {'id': 'therapy', 'name': 'Therapy'},
      {'id': 'breathing', 'name': 'Breathing'},
      {'id': 'sleep', 'name': 'Sleep'},
      {'id': 'focus', 'name': 'Focus'},
      {'id': 'self_motivation', 'name': 'Self Motivation'},
      {'id': 'stress', 'name': 'Stress'},
      {'id': 'wellness', 'name': 'Wellness'},
      {'id': 'music', 'name': 'Music'},
    ];

    for (final cat in categoryDefs) {
      batch.set(_firestore.collection('resources').doc(cat['id']), {
        'name': cat['name'],
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    // ── 2. Seed 4 Meditation videos under resources/meditation/videos/ ────
    const meditationVideos = [
      {
        'id': 'med_v1',
        'title': 'Guided Meditation for Inner Peace',
        'description':
            'A calming guided meditation to centre your mind and relieve daily stress.',
        'youtubeUrl': 'https://youtu.be/BUPFzR6NTic',
        'thumbnailUrl': 'https://img.youtube.com/vi/BUPFzR6NTic/hqdefault.jpg',
        'category': 'Meditation',
        'durationSeconds': 600,
        'isActive': true,
        'order': 1,
      },
      {
        'id': 'med_v2',
        'title': 'Morning Mindfulness Meditation',
        'description':
            'Start your day with clarity and calm using this morning mindfulness session.',
        'youtubeUrl': 'https://youtu.be/f2hnlarCszs',
        'thumbnailUrl': 'https://img.youtube.com/vi/f2hnlarCszs/hqdefault.jpg',
        'category': 'Meditation',
        'durationSeconds': 600,
        'isActive': true,
        'order': 2,
      },
      {
        'id': 'med_v3',
        'title': 'Deep Relaxation Meditation',
        'description':
            'A deep relaxation meditation to help you unwind and restore inner balance.',
        'youtubeUrl': 'https://youtu.be/ojTKSM7en9I',
        'thumbnailUrl': 'https://img.youtube.com/vi/ojTKSM7en9I/hqdefault.jpg',
        'category': 'Meditation',
        'durationSeconds': 480,
        'isActive': true,
        'order': 3,
      },
      {
        'id': 'med_v4',
        'title': 'Sleep Meditation for Rest',
        'description':
            'A gentle sleep meditation to help you unwind and drift into restful sleep.',
        'youtubeUrl': 'https://youtu.be/zNudft2Ioxw',
        'thumbnailUrl': 'https://img.youtube.com/vi/zNudft2Ioxw/hqdefault.jpg',
        'category': 'Meditation',
        'durationSeconds': 900,
        'isActive': true,
        'order': 4,
      },
    ];

    for (final v in meditationVideos) {
      final docRef = _firestore
          .collection('resources')
          .doc('meditation')
          .collection('videos')
          .doc(v['id'] as String);
      batch.set(docRef, {...v, 'createdAt': FieldValue.serverTimestamp()});
    }

    await batch.commit();
  }
}
