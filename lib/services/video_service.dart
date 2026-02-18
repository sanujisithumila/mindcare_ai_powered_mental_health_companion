import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/video_model.dart';

class VideoService {
  static final VideoService _instance = VideoService._internal();
  factory VideoService() => _instance;
  VideoService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get _userId => _auth.currentUser?.uid;

  Future<List<VideoModel>> getVideos({String? category}) async {
    try {
      Query query = _firestore
          .collection('resources')
          .where('isActive', isEqualTo: true);

      if (category != null && category != 'All') {
        query = query.where('category', isEqualTo: category);
      }

      final snapshot = await query.get();

      final videos = snapshot.docs
          .map((doc) => VideoModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();

      videos.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return videos;
    } catch (e) {
      print('Error fetching videos: $e');
      return [];
    }
  }

  Future<void> trackVideoStarted(String videoId) async {
    if (_userId == null) return;

    try {
      final docRef = _firestore
          .collection('users')
          .doc(_userId)
          .collection('video_analytics')
          .doc(videoId);

      final doc = await docRef.get();

      if (doc.exists) {
        await docRef.update({
          'watchCount': FieldValue.increment(1),
          'lastWatched': FieldValue.serverTimestamp(),
        });
      } else {
        await docRef.set({
          'videoId': videoId,
          'watchCount': 1,
          'completionCount': 0,
          'lastWatched': FieldValue.serverTimestamp(),
          'totalWatchTimeSeconds': 0,
        });
      }

      print('✅ Video started tracked: $videoId');
    } catch (e) {
      print('Error tracking video start: $e');
    }
  }

  Future<void> trackVideoCompleted(String videoId, int watchTimeSeconds) async {
    if (_userId == null) return;

    try {
      final docRef = _firestore
          .collection('users')
          .doc(_userId)
          .collection('video_analytics')
          .doc(videoId);

      await docRef.update({
        'completionCount': FieldValue.increment(1),
        'totalWatchTimeSeconds': FieldValue.increment(watchTimeSeconds),
        'lastWatched': FieldValue.serverTimestamp(),
      });

      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('completed_videos')
          .doc(videoId)
          .set({
            'videoId': videoId,
            'completedAt': FieldValue.serverTimestamp(),
          });

      print('✅ Video completed tracked: $videoId (${watchTimeSeconds}s)');
    } catch (e) {
      print('Error tracking completion: $e');
    }
  }

  Future<Map<String, dynamic>> getWatchStats() async {
    if (_userId == null) return {};

    try {
      final analyticsSnapshot = await _firestore
          .collection('users')
          .doc(_userId)
          .collection('video_analytics')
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
      print('Error getting watch stats: $e');
      return {};
    }
  }

  Future<List<String>> getWatchedVideos() async {
    if (_userId == null) return [];

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(_userId)
          .collection('video_analytics')
          .get();

      return snapshot.docs.map((doc) => doc.id).toList();
    } catch (e) {
      print('Error getting watched videos: $e');
      return [];
    }
  }

