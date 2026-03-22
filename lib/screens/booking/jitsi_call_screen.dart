// ============================================================================
// JitsiCallScreen
// Launches a Jitsi Meet in-app video call between the user and counsellor.
//
// Jitsi Meet is completely free and open-source — no API key required.
// Uses meet.jit.si public server (or configure a self-hosted 8x8.vc server).
//
// Usage: Navigator.push → JitsiCallScreen(roomId: id, counselorName: name)
// ============================================================================

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';

class JitsiCallScreen extends StatefulWidget {
  final String roomId;
  final String counselorName;

  const JitsiCallScreen({
    super.key,
    required this.roomId,
    required this.counselorName,
  });

  @override
  State<JitsiCallScreen> createState() => _JitsiCallScreenState();
}

class _JitsiCallScreenState extends State<JitsiCallScreen> {
  String? _error;
  bool _isJoining = false;
  bool _didExit = false;

  String _normalizeRoomId(String input) {
    return input.trim().replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '');
  }

  @override
  void initState() {
    super.initState();
    _joinMeeting();
  }

  Future<void> _joinMeeting() async {
    if (_isJoining || _didExit) return;
    setState(() {
      _isJoining = true;
      _error = null;
    });

    final granted = await _ensurePermissions();
    if (!granted) {
      if (!mounted) return;
      setState(() {
        _isJoining = false;
        _error =
            'Camera and microphone permissions are required to join the meeting.';
      });
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    final displayName =
        user?.displayName ?? user?.email?.split('@').first ?? 'User';
    final email = user?.email ?? '';
    final roomId = _normalizeRoomId(widget.roomId);

    if (roomId.isEmpty) {
      if (!mounted) return;
      setState(() {
        _isJoining = false;
        _error = 'Invalid meeting room. Please try joining again.';
      });
      return;
    }

    try {
      final meetingUrl = Uri.https('meet.jit.si', '/$roomId', {
        'userInfo.displayName': displayName,
        if (email.isNotEmpty) 'userInfo.email': email,
        'config.prejoinPageEnabled': 'false',
      });

      final launched = await launchUrl(
        meetingUrl,
        mode: LaunchMode.externalApplication,
      );

      if (!launched) {
        throw Exception('Could not open meeting link.');
      }

      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Failed to join session: $e';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isJoining = false;
        });
      }
    }
  }

  Future<bool> _ensurePermissions() async {
    final camera = await Permission.camera.request();
    final mic = await Permission.microphone.request();
    return camera.isGranted && mic.isGranted;
  }

  @override
  void dispose() {
    _didExit = true;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E365E),
      body: SafeArea(
        child: Center(
          child: _error != null ? _buildErrorState() : _buildJoiningState(),
        ),
      ),
    );
  }

  Widget _buildJoiningState() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.videocam_rounded,
            color: Colors.white,
            size: 40,
          ),
        ),
        const SizedBox(height: 24),
        const CircularProgressIndicator(color: Color(0xFF00BFA5)),
        const SizedBox(height: 20),
        const Text(
          'Connecting to your session…',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Session with ${widget.counselorName}',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.7),
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 40),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(
            'Cancel',
            style: TextStyle(color: Colors.white54, fontSize: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildErrorState() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: Colors.redAccent,
            size: 64,
          ),
          const SizedBox(height: 20),
          const Text(
            'Could not join session',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _error ?? 'An unknown error occurred.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 13,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _error = null;
              });
              _joinMeeting();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00BFA5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
            ),
            child: const Text('Retry', style: TextStyle(color: Colors.white)),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(
              'Go Back',
              style: TextStyle(color: Colors.white54),
            ),
          ),
        ],
      ),
    );
  }
}
