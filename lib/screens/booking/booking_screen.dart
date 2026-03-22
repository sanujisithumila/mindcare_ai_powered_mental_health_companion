import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/therapist_model.dart';
import 'therapist_detail_screen.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen>
    with SingleTickerProviderStateMixin {
  static const Color _navy = Color(0xFF0E365E);
  static const Color _teal = Color(0xFF00BFA5);
  static const Color _lightCyan = Color(0xFFD9F7FF);

  List<Therapist> _counselors = [];
  List<Therapist> _filtered = [];
  bool _loading = true;
  bool _loadingFavorites = true;
  String _searchQuery = '';
  String _selectedSpec = 'All';
  final TextEditingController _searchCtrl = TextEditingController();
  late final AnimationController _headerGlowCtrl;
  Set<String> _favoriteCounselorIds = <String>{};

  List<String> _specs = ['All'];

  @override
  void initState() {
    super.initState();
    _headerGlowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);
    _loadFavorites();
    _loadCounselors();
  }

  @override
  void dispose() {
    _headerGlowCtrl.dispose();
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

  Future<void> _loadFavorites() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (!mounted) return;
      setState(() {
        _favoriteCounselorIds = <String>{};
        _loadingFavorites = false;
      });
      return;
    }

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      final data = doc.data() ?? <String, dynamic>{};
      final raw = (data['favoriteCounselors'] as List?) ?? const [];
      if (!mounted) return;
      setState(() {
        _favoriteCounselorIds = raw.map((e) => e.toString()).toSet();
        _loadingFavorites = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingFavorites = false);
    }
  }

  Future<void> _toggleFavorite(String counselorId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final isFavorite = _favoriteCounselorIds.contains(counselorId);
    setState(() {
      if (isFavorite) {
        _favoriteCounselorIds.remove(counselorId);
      } else {
        _favoriteCounselorIds.add(counselorId);
      }
    });

    try {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'favoriteCounselors': isFavorite
            ? FieldValue.arrayRemove([counselorId])
            : FieldValue.arrayUnion([counselorId]),
      }, SetOptions(merge: true));
    } catch (_) {
      if (!mounted) return;
      setState(() {
        if (isFavorite) {
          _favoriteCounselorIds.add(counselorId);
        } else {
          _favoriteCounselorIds.remove(counselorId);
        }
      });
    }
  }

  void _applyFilters() {
    setState(() {
      _filtered = _counselors.where((c) {
        final matchesSearch =
            _searchQuery.isEmpty ||
            c.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            c.specialization.toLowerCase().contains(_searchQuery.toLowerCase());
        final matchesSpec =
            _selectedSpec == 'All' || c.specialization == _selectedSpec;
        return matchesSearch && matchesSpec;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            pinned: true,
            automaticallyImplyLeading: false,
            backgroundColor: _navy,
            expandedHeight: 118,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(
                left: 16,
                bottom: 60,
                right: 16,
              ),
              centerTitle: false,
              title: const Text(
                'Counselor Booking',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [_navy, _teal],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: AnimatedBuilder(
                  animation: _headerGlowCtrl,
                  builder: (context, child) {
                    final t = _headerGlowCtrl.value;
                    return Stack(
                      children: [
                        Positioned(
                          left: -20 + (24 * t),
                          top: 6,
                          child: _floatingBubble(74, Colors.white24),
                        ),
                        Positioned(
                          right: 14,
                          top: 14 + (10 * (1 - t)),
                          child: _floatingBubble(46, Colors.white12),
                        ),
                        Positioned(
                          right: 54,
                          bottom: 10,
                          child: _floatingBubble(34, Colors.white10),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(52),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Container(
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
                      hintText: 'Search by counselor or specialization...',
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
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
        body: _loading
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
                      '${_filtered.length} counsellor${_filtered.length != 1 ? 's' : ''} found',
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
                          isFavorite: _favoriteCounselorIds.contains(
                            _filtered[i].id,
                          ),
                          favoriteDisabled: _loadingFavorites,
                          onFavoriteToggle: () =>
                              _toggleFavorite(_filtered[i].id),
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
                spec,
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
            'No counsellors found',
            style: TextStyle(fontSize: 16, color: Colors.grey.shade500),
          ),
          const SizedBox(height: 8),
          Text(
            'Try a different search or filter',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade400),
          ),
        ],
      ),
    );
  }

  Widget _floatingBubble(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _CounselorCard extends StatelessWidget {
  final Therapist counselor;
  final VoidCallback onTap;
  final VoidCallback onFavoriteToggle;
  final bool isFavorite;
  final bool favoriteDisabled;
  final int cardIndex;

  const _CounselorCard({
    required this.counselor,
    required this.onTap,
    required this.onFavoriteToggle,
    required this.isFavorite,
    this.favoriteDisabled = false,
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

  @override
  Widget build(BuildContext context) {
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
                              counselor.name,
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
                                children: const [
                                  Icon(
                                    Icons.verified_rounded,
                                    color: _teal,
                                    size: 13,
                                  ),
                                  SizedBox(width: 3),
                                  Text(
                                    'Verified',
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
                          GestureDetector(
                            onTap: favoriteDisabled ? null : onFavoriteToggle,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.75),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                isFavorite
                                    ? Icons.star_rounded
                                    : Icons.star_border_rounded,
                                color: isFavorite
                                    ? const Color(0xFFFFB300)
                                    : const Color(0xFF6B7A8A),
                                size: 18,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),

                      // Specialisation
                      Text(
                        counselor.specialization,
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
                          'Lic: ${counselor.licenseNumber}',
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
                                liveRating > 0 ? '$liveRating' : 'New',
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
                            '${counselor.experience} yrs',
                          ),
                          _chip(
                            Icons.language_rounded,
                            counselor.languages.take(2).join(', '),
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
                    const Text(
                      'Per Session',
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                    Text(
                      'Rs. 4000',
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
                        isFavorite ? 'Quick Rebook' : 'Book Now',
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
