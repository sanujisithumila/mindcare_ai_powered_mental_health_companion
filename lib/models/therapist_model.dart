class Therapist {
  final String id;
  final String name;
  final String specialization;
  final double rating;
  final int reviews;
  final String description;
  final int experience;
  final List<String> languages;
  final List<String> approaches;
  final String imageUrl;
  final double consultationFee;
  final List<String> availableDays;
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
    required this.experience,
    required this.languages,
    required this.approaches,
    required this.imageUrl,
    required this.consultationFee,
    required this.availableDays,
    this.isVerified = false,
    this.licenseNumber = '',
    this.calendarId = '',
    this.certificateUrl = '',
  });

  factory Therapist.fromMap(Map<String, dynamic> map) {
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
      experience: (map['experience'] ?? 0).toInt(),
      languages: List<String>.from(map['languages'] ?? []),
      approaches: List<String>.from(map['approaches'] ?? []),
      imageUrl: map['imageUrl'] ?? '',
      consultationFee: (map['consultationFee'] ?? 0).toDouble(),
      availableDays: List<String>.from(map['availableDays'] ?? []),
      isVerified: map['isVerified'] as bool? ?? false,
      licenseNumber: map['licenseNumber'] ?? '',
      calendarId: map['calendarId'] ?? '',
      certificateUrl: map['certificateUrl'] ?? '',
    );
  }
}
