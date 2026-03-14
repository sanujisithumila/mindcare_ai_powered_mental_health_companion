// ============================================================================
// components/index.dart
// Barrel export file — import this single file to access any component.
//
// Feature-based directory structure:
//   shared/     — app-wide reusable widgets (navbar, detectors, dialogs)
//   auth/       — authentication-specific widgets
//   home/       — home screen widgets (header, mood, insight, action cards)
//   profile/    — profile screen cards
//   journal/    — journal entry components
//   tracking/   — mood tracking, trend graph, question cards
//   assessment/ — questionnaire and rating dialogs
//   resources/  — resource/video card widgets
// ============================================================================

// ── Shared ────────────────────────────────────────────────────────────────────
export 'shared/activity_detector.dart';
export 'shared/custom_navbar.dart';
export 'shared/rating_guide_dialog.dart';

// ── Auth ──────────────────────────────────────────────────────────────────────
export 'auth/password_strength_indicator.dart';

// ── Home ──────────────────────────────────────────────────────────────────────
export 'home/action_cards.dart';
export 'home/header_section.dart';
export 'home/mood_selector.dart';
export 'home/personalized_insight_card.dart';
export 'home/quick_wellness_cards.dart';

// ── Profile ───────────────────────────────────────────────────────────────────
export 'profile/profile_achievements_card.dart';
export 'profile/profile_info_card.dart';
export 'profile/profile_mood_history_card.dart';
export 'profile/profile_session_card.dart';
export 'profile/profile_settings_card.dart';

// ── Journal ───────────────────────────────────────────────────────────────────
export 'journal/daily_journal_card.dart';

// ── Tracking ──────────────────────────────────────────────────────────────────
export 'tracking/question_card.dart';
export 'tracking/tracking_card.dart';
export 'tracking/weekly_trend_graph.dart';

// ── Assessment ────────────────────────────────────────────────────────────────
export 'assessment/questionnaire_dialog.dart';

// ── Resources ─────────────────────────────────────────────────────────────────
export 'resources/video_card.dart';
