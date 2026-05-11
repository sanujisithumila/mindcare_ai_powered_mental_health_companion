import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/nav_controller.dart';
import '../../components/shared/calming_header_background.dart';
import '../../components/profile/profile_info_card.dart';
import '../../components/profile/profile_mood_history_card.dart';
import '../../components/profile/profile_session_card.dart';
import '../../components/profile/counselling_progress_card.dart';
import '../../components/profile/profile_settings_card.dart';
import '../../components/profile/profile_achievements_card.dart';
import '../../utils/localized_entities.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  static const Color primaryBlue = Color(0xFF0E365E);
  static const Color primaryTeal = Color(0xFF00897B);

  static const Color softTeal = Color(0xFF4DD0E1);

  bool _uploadingPhoto = false;
  int _photoVersion = 0;
  late final AnimationController _headerGlowCtrl;
  final GlobalKey _sessionsSectionKey = GlobalKey();
  String? _targetBookingId;

  @override
  void initState() {
    super.initState();
    _headerGlowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _headerGlowCtrl.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final request = context
        .read<NavController>()
        .consumeSessionsNavigationRequest();
    _targetBookingId = request.bookingId;
    if (request.scrollToMySessions) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _scrollToSessionsSection(),
      );
    }
  }

  Future<void> _scrollToSessionsSection() async {
    final ctx = _sessionsSectionKey.currentContext;
    if (ctx == null || !mounted) return;
    await Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      alignment: 0.08,
    );
  }

  Future<void> _refreshProfile() async {
    await context.read<UserProvider>().refreshUser();
  }

  String _getUserInitials(String? fullName) {
    if (fullName == null || fullName.isEmpty) return 'U';
    final names = fullName.split(' ');
    if (names.length >= 2) {
      return '${names[0][0]}${names[1][0]}'.toUpperCase();
    }
    return fullName[0].toUpperCase();
  }

  Future<void> _pickAndUploadImage(BuildContext context) async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 80,
    );
    if (image == null) return;
    if (!context.mounted) return;
    setState(() => _uploadingPhoto = true);
    final userProvider = context.read<UserProvider>();
    final url = await userProvider.updateProfilePhoto(File(image.path));
    if (!mounted) return;
    setState(() => _uploadingPhoto = false);
    if (url != null) {
      setState(() => _photoVersion++);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Profile Photo Updated',
            style: TextStyle(color: Color(0xFF004D40)),
          ),
          backgroundColor: Color(0xFFE0F7FA),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Failed to Upload Photo. Try again.',
            style: TextStyle(color: Colors.red),
          ),
          backgroundColor: Color(0xFFFFEBEE),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFCF5),
      body: Consumer<UserProvider>(
        builder: (context, userProvider, child) {
          if (userProvider.isLoading && userProvider.user == null) {
            return const Center(
              child: CircularProgressIndicator(color: primaryTeal),
            );
          }

          if (userProvider.user == null) {
            final hasAuthUser = FirebaseAuth.instance.currentUser != null;
            if (hasAuthUser && !userProvider.isLoading) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted && userProvider.user == null) {
                  userProvider.initializeUser();
                }
              });
            }
            if (userProvider.error != null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.person_off_outlined,
                        size: 54,
                        color: primaryBlue,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Unable to load profile',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: primaryBlue,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        userProvider.error!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _refreshProfile,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryTeal,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              );
            }
            return const Center(
              child: CircularProgressIndicator(color: primaryTeal),
            );
          }

          final user = userProvider.user!;

          return RefreshIndicator(
            onRefresh: _refreshProfile,
            color: primaryTeal,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Gradient header banner ──────────────────────────────
                  Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [primaryBlue, primaryTeal],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(32),
                        bottomRight: Radius.circular(32),
                      ),
                    ),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: SafeArea(
                            bottom: false,
                            child: CalmingHeaderBackground(
                              animation: _headerGlowCtrl,
                            ),
                          ),
                        ),
                        SafeArea(
                          bottom: false,
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(0, 16, 0, 20),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  // ── Circular avatar with camera overlay ──
                                  GestureDetector(
                                    onTap: () => _pickAndUploadImage(context),
                                    child: Stack(
                                      children: [
                                        Container(
                                          width: 90,
                                          height: 90,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: Colors.white,
                                              width: 2.5,
                                            ),
                                            color: Colors.white.withValues(
                                              alpha: 0.18,
                                            ),
                                          ),
                                          child: ClipOval(
                                            child: _uploadingPhoto
                                                ? const Center(
                                                    child:
                                                        CircularProgressIndicator(
                                                          color: Colors.white,
                                                          strokeWidth: 2,
                                                        ),
                                                  )
                                                : (user.photoUrl != null &&
                                                      user.photoUrl!.isNotEmpty)
                                                ? Image.network(
                                                    '${user.photoUrl!}?v=$_photoVersion',
                                                    key: ValueKey(
                                                      user.photoUrl,
                                                    ),
                                                    fit: BoxFit.cover,
                                                    errorBuilder:
                                                        (_, __, ___) =>
                                                            _initialsAvatar(
                                                              user.fullName,
                                                            ),
                                                  )
                                                : _initialsAvatar(
                                                    user.fullName,
                                                  ),
                                          ),
                                        ),
                                        Positioned(
                                          right: 0,
                                          bottom: 0,
                                          child: Container(
                                            width: 26,
                                            height: 26,
                                            decoration: BoxDecoration(
                                              color: primaryTeal,
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: Colors.white,
                                                width: 1.5,
                                              ),
                                            ),
                                            child: const Icon(
                                              Icons.camera_alt_rounded,
                                              size: 13,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    localizePersonName(context, user.fullName),
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    user.email,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.white.withValues(
                                        alpha: 0.75,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ProfileInfoCard(
                          primaryBlue: primaryBlue,
                          accentGreen: primaryTeal,
                        ),

                        const SizedBox(height: 20),
                        MoodHistoryCard(
                          calmPurple: primaryBlue,
                          accentGreen: primaryTeal,
                        ),

                        const SizedBox(height: 20),
                        Container(
                          key: _sessionsSectionKey,
                          child: SessionsCard(
                            calmPurple: primaryBlue,
                            accentGreen: primaryTeal,
                            primaryBlue: softTeal,
                            initialTargetBookingId: _targetBookingId,
                            onBookNew: () =>
                                context.read<NavController>().goTo(2),
                          ),
                        ),

                        const SizedBox(height: 20),
                        CounsellingProgressCard(
                          calmPurple: primaryBlue,
                          accentGreen: primaryTeal,
                        ),
                        const SizedBox(height: 20),
                        AchievementsCard(
                          calmPurple: primaryBlue,
                          accentGreen: primaryTeal,
                        ),

                        const SizedBox(height: 20),
                        SettingsCard(
                          calmPurple: primaryBlue,
                          accentGreen: primaryTeal,
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _initialsAvatar(String? fullName) {
    return Container(
      color: Colors.white.withValues(alpha: 0.25),
      child: Center(
        child: Text(
          _getUserInitials(fullName),
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
