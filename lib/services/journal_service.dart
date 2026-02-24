import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/emotion_analysis_service.dart';

class JournalModel {
  final String? id;
  final String userId;
  final String title;
  final String content;
  final int mood;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool isFavorite;
  final EmotionProfile? emotionProfile;

  JournalModel({
    this.id,
    required this.userId,
    required this.title,
    required this.content,
    required this.mood,
    required this.tags,
    required this.createdAt,
    this.updatedAt,
    this.isFavorite = false,
    this.emotionProfile,
  });

  factory JournalModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return JournalModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      title: data['title'] ?? '',
      content: data['content'] ?? '',
      mood: data['mood'] ?? 3,
      tags: List<String>.from(data['tags'] ?? []),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
      isFavorite: data['isFavorite'] ?? false,
      emotionProfile: data['emotionProfile'] != null
          ? EmotionProfile.fromMap(
              Map<String, dynamic>.from(data['emotionProfile']),
            )
          : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'title': title,
      // Store the original journal text for future retrieval and analytics.
      'content': content,
      'mood': mood,
      'tags': tags,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'isFavorite': isFavorite,
      'emotionProfile': emotionProfile?.toMap(),
    };
  }

  JournalModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? content,
    int? mood,
    List<String>? tags,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isFavorite,
    EmotionProfile? emotionProfile,
  }) {
    return JournalModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      content: content ?? this.content,
      mood: mood ?? this.mood,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isFavorite: isFavorite ?? this.isFavorite,
      emotionProfile: emotionProfile ?? this.emotionProfile,
    );
  }
}

class JournalService {
  static final JournalService _instance = JournalService._internal();
  factory JournalService() => _instance;
  JournalService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get _userId => _auth.currentUser?.uid;

  /// Owner-scoped subcollection:
  /// users/{userId}/journal_entries — Firestore rules enforce uid == userId
  CollectionReference<Map<String, dynamic>> get _entriesRef {
    if (_userId == null) throw Exception('User not authenticated');
    return _firestore
        .collection('users')
        .doc(_userId)
        .collection('journal_entries');
  }

  // Derives AI-readable semantic tags from an emotion profile for richer
  // personalization context (no PII — purely emotional/thematic metadata).
  static List<String> _semanticTags(EmotionProfile ep) {
    final tags = <String>{};

    switch (ep.dominantEmotion) {
      case 'joy':
        tags.addAll(['achievement', 'positivity']);
        break;
      case 'sadness':
        tags.addAll(['struggle', 'processing']);
        break;
      case 'anxiety':
        tags.addAll(['coping', 'stress-management']);
        break;
      case 'anger':
        tags.addAll(['frustration', 'emotional-release']);
        break;
      case 'fear':
        tags.addAll(['vulnerability', 'courage']);
        break;
      case 'calm':
        tags.addAll(['balance', 'mindfulness']);
        break;
    }

    final kws = ep.detectedKeywords;
    if (kws.any(
      (k) => const {
        'proud',
        'proud of',
        'accomplished',
        'success',
        'achieved',
      }.contains(k),
    )) {
      tags.addAll(['achievement', 'self-compassion']);
    }
    if (kws.any(
      (k) => const {'grateful', 'gratitude', 'blessed'}.contains(k),
    )) {
      tags.add('gratitude');
    }
    if (kws.any(
      (k) => const {
        'overwhelmed',
        'not coping',
        'falling apart',
        'spiraling',
      }.contains(k),
    )) {
      tags.add('coping');
    }
    if (kws.any(
      (k) => const {'hopeful', 'looking forward', 'inspired'}.contains(k),
    )) {
      tags.add('hope');
    }
    if (kws.any((k) => const {'lonely', 'isolated', 'alone'}.contains(k))) {
      tags.add('isolation');
    }
    if (kws.any(
      (k) => const {'hurt', 'broken', 'heartbroken', 'devastated'}.contains(k),
    )) {
      tags.add('struggle');
    }
    if (kws.any(
      (k) => const {
        'calm',
        'peaceful',
        'meditated',
        'mindful',
        'at peace',
      }.contains(k),
    )) {
      tags.add('mindfulness');
    }
    if (kws.any(
      (k) => const {'motivated', 'encouragement', 'inspired'}.contains(k),
    )) {
      tags.add('encouragement');
    }

    if (ep.sentimentLabel == 'positive') tags.add('positive-reflection');
    if (ep.sentimentLabel == 'negative') tags.add('emotional-processing');
    tags.add('reflection');

    return tags.toList();
  }

  // Maps detected dominant emotion to a 1–5 mood rating
  int _moodFromEmotion(String emotion) {
    switch (emotion) {
      case 'joy':
        return 5;
      case 'calm':
        return 4;
      case 'sadness':
        return 2;
      case 'anxiety':
        return 2;
      case 'anger':
        return 2;
      case 'fear':
        return 1;
      default:
        return 3;
    }
  }

