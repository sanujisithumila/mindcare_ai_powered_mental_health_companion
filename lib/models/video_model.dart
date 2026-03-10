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

  /// Position within the category playlist (1-based). Controls unlock ordering.
  final int order;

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
    this.order = 1,
  });

  String get videoId {
    try {
      return extractVideoIdFromUrl(youtubeUrl) ?? '';
    } catch (_) {
      return '';
    }
  }

  String get resolvedThumbnailUrl {
    if (thumbnailUrl.isNotEmpty) return thumbnailUrl;
    final id = videoId;
    if (id.isEmpty) return '';
    return 'https://img.youtube.com/vi/$id/hqdefault.jpg';
  }

  String get formattedDuration {
    final total = durationSeconds;
    if (total <= 0) return '0:00';
    final hours = total ~/ 3600;
    final mins = (total % 3600) ~/ 60;
    final secs = total % 60;
    if (hours > 0) {
      return '${hours.toString()}:${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    }
    return '${mins.toString()}:${secs.toString().padLeft(2, '0')}';
  }

  static String? extractVideoIdFromUrl(String url) {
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

    return null;
  }

  VideoModel copyWith({
    String? thumbnailUrl,
    int? durationSeconds,
    DateTime? createdAt,
  }) {
    return VideoModel(
      id: id,
      title: title,
      description: description,
      youtubeUrl: youtubeUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      category: category,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive,
      order: order,
    );
  }

  factory VideoModel.fromMap(Map<String, dynamic> map) {
    return VideoModel(
      id: map['id'] ?? '',
      title: map['title'] ?? 'Untitled',
      description: map['description'] ?? '',
      youtubeUrl: map['youtubeUrl'] ?? '',
      thumbnailUrl: map['thumbnailUrl'] ?? '',
      category: map['category'] ?? 'General',
      durationSeconds: map['durationSeconds'] ?? 0,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isActive: map['isActive'] ?? true,
      order: map['order'] ?? 1,
    );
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
      'order': order,
    };
  }
}
