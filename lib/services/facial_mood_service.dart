import 'dart:io';
import 'dart:ui' show Rect;

import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:image_picker/image_picker.dart';

/// Result of a facial mood detection scan.
class FacialMoodResult {
  /// Mood rating 1–5.
  final int rating;

  /// Human-readable mood label (matches MoodProvider labels).
  final String label;

  /// Raw smiling probability [0.0 – 1.0] returned by ML Kit.
  final double smilingProbability;

  const FacialMoodResult({
    required this.rating,
    required this.label,
    required this.smilingProbability,
  });
}

/// Lightweight on-device facial mood detector.
///
/// Uses the front camera via [ImagePicker] and Google ML Kit Face Detection
/// with classification enabled to read [Face.smilingProbability].
/// The probability is mapped to a 1–5 rating and a matching label.
class FacialMoodService {
  static final FacialMoodService _instance = FacialMoodService._internal();
  factory FacialMoodService() => _instance;
  FacialMoodService._internal();

  final ImagePicker _picker = ImagePicker();

  // ── Public API ────────────────────────────────────────────────────────────

  /// Captures a front-camera photo and returns a [FacialMoodResult].
  ///
  /// Returns `null` if:
  ///  - the user cancelled the camera,
  ///  - no face is detected, or
  ///  - ML Kit cannot determine smile probability.
  Future<FacialMoodResult?> detect() async {
    // 1. Open front camera.
    final XFile? photo = await _picker.pickImage(
      source: ImageSource.camera,
      preferredCameraDevice: CameraDevice.front,
      imageQuality: 85,
      maxWidth: 1280,
    );
    if (photo == null) return null;

    // 2. Run ML Kit face detection with smile classification.
    final detector = FaceDetector(
      options: FaceDetectorOptions(
        enableClassification: true, // required for smilingProbability
        performanceMode: FaceDetectorMode.accurate,
      ),
    );

    try {
      final inputImage = InputImage.fromFilePath(photo.path);
      final List<Face> faces = await detector.processImage(inputImage);

      if (faces.isEmpty) return null;

      // Pick the largest face (closest to camera).
      final face = faces.reduce(
        (a, b) => _area(a.boundingBox) >= _area(b.boundingBox) ? a : b,
      );

      final double? smileProbability = face.smilingProbability;
      if (smileProbability == null) return null;

      final mapped = _mapToMood(smileProbability);
      return FacialMoodResult(
        rating: mapped.$1,
        label: mapped.$2,
        smilingProbability: smileProbability,
      );
    } finally {
      detector.close();
      // Clean up the temp file captured by image_picker.
      try {
        await File(photo.path).delete();
      } catch (_) {}
    }
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  double _area(Rect r) => r.width * r.height;

  /// Maps smiling probability to (rating, label).
  ///
  /// Thresholds are calibrated so natural resting faces land at Neutral (3)
  /// while a broad smile reaches Excellent (5).
  ///
  /// | Probability  | Rating | Label     |
  /// |--------------|--------|-----------|
  /// | ≥ 0.72       |   5    | Excellent |
  /// | 0.45 – 0.72  |   4    | Good      |
  /// | 0.22 – 0.45  |   3    | Neutral   |
  /// | 0.10 – 0.22  |   2    | Low       |
  /// | < 0.10       |   1    | Very Low  |
  (int, String) _mapToMood(double p) {
    if (p >= 0.72) return (5, 'Excellent');
    if (p >= 0.45) return (4, 'Good');
    if (p >= 0.22) return (3, 'Neutral');
    if (p >= 0.10) return (2, 'Low');
    return (1, 'Very Low');
  }
}