  Future<String> createJournalEntry({
    required String title,
    required String content,
    required int mood,
    List<String>? tags,
  }) async {
    if (_userId == null) throw Exception('User not authenticated');

    try {
      // FR-12: Run emotion keyword detection on journal content
      final emotionProfile = EmotionAnalysisService.analyze(content);

      // FR-13: Compute a dominant mood from analysis if user passed default (3)
      final resolvedMood = mood == 3 && emotionProfile.emotionCounts.isNotEmpty
          ? _moodFromEmotion(emotionProfile.dominantEmotion)
          : mood;

      // Merge any caller-supplied tags with auto-generated semantic tags
      final resolvedTags = {
        ...?tags,
        ..._semanticTags(emotionProfile),
      }.toList();

      final journal = JournalModel(
        userId: _userId!,
        title: title,
        content: content,
        mood: resolvedMood,
        tags: resolvedTags,
        createdAt: DateTime.now(),
        emotionProfile: emotionProfile,
      );

      final docRef = await _entriesRef.add(journal.toFirestore());

      debugPrint('Journal entry created: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      debugPrint('Error creating journal entry: $e');
      rethrow;
    }
  }

  Future<void> updateJournalEntry({
    required String journalId,
    String? title,
    String? content,
    int? mood,
    List<String>? tags,
    bool? isFavorite,
  }) async {
    if (_userId == null) throw Exception('User not authenticated');

    try {
      final updates = <String, dynamic>{
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (title != null) updates['title'] = title;
      if (content != null) updates['content'] = content;
      if (mood != null) updates['mood'] = mood;
      if (tags != null) updates['tags'] = tags;
      if (isFavorite != null) updates['isFavorite'] = isFavorite;

      await _entriesRef.doc(journalId).update(updates);

      debugPrint('Journal entry updated: $journalId');
    } catch (e) {
      debugPrint('Error updating journal entry: $e');
      rethrow;
    }
  }

  Future<void> deleteJournalEntry(String journalId) async {
    if (_userId == null) throw Exception('User not authenticated');

    try {
      await _entriesRef.doc(journalId).delete();

      debugPrint('Journal entry deleted: $journalId');
    } catch (e) {
      debugPrint('Error deleting journal entry: $e');
      rethrow;
    }
  }

  Future<JournalModel?> getJournalEntry(String journalId) async {
    if (_userId == null) return null;

    try {
      final doc = await _entriesRef.doc(journalId).get();

      if (!doc.exists) return null;
      return JournalModel.fromFirestore(doc);
    } catch (e) {
      debugPrint('Error fetching journal entry: $e');
      return null;
    }
  }

  Future<List<JournalModel>> getAllJournals({
    int? limit,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    if (_userId == null) return [];

    try {
      final snapshot = await _entriesRef.get();

      var journals = snapshot.docs
          .map((doc) => JournalModel.fromFirestore(doc))
          .toList();

      // Filter by date in Dart to avoid composite-index requirement
      if (startDate != null) {
        journals = journals
            .where((j) => !j.createdAt.isBefore(startDate))
            .toList();
      }
      if (endDate != null) {
        journals = journals
            .where((j) => !j.createdAt.isAfter(endDate))
            .toList();
      }

      journals.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      if (limit != null) journals = journals.take(limit).toList();
      return journals;
    } catch (e) {
      debugPrint('Error fetching journals: $e');
      return [];
    }
  }

  Future<List<JournalModel>> getJournalsByMood(int mood) async {
    if (_userId == null) return [];

    try {
      final snapshot = await _entriesRef.where('mood', isEqualTo: mood).get();

      final journals = snapshot.docs
          .map((doc) => JournalModel.fromFirestore(doc))
          .toList();
      journals.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return journals;
    } catch (e) {
      debugPrint('Error fetching journals by mood: $e');
      return [];
    }
  }

  Future<List<JournalModel>> getFavoriteJournals() async {
    if (_userId == null) return [];

    try {
      final snapshot = await _entriesRef
          .where('isFavorite', isEqualTo: true)
          .get();

      final journals = snapshot.docs
          .map((doc) => JournalModel.fromFirestore(doc))
          .toList();
      journals.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return journals;
    } catch (e) {
      debugPrint('Error fetching favorite journals: $e');
      return [];
    }
  }

  Future<List<JournalModel>> searchJournals(String query) async {
    if (_userId == null) return [];
    if (query.trim().isEmpty) return getAllJournals();

    try {
      final allJournals = await getAllJournals();
      final searchQuery = query.toLowerCase();

      return allJournals.where((journal) {
        return journal.title.toLowerCase().contains(searchQuery) ||
            journal.tags.any((tag) => tag.toLowerCase().contains(searchQuery));
      }).toList();
    } catch (e) {
      debugPrint('Error searching journals: $e');
      return [];
    }
  }

  Future<List<JournalModel>> getJournalsByTag(String tag) async {
    if (_userId == null) return [];

    try {
      final snapshot = await _entriesRef
          .where('tags', arrayContains: tag)
          .get();

      final journals = snapshot.docs
          .map((doc) => JournalModel.fromFirestore(doc))
          .toList();
      journals.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return journals;
    } catch (e) {
      debugPrint('Error fetching journals by tag: $e');
      return [];
    }
  }

  Future<List<String>> getAllTags() async {
    if (_userId == null) return [];

    try {
      final journals = await getAllJournals();
      final tagsSet = <String>{};

      for (var journal in journals) {
        tagsSet.addAll(journal.tags);
      }

      return tagsSet.toList()..sort();
    } catch (e) {
      debugPrint('Error fetching tags: $e');
      return [];
    }
  }

  Future<void> toggleFavorite(String journalId, bool isFavorite) async {
    await updateJournalEntry(journalId: journalId, isFavorite: isFavorite);
  }

  Future<int> getJournalCount() async {
    if (_userId == null) return 0;

    try {
      final snapshot = await _entriesRef.count().get();

      return snapshot.count ?? 0;
    } catch (e) {
      debugPrint('Error getting journal count: $e');
      return 0;
    }
  }

  Future<bool> hasWrittenToday() async {
    if (_userId == null) return false;

    try {
      final today = DateTime.now();
      final startOfDay = DateTime(today.year, today.month, today.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      // Fetch today's journals using userId filter and date filter in Dart
      final snapshot = await _entriesRef
          .where(
            'createdAt',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay),
          )
          .get();

      return snapshot.docs.any((doc) {
        final d = (doc.data()['createdAt'] as Timestamp?)?.toDate();
        return d != null && d.isBefore(endOfDay);
      });
    } catch (e) {
      debugPrint('Error checking if written today: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>> getJournalStats() async {
    if (_userId == null) {
      return {
        'totalEntries': 0,
        'moodDistribution': <int, int>{},
        'streak': 0,
        'favoriteCount': 0,
      };
    }

    try {
      final journals = await getAllJournals();

      final moodDist = <int, int>{};
      for (var journal in journals) {
        moodDist[journal.mood] = (moodDist[journal.mood] ?? 0) + 1;
      }

      int streak = 0;
      final uniqueDates = journals
          .map(
            (journal) => DateTime(
              journal.createdAt.year,
              journal.createdAt.month,
              journal.createdAt.day,
            ),
          )
          .toSet();

      final today = DateTime.now();
      final todayDate = DateTime(today.year, today.month, today.day);
      final yesterdayDate = todayDate.subtract(const Duration(days: 1));

      DateTime? checkDate;
      if (uniqueDates.contains(todayDate)) {
        checkDate = todayDate;
      } else if (uniqueDates.contains(yesterdayDate)) {
        checkDate = yesterdayDate;
      }

      while (checkDate != null && uniqueDates.contains(checkDate)) {
        streak++;
        checkDate = checkDate.subtract(const Duration(days: 1));
      }

      final favoriteCount = journals.where((j) => j.isFavorite).length;

      return {
        'totalEntries': journals.length,
        'moodDistribution': moodDist,
        'streak': streak,
        'favoriteCount': favoriteCount,
      };
    } catch (e) {
      debugPrint('Error calculating journal stats: $e');
      return {
        'totalEntries': 0,
        'moodDistribution': <int, int>{},
        'streak': 0,
        'favoriteCount': 0,
      };
    }
  }

  // Returns AI-safe summaries of recent journals for chatbot context (FR-17).
  // Raw content is never included — only derived analytics and semantic tags.
  Future<List<Map<String, dynamic>>> getRecentJournalSummaries({
    int count = 3,
  }) async {
    if (_userId == null) return [];
    try {
      final journals = await getAllJournals(limit: count);
      return journals.map((j) {
        return {
          'date': j.createdAt.toIso8601String().split('T').first,
          'insight': j.emotionProfile?.insight ?? '',
          'tags': j.tags,
          'mood': j.mood,
          'dominantEmotion': j.emotionProfile?.dominantEmotion ?? 'neutral',
          'sentimentLabel': j.emotionProfile?.sentimentLabel ?? 'neutral',
        };
      }).toList();
    } catch (_) {
      return [];
    }
  }

  // Returns aggregated emotion trend across recent journals (FR-13 / FR-18)
  Future<Map<String, dynamic>> getEmotionTrend({int days = 7}) async {
    if (_userId == null) return {};
    try {
      final since = DateTime.now().subtract(Duration(days: days));
      final journals = await getAllJournals(startDate: since);
      if (journals.isEmpty) return {};

      final emotionTotals = <String, int>{};
      int analyzed = 0;

      for (final j in journals) {
        final ep = j.emotionProfile;
        if (ep != null) {
          ep.emotionCounts.forEach((k, v) {
            emotionTotals[k] = (emotionTotals[k] ?? 0) + v;
          });
          analyzed++;
        }
      }

      if (analyzed == 0) return {};

      final dominant = emotionTotals.isEmpty
          ? 'neutral'
          : emotionTotals.entries
                .reduce((a, b) => a.value > b.value ? a : b)
                .key;

      return {
        'dominantEmotion': dominant,
        'emotionTotals': emotionTotals,
        'entriesAnalyzed': analyzed,
      };
    } catch (_) {
      return {};
    }
  }
}
