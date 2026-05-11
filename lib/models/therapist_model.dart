class Therapist {
  final String id;
  final String name;
  final String specialization;
  final double rating;
  final int reviews;
  final String description;
  final String nameSi;
  final String nameTa;
  final String specializationSi;
  final String specializationTa;
  final String descriptionSi;
  final String descriptionTa;
  final int experience;
  final List<String> languages;
  final List<String> languagesSi;
  final List<String> languagesTa;
  final List<String> approaches;
  final List<String> approachesSi;
  final List<String> approachesTa;
  final String imageUrl;
  final double consultationFee;
  final List<String> availableDays;
  final List<String> availableDaysSi;
  final List<String> availableDaysTa;
  final bool isVerified;
  final String licenseNumber;
  final String calendarId;
  final String certificateUrl;

  Therapist({
    required this.id,
    required this.name,
    required this.specialization,
    required this.rating,
    required this.reviews,
    required this.description,
    this.nameSi = '',
    this.nameTa = '',
    this.specializationSi = '',
    this.specializationTa = '',
    this.descriptionSi = '',
    this.descriptionTa = '',
    required this.experience,
    required this.languages,
    this.languagesSi = const [],
    this.languagesTa = const [],
    required this.approaches,
    this.approachesSi = const [],
    this.approachesTa = const [],
    required this.imageUrl,
    required this.consultationFee,
    required this.availableDays,
    this.availableDaysSi = const [],
    this.availableDaysTa = const [],
    this.isVerified = false,
    this.licenseNumber = '',
    this.calendarId = '',
    this.certificateUrl = '',
  });

  factory Therapist.fromMap(Map<String, dynamic> map) {
    final rawFee = map['consultationFee'];
    final consultationFee = rawFee is num
        ? rawFee.toDouble()
        : double.tryParse(rawFee?.toString() ?? '') ?? 0;

    final resolvedName = (map['fullName'] as String?)?.trim().isNotEmpty == true
        ? (map['fullName'] as String).trim()
        : ((map['name'] as String?)?.trim().isNotEmpty == true
              ? (map['name'] as String).trim()
              : 'Counselor');

    return Therapist(
      id: map['id'] ?? '',
      name: resolvedName,
      specialization: map['specialization'] ?? '',
      rating: (map['rating'] ?? 0).toDouble(),
      reviews: (map['reviews'] ?? 0).toInt(),
      description: map['description'] ?? '',
      nameSi:
          (map['name_si'] as String?) ?? (map['fullName_si'] as String?) ?? '',
      nameTa:
          (map['name_ta'] as String?) ?? (map['fullName_ta'] as String?) ?? '',
      specializationSi: (map['specialization_si'] as String?) ?? '',
      specializationTa: (map['specialization_ta'] as String?) ?? '',
      descriptionSi: (map['description_si'] as String?) ?? '',
      descriptionTa: (map['description_ta'] as String?) ?? '',
      experience: (map['experience'] ?? 0).toInt(),
      languages: List<String>.from(map['languages'] ?? []),
      languagesSi: List<String>.from(map['languages_si'] ?? const []),
      languagesTa: List<String>.from(map['languages_ta'] ?? const []),
      approaches: List<String>.from(map['approaches'] ?? []),
      approachesSi: List<String>.from(map['approaches_si'] ?? const []),
      approachesTa: List<String>.from(map['approaches_ta'] ?? const []),
      imageUrl: map['imageUrl'] ?? '',
      consultationFee: consultationFee,
      availableDays: List<String>.from(map['availableDays'] ?? []),
      availableDaysSi: List<String>.from(map['availableDays_si'] ?? const []),
      availableDaysTa: List<String>.from(map['availableDays_ta'] ?? const []),
      isVerified: map['isVerified'] as bool? ?? false,
      licenseNumber: map['licenseNumber'] ?? '',
      calendarId: map['calendarId'] ?? '',
      certificateUrl: map['certificateUrl'] ?? '',
    );
  }
}
