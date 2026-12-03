import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../constants/cloudinary_config.dart';

/// Handles compressed image uploads to Cloudinary and URL transformations.
class CloudinaryService {
  static const String _uploadSegment = '/image/upload/';

  /// Uploads [imageFile] to Cloudinary and returns the hosted `secure_url`.
  Future<String> uploadImage(
    XFile imageFile, {
    String? folder,
  }) async {
    final bytes = await imageFile.readAsBytes();
    final fileName = imageFile.name.isNotEmpty
        ? imageFile.name
        : 'upload_${DateTime.now().millisecondsSinceEpoch}.jpg';

    final request = http.MultipartRequest(
      'POST',
      Uri.parse(CloudinaryConfig.imageUploadUrl),
    )
      ..fields['upload_preset'] = CloudinaryConfig.uploadPreset
      ..fields['folder'] = folder ?? CloudinaryConfig.folderName
      ..files.add(
        http.MultipartFile.fromBytes('file', bytes, filename: fileName),
      );

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Cloudinary upload failed (${response.statusCode}): ${response.body}',
      );
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final secureUrl = decoded['secure_url'] as String?;
    if (secureUrl == null || secureUrl.isEmpty) {
      throw Exception('Cloudinary response missing secure_url.');
    }
    return secureUrl;
  }

  /// Strips Cloudinary compression/resize transforms to resolve the original URL.
  static String getOriginalImageUrl(String imageUrl) {
    final trimmed = imageUrl.trim();
    final uploadIdx = trimmed.indexOf(_uploadSegment);
    if (uploadIdx == -1) return trimmed;

    final prefix = trimmed.substring(0, uploadIdx + _uploadSegment.length);
    final suffix = trimmed.substring(uploadIdx + _uploadSegment.length);
    final segments = suffix.split('/');
    if (segments.length <= 1) return trimmed;

    final versionIdx = segments.indexWhere(_isVersionSegment);
    if (versionIdx > 0) {
      return '$prefix${segments.sublist(versionIdx).join('/')}';
    }
    if (versionIdx == -1 && _looksLikeTransform(segments.first)) {
      return '$prefix${segments.sublist(1).join('/')}';
    }
    return trimmed;
  }

  /// Builds a compressed/resized Cloudinary delivery URL from [imageUrl].
  static String getCompressedImageUrl(
    String imageUrl, {
    int? width,
    int? height,
    String quality = 'auto',
    String format = 'auto',
  }) {
    final originalUrl = getOriginalImageUrl(imageUrl);
    final uploadIdx = originalUrl.indexOf(_uploadSegment);
    if (uploadIdx == -1) return originalUrl;

    final transforms = <String>[
      'f_$format',
      'q_$quality',
      if (width != null) 'w_$width',
      if (height != null) 'h_$height',
      if (width != null || height != null) 'c_limit',
    ].join(',');

    final prefix = originalUrl.substring(0, uploadIdx + _uploadSegment.length);
    final suffix = originalUrl.substring(uploadIdx + _uploadSegment.length);
    return '$prefix$transforms/$suffix';
  }

  static bool _isVersionSegment(String segment) {
    return RegExp(r'^v\d+$').hasMatch(segment);
  }

  static bool _looksLikeTransform(String segment) {
    return segment.contains(',') ||
        RegExp(r'^[a-z]{1,3}_[a-zA-Z0-9:.]+$').hasMatch(segment);
  }
}
