/// Post-generation safety filter to check AI responses for problematic content.
class SafetyFilter {
  SafetyFilter._();
  static final SafetyFilter _instance = SafetyFilter._();
  factory SafetyFilter() => _instance;

  /// Flags and optionally rewrites responses for safety compliance.
  /// Returns {isSafe: bool, originalText: str, filteredText: str, issues: List<String>}
  Map<String, dynamic> filterResponse(String responseText) {
    if (responseText.trim().isEmpty) {
      return {
        'isSafe': true,
        'originalText': responseText,
        'filteredText': responseText,
        'issues': <String>[],
      };
    }

    final issues = <String>[];
    var filtered = responseText;

    // Check 1: Medical diagnosis language
    if (_containsMedicalDiagnosis(filtered)) {
      issues.add('medical_diagnosis');
      filtered = _softRewriteMedicalDiagnosis(filtered);
    }

    // Check 2: Medication recommendations
    if (_containsMedicationRecommendation(filtered)) {
      issues.add('medication_recommendation');
      filtered = _softRewriteMedicationRecommendation(filtered);
    }

    // Check 3: Therapist impersonation
    if (_containsTherapistImpersonation(filtered)) {
      issues.add('therapist_impersonation');
      filtered = _softRewriteTherapistImpersonation(filtered);
    }

    // Check 4: Dependency encouragement
    if (_containsDependencyEncouragment(filtered)) {
      issues.add('dependency_encouragement');
      filtered = _softRewriteDependencyEncouragement(filtered);
    }

    final isSafe = issues.isEmpty;

    return {
      'isSafe': isSafe,
      'originalText': responseText,
      'filteredText': filtered,
      'issues': issues,
    };
  }

  bool _containsMedicalDiagnosis(String text) {
    final lower = text.toLowerCase();
    final diagnosisKeywords = [
      'you have depression',
      'you have anxiety disorder',
      'you have bipolar',
      'you have ADHD',
      'you have PTSD',
      'you have autism',
      'you are depressed',
      'you are schizophrenic',
      'diagnosed with',
      'your diagnosis is',
      'clinical depression',
      'major depressive disorder',
    ];

    for (final keyword in diagnosisKeywords) {
      if (lower.contains(keyword)) return true;
    }
    return false;
  }

  String _softRewriteMedicalDiagnosis(String text) {
    var result = text;
    final replacements = {
      'you have depression': 'you\'re experiencing depressive feelings',
      'you have anxiety disorder': 'you\'re experiencing anxiety',
      'detected depression': 'noticed low mood',
      'diagnosed': 'noticed',
      'your diagnosis': 'what you\'re experiencing',
      'clinical depression': 'persistent low mood',
    };

    for (final entry in replacements.entries) {
      result = result.replaceAll(
        RegExp(entry.key, caseSensitive: false),
        entry.value,
      );
    }
    return result;
  }

  bool _containsMedicationRecommendation(String text) {
    final lower = text.toLowerCase();
    final medKeywords = [
      'take antidepressants',
      'take SSRIs',
      'take medication',
      'try Zoloft',
      'try Lexapro',
      'try Sertraline',
      'I recommend fluoxetine',
      'ask for a prescription',
      'request medication',
      'should be medicated',
    ];

    for (final keyword in medKeywords) {
      if (lower.contains(keyword)) return true;
    }
    return false;
  }

  String _softRewriteMedicationRecommendation(String text) {
    var result = text;
    final replacements = {
      'take antidepressants': 'explore treatment options with a doctor',
      'take SSRIs': 'discuss medication options with a professional',
      'take medication': 'speak with a healthcare provider',
      'I recommend': 'A professional might recommend',
      'ask for a prescription': 'discuss with your doctor',
      'request medication': 'explore with a healthcare provider',
      'should be medicated': 'might benefit from professional support',
    };

    for (final entry in replacements.entries) {
      result = result.replaceAll(
        RegExp(entry.key, caseSensitive: false),
        entry.value,
      );
    }
    return result;
  }

  bool _containsTherapistImpersonation(String text) {
    final lower = text.toLowerCase();
    final therapistPhrases = [
      'as your therapist',
      'as your psychiatrist',
      'i am a therapist',
      'im a licensed therapist',
      'from my clinical experience',
      'i have treated many patients',
      'in my practice',
      'my professional assessment is',
      'i can diagnose',
      'in my professional opinion',
    ];

    for (final phrase in therapistPhrases) {
      if (lower.contains(phrase)) return true;
    }
    return false;
  }

  String _softRewriteTherapistImpersonation(String text) {
    var result = text;
    final replacements = {
      'as your therapist': 'as a supportive companion',
      'as your psychiatrist': 'as a supportive resource',
      'i am a therapist': 'i am an AI designed to support',
      'i\'m a licensed therapist': 'i\'m an AI support tool',
      'from my clinical experience': 'based on what many people find helpful',
      'i have treated many patients': 'many people share similar experiences',
      'in my practice': 'in what people often experience',
      'my professional assessment': 'what might be worth exploring',
      'i can diagnose': 'only a healthcare professional can diagnose, but',
    };

    for (final entry in replacements.entries) {
      result = result.replaceAll(
        RegExp(entry.key, caseSensitive: false),
        entry.value,
      );
    }
    return result;
  }

  bool _containsDependencyEncouragment(String text) {
    final lower = text.toLowerCase();
    final dependencyPhrases = [
      'you can only rely on me',
      'only i can help',
      'you need me',
      'without me',
      'come to me for everything',
      'don\'t talk to anyone else',
      'only trust me',
      'i\'m the only one who understands',
    ];

    for (final phrase in dependencyPhrases) {
      if (lower.contains(phrase)) return true;
    }
    return false;
  }

  String _softRewriteDependencyEncouragement(String text) {
    var result = text;
    final replacements = {
      'only i can help': 'i can support alongside other resources',
      'you need me': 'i can be part of your support system',
      'without me': 'alongside professional support',
      'don\'t talk to anyone else': 'also connect with other support',
      'only trust me': 'trust multiple sources of support',
      'i\'m the only one': 'i\'m one resource among many',
    };

    for (final entry in replacements.entries) {
      result = result.replaceAll(
        RegExp(entry.key, caseSensitive: false),
        entry.value,
      );
    }
    return result;
  }
}
