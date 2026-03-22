// ============================================================================
// JitsiService  (replaces ZegoService)
// Manages Jitsi Meet room IDs for counselor sessions.
//
// Jitsi Meet is free and open-source — no SDK key required.
// Rooms are created on demand by joining with a unique room name.
// Server: meet.jit.si (public, free) or self-hosted 8x8.vc
// ============================================================================

class JitsiService {
  static final JitsiService _instance = JitsiService._internal();
  factory JitsiService() => _instance;
  JitsiService._internal();

  /// Public Jitsi server — free, no account needed
  static const String serverUrl = 'https://meet.jit.si';

  /// Generates a deterministic, collision-resistant room ID from a Firestore
  /// booking document ID. Both user and counsellor derive the same room ID.
  String generateRoomId(String bookingId) {
    // Prefix ensures namespace isolation; only alphanumeric + hyphens allowed
    return 'mindcare-$bookingId';
  }
}
