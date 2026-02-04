import 'package:flutter/material.dart';
import '../models/therapist_model.dart';
import '../screens/therapist_detail_screen.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final List<Therapist> _therapists = [
    Therapist(
      id: '1',
      name: 'Dr. Sarah Johnson',
      specialization: 'Anxiety & Depression',
      rating: 4.8,
      reviews: 127,
      description:
          'Specializes in cognitive behavioral therapy with 8 years experience',
      experience: 8,
      languages: ['English', 'Spanish'],
      approaches: ['CBT', 'Mindfulness', 'EMDR'],
      imageUrl: '',
      consultationFee: 120,
      availableDays: ['Mon', 'Wed', 'Fri'],
    ),
    Therapist(
      id: '2',
      name: 'Dr. Michael Chen',
      specialization: 'Stress Management',
      rating: 4.7,
      reviews: 94,
      description: 'Expert in mindfulness-based stress reduction techniques',
      experience: 6,
      languages: ['English', 'Mandarin'],
      approaches: ['MBSR', 'ACT', 'DBT'],
      imageUrl: '',
      consultationFee: 110,
      availableDays: ['Tue', 'Thu', 'Sat'],
    ),
    Therapist(
      id: '3',
      name: 'Dr. Emily Rodriguez',
      specialization: 'Relationship Counseling',
      rating: 4.9,
      reviews: 156,
      description: 'Specializes in couples therapy and family counseling',
      experience: 10,
      languages: ['English', 'Spanish'],
      approaches: ['Gottman Method', 'EFT', 'Family Systems'],
      imageUrl: '',
      consultationFee: 130,
      availableDays: ['Mon', 'Wed', 'Fri'],
    ),
    Therapist(
      id: '4',
      name: 'Dr. James Wilson',
      specialization: 'Trauma & PTSD',
      rating: 4.6,
      reviews: 82,
      description: 'Expert in trauma-focused therapies and EMDR',
      experience: 7,
      languages: ['English'],
      approaches: ['EMDR', 'Trauma-Focused CBT', 'Somatic Therapy'],
      imageUrl: '',
      consultationFee: 125,
      availableDays: ['Tue', 'Thu', 'Sat'],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      appBar: AppBar(
        title: const Text(
          'Book a Therapist',
          style: TextStyle(
            color: Color(0xFF0E365E),
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Color(0xFF0E365E),
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Section
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              color: Colors.white,
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Find Your Perfect Match',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0E365E),
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Connect with licensed professionals who understand your needs',
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),

            // Therapists List
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _therapists.length,
              itemBuilder: (context, index) {
                final therapist = _therapists[index];
                return _buildTherapistCard(context, therapist);
              },
            ),
            const SizedBox(height: 20),

            // Bottom Navigation Placeholder
            Container(
              height: 60,
              color: Colors.white,
              child: const Center(
                child: Text(
                  'We match you with therapists based on your needs and preferences',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTherapistCard(BuildContext context, Therapist therapist) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0E365E).withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Therapist Avatar
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF0E365E), Color(0xFF00BFA5)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          therapist.name.split(' ').map((n) => n[0]).join(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            therapist.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF0E365E),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            therapist.specialization,
                            style: TextStyle(
                              fontSize: 14,
                              color: const Color(0xFF00BFA5),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Rating and Reviews
                Row(
                  children: [
                    _buildStarRating(therapist.rating),
                    const SizedBox(width: 8),
                    Text(
                      '${therapist.rating}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0E365E),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '(${therapist.reviews} reviews)',
                      style: const TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Description
                Text(
                  therapist.description,
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
                const SizedBox(height: 12),

                // Experience and Languages
                Row(
                  children: [
                    _buildInfoChip(
                      icon: Icons.work_outline,
                      text: '${therapist.experience} years exp',
                    ),
                    const SizedBox(width: 8),
                    _buildInfoChip(
                      icon: Icons.language_outlined,
                      text: '${therapist.languages.length} languages',
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Select Button
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFF),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
              border: Border.all(
                color: const Color(0xFF0E365E).withOpacity(0.1),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '\$${therapist.consultationFee.toInt()}/session',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF0E365E),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            TherapistDetailScreen(therapist: therapist),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00BFA5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 8,
                    ),
                  ),
                  child: const Text(
                    'Select Therapist',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStarRating(double rating) {
    return Row(
      children: List.generate(5, (index) {
        if (index < rating.floor()) {
          return const Icon(
            Icons.star_rounded,
            color: Color(0xFFFFC107),
            size: 16,
          );
        } else if (index == rating.floor() && rating % 1 > 0) {
          return const Icon(
            Icons.star_half_rounded,
            color: Color(0xFFFFC107),
            size: 16,
          );
        } else {
          return const Icon(
            Icons.star_outline_rounded,
            color: Color(0xFFE0E0E0),
            size: 16,
          );
        }
      }),
    );
  }

  Widget _buildInfoChip({required IconData icon, required String text}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFE3F2FD),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: const Color(0xFF0E365E)),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF0E365E),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
