import 'package:cloud_firestore/cloud_firestore.dart';

class VideoModel {
  final String id;
  final String title;
  final String description;
  final String youtubeUrl;
  final String thumbnailUrl;
  final String category;
  final int durationSeconds;
  final DateTime createdAt;
  final bool isActive;

  VideoModel({
    required this.id,
    required this.title,
    required this.description,
    required this.youtubeUrl,
    required this.thumbnailUrl,
    required this.category,
    required this.durationSeconds,
    required this.createdAt,
    this.isActive = true,
  });

  String get videoId {
    try {
      final id = _extractVideoId(youtubeUrl);
      if (id == null || id.isEmpty) {
        print('Failed to extract video ID from: $youtubeUrl');
      }
      return id ?? '';
    } catch (e) {
      print('Error extracting video ID: $e');
      return '';
    }
  }

  static String? _extractVideoId(String url) {
    if (url.isEmpty) return null;

    if (RegExp(r'^[a-zA-Z0-9_-]{11}$').hasMatch(url)) {
      return url;
    }

    final regExps = [
      RegExp(r'youtube\.com/watch\?v=([a-zA-Z0-9_-]{11})'),
      RegExp(r'youtu\.be/([a-zA-Z0-9_-]{11})'),
      RegExp(r'youtube\.com/embed/([a-zA-Z0-9_-]{11})'),
      RegExp(r'youtube\.com/v/([a-zA-Z0-9_-]{11})'),
      RegExp(r'[?&]v=([a-zA-Z0-9_-]{11})'), // Generic query parameter
    ];

    for (final regExp in regExps) {
      final match = regExp.firstMatch(url);
      if (match != null && match.groupCount >= 1) {
        final videoId = match.group(1);
        if (videoId != null && videoId.length == 11) {
          return videoId;
        }
      }
    }

    print('Could not extract video ID from URL: $url');
    return null;
  }

  factory VideoModel.fromMap(Map<String, dynamic> map) {
    print('🔍 VideoModel.fromMap called with: $map');

    final model = VideoModel(
      id: map['id'] ?? '',
      title: map['title'] ?? 'Untitled',
      description: map['description'] ?? '',
      youtubeUrl: map['youtubeUrl'] ?? '',
      thumbnailUrl: map['thumbnailUrl'] ?? '',
      category: map['category'] ?? 'General',
      durationSeconds: map['durationSeconds'] ?? 0,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isActive: map['isActive'] ?? true,
    );

    print('✅ Created VideoModel: ${model.title}');
    return model;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'youtubeUrl': youtubeUrl,
      'thumbnailUrl': thumbnailUrl,
      'category': category,
      'durationSeconds': durationSeconds,
      'createdAt': Timestamp.fromDate(createdAt),
      'isActive': isActive,
    };
  }
}
