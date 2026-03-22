// ============================================================================
// CloudinaryService
// Handles image uploads to Cloudinary using unsigned upload preset.
// Security: Uses upload preset (no API secret on client) — server-safe.
// Cloud Name: loaded from .env
// Upload Preset: loaded from .env (unsigned preset configured in Cloudinary dashboard)
// ============================================================================

import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class CloudinaryService {
  static final CloudinaryService _instance = CloudinaryService._internal();
  factory CloudinaryService() => _instance;
  CloudinaryService._internal();

  // Loaded from .env — never expose in source control
  String get _cloudName => dotenv.env['CLOUDINARY_CLOUD_NAME'] ?? '';
  String get _uploadPreset => dotenv.env['CLOUDINARY_UPLOAD_PRESET'] ?? '';

  String get _uploadUrl =>
      'https://api.cloudinary.com/v1_1/$_cloudName/image/upload';

  // ──────────────────────────────────────────────────────────────────────────
  // Upload image from local file path
  // Returns the secure URL of the uploaded image, or null on failure.
  // ──────────────────────────────────────────────────────────────────────────
  Future<String?> uploadImage({
    required String filePath,
    String? folder,
    String? publicId,
  }) async {
    if (_cloudName.isEmpty || _uploadPreset.isEmpty) {
      debugPrint(
        '[CloudinaryService] Missing CLOUDINARY_CLOUD_NAME or '
        'CLOUDINARY_UPLOAD_PRESET in .env',
      );
      return null;
    }

    try {
      final file = File(filePath);
      if (!file.existsSync()) {
        debugPrint('[CloudinaryService] File not found: $filePath');
        return null;
      }

      final request = http.MultipartRequest('POST', Uri.parse(_uploadUrl));

      request.fields['upload_preset'] = _uploadPreset;
      if (folder != null) request.fields['folder'] = folder;
      if (publicId != null) request.fields['public_id'] = publicId;

      request.files.add(await http.MultipartFile.fromPath('file', filePath));

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        final data = jsonDecode(responseBody) as Map<String, dynamic>;
        final secureUrl = data['secure_url'] as String?;
        debugPrint('[CloudinaryService] Upload success: $secureUrl');
        return secureUrl;
      } else {
        debugPrint(
          '[CloudinaryService] Upload failed (${response.statusCode}): $responseBody',
        );
        return null;
      }
    } catch (e) {
      debugPrint('[CloudinaryService] Upload error: $e');
      return null;
    }
  }

  // ──────────────────────────────────────────────────────────────────────────
  // Upload image from bytes (e.g. from image picker)
  // ──────────────────────────────────────────────────────────────────────────
  Future<String?> uploadImageBytes({
    required Uint8List bytes,
    required String fileName,
    String? folder,
    String? publicId,
  }) async {
    if (_cloudName.isEmpty || _uploadPreset.isEmpty) {
      debugPrint('[CloudinaryService] Missing env variables.');
      return null;
    }

    try {
      final request = http.MultipartRequest('POST', Uri.parse(_uploadUrl));

      request.fields['upload_preset'] = _uploadPreset;
      if (folder != null) request.fields['folder'] = folder;
      if (publicId != null) request.fields['public_id'] = publicId;

      request.files.add(
        http.MultipartFile.fromBytes('file', bytes, filename: fileName),
      );

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        final data = jsonDecode(responseBody) as Map<String, dynamic>;
        return data['secure_url'] as String?;
      } else {
        debugPrint('[CloudinaryService] Upload failed: $responseBody');
        return null;
      }
    } catch (e) {
      debugPrint('[CloudinaryService] Upload error: $e');
      return null;
    }
  }

  // ──────────────────────────────────────────────────────────────────────────
  // Build a transformation URL for resizing/cropping on-the-fly
  // ──────────────────────────────────────────────────────────────────────────
  String buildTransformUrl({
    required String publicId,
    int? width,
    int? height,
    String crop = 'fill',
    String quality = 'auto',
  }) {
    final transforms = <String>[
      if (width != null) 'w_$width',
      if (height != null) 'h_$height',
      'c_$crop',
      'q_$quality',
      'f_auto',
    ].join(',');

    return 'https://res.cloudinary.com/$_cloudName/image/upload/$transforms/$publicId';
  }
}
