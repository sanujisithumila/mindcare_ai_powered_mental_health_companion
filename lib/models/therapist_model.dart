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
  });

  factory Therapist.fromMap(Map<String, dynamic> map) {
    return Therapist(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      specialization: map['specialization'] ?? '',
      rating: map['rating']?.toDouble() ?? 0.0,
      reviews: map['reviews']?.toInt() ?? 0,
      description: map['description'] ?? '',
      experience: map['experience']?.toInt() ?? 0,
      languages: List<String>.from(map['languages'] ?? []),
      approaches: List<String>.from(map['approaches'] ?? []),
      imageUrl: map['imageUrl'] ?? '',
      consultationFee: map['consultationFee']?.toDouble() ?? 0.0,
      availableDays: List<String>.from(map['availableDays'] ?? []),
    );
  }
}
