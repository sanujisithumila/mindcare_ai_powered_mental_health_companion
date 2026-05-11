import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Handles multi-language content fetching and translation
class MultiLanguageService {
  MultiLanguageService._();
  static final MultiLanguageService instance = MultiLanguageService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static const Map<String, String> _languageCodes = {
    'English': 'en',
    'Sinhala': 'si',
    'Tamil': 'ta',
  };

  /// Get counselor details in specified language
  Future<Map<String, dynamic>> getCounsellorInLanguage(
    String counsellorId,
    String language,
  ) async {
    try {
      var doc = await _firestore
          .collection('counsellors')
          .doc(counsellorId)
          .get();
      if (!doc.exists) {
        return {};
      }

      final data = doc.data() ?? const {};
      return _extractLanguageContent(data, language);
    } catch (e) {
      debugPrint('Get counselor language error: $e');
      return {};
    }
  }

  /// Get resource details in specified language
  Future<Map<String, dynamic>> getResourceInLanguage(
    String resourceId,
    String language,
  ) async {
    try {
      final doc = await _firestore
          .collection('resources')
          .doc(resourceId)
          .get();
      if (!doc.exists) return {};

      final data = doc.data() ?? const {};
      return _extractLanguageContent(data, language);
    } catch (e) {
      debugPrint('Get resource language error: $e');
      return {};
    }
  }

  /// Get awareness event details in specified language
  Future<Map<String, dynamic>> getAwarenessEventInLanguage(
    String eventId,
    String language,
  ) async {
    try {
      final doc = await _firestore
          .collection('awareness_events')
          .doc(eventId)
          .get();
      if (!doc.exists) return {};

      final data = doc.data() ?? const {};
      return _extractLanguageContent(data, language);
    } catch (e) {
      debugPrint('Get event language error: $e');
      return {};
    }
  }

  /// Get session notes in specified language
  Future<List<Map<String, dynamic>>> getSessionNotesInLanguage(
    String userId,
    String language,
  ) async {
    try {
      final snap = await _firestore
          .collection('users')
          .doc(userId)
          .collection('session_notes')
          .get();

      return snap.docs
          .map((doc) => _extractLanguageContent(doc.data(), language))
          .toList();
    } catch (e) {
      debugPrint('Get session notes language error: $e');
      return [];
    }
  }

  /// Extract language-specific content from a document
  Map<String, dynamic> _extractLanguageContent(
    Map<String, dynamic> data,
    String language,
  ) {
    final langCode = _languageCodes[language] ?? 'en';

    final result = Map<String, dynamic>.from(data);

    // Translate fields based on language
    if (langCode != 'en') {
      // Title field
      if (data.containsKey('title_$langCode')) {
        result['title'] = data['title_$langCode'] ?? data['title'];
      }

      // Description field
      if (data.containsKey('description_$langCode')) {
        result['description'] =
            data['description_$langCode'] ?? data['description'];
      }

      // Bio/specialization for counselors
      if (data.containsKey('bio_$langCode')) {
        result['bio'] = data['bio_$langCode'] ?? data['bio'];
      }

      if (data.containsKey('specialization_$langCode')) {
        result['specialization'] =
            data['specialization_$langCode'] ?? data['specialization'];
      }

      // Content for resources/events
      if (data.containsKey('content_$langCode')) {
        result['content'] = data['content_$langCode'] ?? data['content'];
      }

      // Instructions
      if (data.containsKey('instructions_$langCode')) {
        result['instructions'] =
            data['instructions_$langCode'] ?? data['instructions'];
      }

      // Summary
      if (data.containsKey('summary_$langCode')) {
        result['summary'] = data['summary_$langCode'] ?? data['summary'];
      }
    }

    return result;
  }

  /// Translate a single field
  String translateField(
    Map<String, dynamic> data,
    String fieldName,
    String language,
  ) {
    final langCode = _languageCodes[language] ?? 'en';
    final translatedKey = '${fieldName}_$langCode';

    if (langCode != 'en' && data.containsKey(translatedKey)) {
      return data[translatedKey] as String? ?? data[fieldName] as String? ?? '';
    }

    return data[fieldName] as String? ?? '';
  }
}
