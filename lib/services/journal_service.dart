import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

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
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'title': title,
      'content': content,
      'mood': mood,
      'tags': tags,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'isFavorite': isFavorite,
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

  Future<String> createJournalEntry({
    required String title,
    required String content,
    required int mood,
    List<String>? tags,
  }) async {
    if (_userId == null) throw Exception('User not authenticated');

    try {
      final journal = JournalModel(
        userId: _userId!,
        title: title,
        content: content,
        mood: mood,
        tags: tags ?? [],
        createdAt: DateTime.now(),
      );

      final docRef = await _firestore
          .collection('users')
          .doc(_userId)
          .collection('journals')
          .add(journal.toFirestore());

      print('✅ Journal entry created: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      print('❌ Error creating journal entry: $e');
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

      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('journals')
          .doc(journalId)
          .update(updates);

      print('✅ Journal entry updated: $journalId');
    } catch (e) {
      print('❌ Error updating journal entry: $e');
      rethrow;
    }
  }

  Future<void> deleteJournalEntry(String journalId) async {
    if (_userId == null) throw Exception('User not authenticated');

    try {
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('journals')
          .doc(journalId)
          .delete();

      print('✅ Journal entry deleted: $journalId');
    } catch (e) {
      print('❌ Error deleting journal entry: $e');
      rethrow;
    }
  }

  Future<JournalModel?> getJournalEntry(String journalId) async {
    if (_userId == null) return null;

    try {
      final doc = await _firestore
          .collection('users')
          .doc(_userId)
          .collection('journals')
          .doc(journalId)
          .get();

      if (!doc.exists) return null;
      return JournalModel.fromFirestore(doc);
    } catch (e) {
      print('❌ Error fetching journal entry: $e');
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
      Query query = _firestore
          .collection('users')
          .doc(_userId)
          .collection('journals')
          .orderBy('createdAt', descending: true);

      if (startDate != null) {
        query = query.where(
          'createdAt',
          isGreaterThanOrEqualTo: Timestamp.fromDate(startDate),
        );
      }
      if (endDate != null) {
        query = query.where(
          'createdAt',
          isLessThanOrEqualTo: Timestamp.fromDate(endDate),
        );
      }
      if (limit != null) {
        query = query.limit(limit);
      }

      final snapshot = await query.get();
      return snapshot.docs
          .map((doc) => JournalModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      print('❌ Error fetching journals: $e');
      return [];
    }
  }

  Future<List<JournalModel>> getJournalsByMood(int mood) async {
    if (_userId == null) return [];

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(_userId)
          .collection('journals')
          .where('mood', isEqualTo: mood)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => JournalModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      print('❌ Error fetching journals by mood: $e');
      return [];
    }
  }

  Future<List<JournalModel>> getFavoriteJournals() async {
    if (_userId == null) return [];

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(_userId)
          .collection('journals')
          .where('isFavorite', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => JournalModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      print('❌ Error fetching favorite journals: $e');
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
            journal.content.toLowerCase().contains(searchQuery) ||
            journal.tags.any((tag) => tag.toLowerCase().contains(searchQuery));
      }).toList();
    } catch (e) {
      print('❌ Error searching journals: $e');
      return [];
    }
  }

  Future<List<JournalModel>> getJournalsByTag(String tag) async {
    if (_userId == null) return [];

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(_userId)
          .collection('journals')
          .where('tags', arrayContains: tag)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => JournalModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      print('❌ Error fetching journals by tag: $e');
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
      print('❌ Error fetching tags: $e');
      return [];
    }
  }

  Future<void> toggleFavorite(String journalId, bool isFavorite) async {
    await updateJournalEntry(journalId: journalId, isFavorite: isFavorite);
  }

  Future<int> getJournalCount() async {
    if (_userId == null) return 0;

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(_userId)
          .collection('journals')
          .count()
          .get();

      return snapshot.count ?? 0;
    } catch (e) {
      print('❌ Error getting journal count: $e');
      return 0;
    }
  }

  Future<bool> hasWrittenToday() async {
    if (_userId == null) return false;

    try {
      final today = DateTime.now();
      final startOfDay = DateTime(today.year, today.month, today.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      final snapshot = await _firestore
          .collection('users')
          .doc(_userId)
          .collection('journals')
          .where(
            'createdAt',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay),
          )
          .where('createdAt', isLessThan: Timestamp.fromDate(endOfDay))
          .limit(1)
          .get();

      return snapshot.docs.isNotEmpty;
    } catch (e) {
      print('❌ Error checking if written today: $e');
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
      final sortedJournals = [...journals]
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

      if (sortedJournals.isNotEmpty) {
        DateTime checkDate = DateTime.now();
        for (var journal in sortedJournals) {
          final journalDate = DateTime(
            journal.createdAt.year,
            journal.createdAt.month,
            journal.createdAt.day,
          );
          final checkDateOnly = DateTime(
            checkDate.year,
            checkDate.month,
            checkDate.day,
          );

          if (journalDate.isAtSameMomentAs(checkDateOnly) ||
              journalDate.isBefore(checkDateOnly)) {
            streak++;
            checkDate = checkDate.subtract(const Duration(days: 1));
          } else {
            break;
          }
        }
      }

      final favoriteCount = journals.where((j) => j.isFavorite).length;

      return {
        'totalEntries': journals.length,
        'moodDistribution': moodDist,
        'streak': streak,
        'favoriteCount': favoriteCount,
      };
    } catch (e) {
      print('❌ Error calculating journal stats: $e');
      return {
        'totalEntries': 0,
        'moodDistribution': <int, int>{},
        'streak': 0,
        'favoriteCount': 0,
      };
    }
  }
}