  Future<bool> isVideoCompleted(String videoId) async {
    if (_userId == null) return false;

    try {
      final doc = await _firestore
          .collection('users')
          .doc(_userId)
          .collection('completed_videos')
          .doc(videoId)
          .get();

      return doc.exists;
    } catch (e) {
      return false;
    }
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
      print('Error getting suggestions: $e');
      return [];
    }
  }

  Future<void> seedSampleVideos() async {
    try {
      final sampleVideos = [
        {
          'id': 'video1',
          'title': '5 Minute Meditation',
          'description': 'Quick guided meditation for stress relief',
          'youtubeUrl': 'https://www.youtube.com/watch?v=ssss7V1_eyA',
          'thumbnailUrl':
              'https://img.youtube.com/vi/ssss7V1_eyA/hqdefault.jpg',
          'category': 'Meditation',
          'durationSeconds': 300,
          'isActive': true,
          'createdAt': FieldValue.serverTimestamp(),
        },
        {
          'id': 'video2',
          'title': '10 Minute Meditation for Anxiety',
          'description': 'Calm your mind and reduce anxiety',
          'youtubeUrl': 'https://www.youtube.com/watch?v=O-6f5wQXSu8',
          'thumbnailUrl':
              'https://img.youtube.com/vi/O-6f5wQXSu8/hqdefault.jpg',
          'category': 'Meditation',
          'durationSeconds': 600,
          'isActive': true,
          'createdAt': FieldValue.serverTimestamp(),
        },
        {
          'id': 'video3',
          'title': 'Sleep Meditation',
          'description': 'Fall asleep fast with guided meditation',
          'youtubeUrl': 'https://www.youtube.com/watch?v=1ZYbU82GVz4',
          'thumbnailUrl':
              'https://img.youtube.com/vi/1ZYbU82GVz4/hqdefault.jpg',
          'category': 'Sleep',
          'durationSeconds': 1200,
          'isActive': true,
          'createdAt': FieldValue.serverTimestamp(),
        },
        {
          'id': 'video4',
          'title': 'Stress Relief Guided Meditation',
          'description': 'Release stress and tension from your body',
          'youtubeUrl': 'https://www.youtube.com/watch?v=92i5m3tV5XY',
          'thumbnailUrl':
              'https://img.youtube.com/vi/92i5m3tV5XY/hqdefault.jpg',
          'category': 'Stress',
          'durationSeconds': 600,
          'isActive': true,
          'createdAt': FieldValue.serverTimestamp(),
        },
        {
          'id': 'video5',
          'title': 'Deep Breathing Exercise',
          'description': '5 minute breathing exercise for relaxation',
          'youtubeUrl': 'https://www.youtube.com/watch?v=DbDoBzGY3vo',
          'thumbnailUrl':
              'https://img.youtube.com/vi/DbDoBzGY3vo/hqdefault.jpg',
          'category': 'Breathing',
          'durationSeconds': 300,
          'isActive': true,
          'createdAt': FieldValue.serverTimestamp(),
        },
        {
          'id': 'video6',
          'title': 'Focus and Concentration',
          'description': 'Improve focus with mindfulness meditation',
          'youtubeUrl': 'https://www.youtube.com/watch?v=6p_yaNFSYao',
          'thumbnailUrl':
              'https://img.youtube.com/vi/6p_yaNFSYao/hqdefault.jpg',
          'category': 'Focus',
          'durationSeconds': 600,
          'isActive': true,
          'createdAt': FieldValue.serverTimestamp(),
        },
        {
          'id': 'video7',
          'title': 'Morning Meditation',
          'description': 'Start your day with positive energy',
          'youtubeUrl': 'https://www.youtube.com/watch?v=ZToicYcHIOU',
          'thumbnailUrl':
              'https://img.youtube.com/vi/ZToicYcHIOU/hqdefault.jpg',
          'category': 'Meditation',
          'durationSeconds': 600,
          'isActive': true,
          'createdAt': FieldValue.serverTimestamp(),
        },
        {
          'id': 'video8',
          'title': 'Calming Sleep Music',
          'description': 'Peaceful music for deep sleep',
          'youtubeUrl': 'https://www.youtube.com/watch?v=lFcSrYw-ARY',
          'thumbnailUrl':
              'https://img.youtube.com/vi/lFcSrYw-ARY/hqdefault.jpg',
          'category': 'Sleep',
          'durationSeconds': 1800,
          'isActive': true,
          'createdAt': FieldValue.serverTimestamp(),
        },
      ];

      final batch = _firestore.batch();

      for (var video in sampleVideos) {
        final docRef = _firestore
            .collection('resources')
            .doc(video['id'] as String);
        batch.set(docRef, video);
      }

      await batch.commit();
      print('✅ Successfully seeded ${sampleVideos.length} videos!');
    } catch (e) {
      print('❌ Error seeding videos: $e');
      rethrow;
    }
  }

  Future<bool> hasVideos() async {
    try {
      final snapshot = await _firestore.collection('resources').limit(1).get();
      return snapshot.docs.isNotEmpty;
    } catch (e) {
      print('Error checking videos: $e');
      return false;
    }
  }

  Future<void> clearAllVideos() async {
    try {
      final snapshot = await _firestore.collection('resources').get();
      final batch = _firestore.batch();

      for (var doc in snapshot.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
      print('✅ Successfully cleared all videos!');
    } catch (e) {
      print('❌ Error clearing videos: $e');
      rethrow;
    }
  }

  Future<void> refreshVideos() async {
    try {
      await clearAllVideos();
      await seedSampleVideos();
      print('✅ Videos refreshed successfully!');
    } catch (e) {
      print('❌ Error refreshing videos: $e');
      rethrow;
    }
  }
}
