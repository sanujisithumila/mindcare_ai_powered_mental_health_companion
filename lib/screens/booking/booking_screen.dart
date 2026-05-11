import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mindcare_ai_powered_mental_health_companion/l10n/app_localizations.dart';
import '../../models/therapist_model.dart';
import 'booking_sessions_screen.dart';
import 'therapist_detail_screen.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  static const Color _navy = Color(0xFF0E365E);
  static const Color _teal = Color(0xFF00BFA5);
  static const Color _lightCyan = Color(0xFFD9F7FF);

  List<Therapist> _counselors = [];
  List<Therapist> _filtered = [];
  bool _loading = true;
  String _searchQuery = '';
  String _selectedSpec = 'All';
  final TextEditingController _searchCtrl = TextEditingController();

  List<String> _specs = ['All'];

  @override
  void initState() {
    super.initState();
    _loadCounselors();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadCounselors() async {
    setState(() => _loading = true);
    try {
      final snap = await FirebaseFirestore.instance
          .collection('counselors')
          .where('isVerified', isEqualTo: true)
          .get();

      final list = snap.docs
          .map((d) => Therapist.fromMap({'id': d.id, ...d.data()}))
          .toList();

      final specs = {'All', ...list.map((t) => t.specialization)};

      if (mounted) {
        setState(() {
          _counselors = list;
          _specs = specs.toList();
          _loading = false;
          _applyFilters();
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _applyFilters() {
    setState(() {
      _filtered = _counselors.where((c) {
        final displayName = _localizedCounselorName(c);
        final displaySpec = _localizedCounselorSpecialization(c);
        final displayDescription = _localizedCounselorDescription(c);
        final displayLanguages = _localizedCounselorLanguages(c).join(' ');
        final matchesSearch =
            _searchQuery.isEmpty ||
            displayName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            displaySpec.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            displayDescription
                .toLowerCase()
                .contains(_searchQuery.toLowerCase()) ||
            displayLanguages.toLowerCase().contains(_searchQuery.toLowerCase());
        final matchesSpec =
            _selectedSpec == 'All' || c.specialization == _selectedSpec;
        return matchesSearch && matchesSpec;
      }).toList();
    });
  }

  String _localizedCounselorName(Therapist counselor) {
    final lang = Localizations.localeOf(context).languageCode;
    if (lang == 'si' && counselor.nameSi.trim().isNotEmpty) {
      return counselor.nameSi.trim();
    }
    if (lang == 'ta' && counselor.nameTa.trim().isNotEmpty) {
      return counselor.nameTa.trim();
    }
    return counselor.name;
  }

  String _localizedCounselorSpecialization(Therapist counselor) {
    final lang = Localizations.localeOf(context).languageCode;
    if (lang == 'si' && counselor.specializationSi.trim().isNotEmpty) {
      return counselor.specializationSi.trim();
    }
    if (lang == 'ta' && counselor.specializationTa.trim().isNotEmpty) {
      return counselor.specializationTa.trim();
    }
    return counselor.specialization;
  }

  List<String> _localizedCounselorLanguages(Therapist counselor) {
    final lang = Localizations.localeOf(context).languageCode;
    if (lang == 'si' && counselor.languagesSi.isNotEmpty) {
      return counselor.languagesSi;
    }
    if (lang == 'ta' && counselor.languagesTa.isNotEmpty) {
      return counselor.languagesTa;
    }
    return counselor.languages;
  }

  String _localizedCounselorDescription(Therapist counselor) {
    final lang = Localizations.localeOf(context).languageCode;
    if (lang == 'si' && counselor.descriptionSi.trim().isNotEmpty) {
      return counselor.descriptionSi.trim();
    }
    if (lang == 'ta' && counselor.descriptionTa.trim().isNotEmpty) {
      return counselor.descriptionTa.trim();
    }
    return counselor.description;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFFFFFCF5),
      body: Column(
        children: [
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/Booking.jpeg'),
                fit: BoxFit.cover,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(22),
                bottomRight: Radius.circular(22),
              ),
            ),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(22),
                  bottomRight: Radius.circular(22),
                ),
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withValues(alpha: 0.30),
                    Colors.black.withValues(alpha: 0.15),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l.counselorBookingTitle,
                              textAlign: TextAlign.left,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const BookingSessionsScreen(),
                                ),
                              );
                            },
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(alpha: 0.2),
                              ),
                              child: const Icon(
                                Icons.calendar_month_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        height: 42,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: TextField(
                          controller: _searchCtrl,
                          onChanged: (v) {
                            _searchQuery = v;
                            _applyFilters();
                          },
                          style: const TextStyle(color: _navy, fontSize: 14),
                          decoration: InputDecoration(
                            hintText: l.bookingSearchHint,
                            hintStyle: const TextStyle(
                              color: Color(0xFF8090A0),
                              fontSize: 13,
                            ),
                            prefixIcon: const Icon(
                              Icons.search,
                              color: _navy,
                              size: 20,
                            ),
                            suffixIcon: _searchQuery.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(
                                      Icons.clear,
                                      color: Color(0xFF8090A0),
                                      size: 18,
                                    ),
                                    onPressed: () {
                                      _searchCtrl.clear();
                                      _searchQuery = '';
                                      _applyFilters();
                                    },
                                  )
                                : null,
                            border: InputBorder.none,
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 10),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: _teal))
                : RefreshIndicator(
                    onRefresh: _loadCounselors,
                    color: _teal,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                      children: [
                        _buildSpecFilter(),
                        const SizedBox(height: 12),
                        Text(
                          '${_filtered.length} ${l.counselorsFoundLabel}',
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                        const SizedBox(height: 10),
                        if (_filtered.isEmpty)
                          _buildEmptyState()
                        else
                          ...List.generate(
                            _filtered.length,
                            (i) => _CounselorCard(
                              cardIndex: i,
                              counselor: _filtered[i],
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => TherapistDetailScreen(
                                    therapist: _filtered[i],
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpecFilter() {
    return SizedBox(
      height: 34,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: _specs.map((spec) {
          final selected = spec == _selectedSpec;
          return GestureDetector(
            onTap: () {
              _selectedSpec = spec;
              _applyFilters();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: selected
                    ? const Color(0xFF8CDCCB)
                    : (spec == 'All' ? _lightCyan : const Color(0xFFE8F8F5)),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: selected
                      ? const Color(0xFF47B9A8)
                      : const Color(0xFFBDE9E0),
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0E365E).withValues(alpha: 0.07),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                _specLabel(spec),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: selected ? _navy : const Color(0xFF2A5A7A),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  String _specLabel(String spec) {
    if (spec == 'All') return AppLocalizations.of(context)!.all;
    Therapist? match;
    for (final counselor in _counselors) {
      if (counselor.specialization == spec) {
        match = counselor;
        break;
      }
    }
    if (match == null) return spec;
    final lang = Localizations.localeOf(context).languageCode;
    if (lang == 'si' && match.specializationSi.trim().isNotEmpty) {
      return match.specializationSi.trim();
    }
    if (lang == 'ta' && match.specializationTa.trim().isNotEmpty) {
      return match.specializationTa.trim();
    }
    return spec;
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: Column(
        children: [
          Icon(
            Icons.person_search_rounded,
            size: 64,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context)!.noCounselorsFound,
            style: TextStyle(fontSize: 16, color: Colors.grey.shade500),
          ),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context)!.tryDifferentSearchOrFilter,
            style: TextStyle(fontSize: 13, color: Colors.grey.shade400),
          ),
        ],
      ),
    );
  }
}

class _CounselorCard extends StatelessWidget {
  final Therapist counselor;
  final VoidCallback onTap;
  final int cardIndex;

  const _CounselorCard({
    required this.counselor,
    required this.onTap,
    required this.cardIndex,
  });

  static const List<List<Color>> _palettes = [
    [Color(0xFFF0FFFB), Color(0xFFE3F8F3), Color(0xFF2B8D7F)],
    [Color(0xFFF1F8FF), Color(0xFFE2F1FF), Color(0xFF2D79C4)],
    [Color(0xFFF2FBFF), Color(0xFFE7F8FF), Color(0xFF2E8FA9)],
    [Color(0xFFF4FFFC), Color(0xFFEAFBF6), Color(0xFF339D8E)],
  ];

  static const Color _navy = Color(0xFF0E365E);
  static const Color _teal = Color(0xFF00BFA5);

  String _localizedCounselorName(BuildContext context, Therapist counselor) {
    final lang = Localizations.localeOf(context).languageCode;
    if (lang == 'si' && counselor.nameSi.trim().isNotEmpty) {
      return counselor.nameSi.trim();
    }
    if (lang == 'ta' && counselor.nameTa.trim().isNotEmpty) {
      return counselor.nameTa.trim();
    }
    return counselor.name;
  }

  String _localizedCounselorSpecialization(
    BuildContext context,
    Therapist counselor,
  ) {
    final lang = Localizations.localeOf(context).languageCode;
    if (lang == 'si' && counselor.specializationSi.trim().isNotEmpty) {
      return counselor.specializationSi.trim();
    }
    if (lang == 'ta' && counselor.specializationTa.trim().isNotEmpty) {
      return counselor.specializationTa.trim();
    }
    return counselor.specialization;
  }

  List<String> _localizedCounselorLanguages(
    BuildContext context,
    Therapist counselor,
  ) {
    final lang = Localizations.localeOf(context).languageCode;
    if (lang == 'si' && counselor.languagesSi.isNotEmpty) {
      return counselor.languagesSi;
    }
    if (lang == 'ta' && counselor.languagesTa.isNotEmpty) {
      return counselor.languagesTa;
    }
    return counselor.languages;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final counselorName = _localizedCounselorName(context, counselor);
    final counselorSpec = _localizedCounselorSpecialization(context, counselor);
    final palette = _palettes[cardIndex % _palettes.length];
    final cardTop = palette[0];
    final cardBottom = palette[1];
    final cardAccent = palette[2];

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [cardTop, cardBottom],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: cardAccent.withValues(alpha: 0.25)),
        boxShadow: [
          BoxShadow(
            color: cardAccent.withValues(alpha: 0.12),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildAvatar(),
                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Name + verified badge
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              counselorName,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: _navy,
                              ),
                            ),
                          ),
                          if (counselor.isVerified)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE0F7FA),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.verified_rounded,
                                    color: _teal,
                                    size: 13,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    l.verifiedLabel,
                                    style: TextStyle(
                                      color: _teal,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          const SizedBox(width: 6),
                        ],
                      ),
                      const SizedBox(height: 3),

                      // Specialisation
                      Text(
                        counselorSpec,
                        style: const TextStyle(
                          fontSize: 13,
                          color: _teal,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),

                      // License number (from Firestore)
                      if (counselor.licenseNumber.isNotEmpty)
                        Text(
                          '${l.licenseShortLabel}: ${counselor.licenseNumber}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                        ),
                      const SizedBox(height: 6),

                      // Rating + reviews
                      StreamBuilder<DocumentSnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('counselors')
                            .doc(counselor.id)
                            .snapshots(),
                        builder: (ctx, snap) {
                          double liveRating = counselor.rating;
                          int liveReviews = counselor.reviews;
                          if (snap.hasData && snap.data!.exists) {
                            final d = snap.data!.data() as Map<String, dynamic>;
                            liveRating = (d['rating'] ?? counselor.rating)
                                .toDouble();
                            liveReviews = (d['reviews'] ?? counselor.reviews)
                                .toInt();
                          }
                          return Row(
                            children: [
                              _buildStars(liveRating),
                              const SizedBox(width: 5),
                              Text(
                                liveRating > 0 ? '$liveRating' : l.newLabel,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: _navy,
                                ),
                              ),
                              if (liveReviews > 0) ...[
                                const SizedBox(width: 4),
                                Text(
                                  '($liveReviews)',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 8),

                      // Stats row: experience + languages
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          _chip(
                            Icons.work_outline_rounded,
                            '${counselor.experience} ${l.yearsShortLabel}',
                          ),
                          _chip(
                            Icons.language_rounded,
                            _localizedCounselorLanguages(context, counselor)
                                .take(2)
                                .join(', '),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.78),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(18),
                bottomRight: Radius.circular(18),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.perSessionLabel,
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                    Text(
                      'LKR ${counselor.consultationFee.round()}',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: _navy,
                      ),
                    ),
                  ],
                ),
                ElevatedButton(
                  onPressed: onTap,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _teal,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 10,
                    ),
                    elevation: 0,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l.bookNow,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.arrow_forward_rounded, size: 16),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar() {
    final initials = counselor.name
        .split(' ')
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0])
        .join();

    return Stack(
      children: [
        Container(
          width: 68,
          height: 68,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: const LinearGradient(
              colors: [_navy, Color(0xFF1A6891)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: counselor.imageUrl.isNotEmpty
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.network(
                    counselor.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _initialsWidget(initials),
                  ),
                )
              : _initialsWidget(initials),
        ),
        if (counselor.isVerified)
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: 20,
              height: 20,
              decoration: const BoxDecoration(
                color: _teal,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                size: 13,
                color: Colors.white,
              ),
            ),
          ),
      ],
    );
  }

  Widget _initialsWidget(String initials) => Center(
    child: Text(
      initials,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 22,
        fontWeight: FontWeight.bold,
      ),
    ),
  );

  Widget _buildStars(double rating) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        if (i < rating.floor()) {
          return const Icon(
            Icons.star_rounded,
            color: Color(0xFFFFC107),
            size: 14,
          );
        } else if (i == rating.floor() && rating % 1 >= 0.5) {
          return const Icon(
            Icons.star_half_rounded,
            color: Color(0xFFFFC107),
            size: 14,
          );
        }
        return const Icon(
          Icons.star_outline_rounded,
          color: Color(0xFFE0E0E0),
          size: 14,
        );
      }),
    );
  }

  Widget _chip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF2F7),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: _navy),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(fontSize: 11, color: _navy)),
        ],
      ),
    );
  }
}
