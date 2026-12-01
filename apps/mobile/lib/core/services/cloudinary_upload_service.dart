import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../constants/cloudinary_constants.dart';

class CloudinaryUploadService {
  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 30),
    ),
  );

  Future<String> uploadTerrainImage({
    required Uint8List bytes,
    required String fileName,
  }) async {
    if (!CloudinaryConstants.isConfigured) {
      throw 'Configuration Cloudinary manquante. Verifie le cloud name et l upload preset.';
    }

    try {
      final payload = <String, dynamic>{
        'file': MultipartFile.fromBytes(
          bytes,
          filename: _safeFileName(fileName),
        ),
        'upload_preset': CloudinaryConstants.uploadPreset,
      };

      final folder = CloudinaryConstants.folder.trim();
      if (folder.isNotEmpty) {
        payload['folder'] = folder;
      }

      final response = await _dio.post(
        CloudinaryConstants.uploadUrl,
        data: FormData.fromMap(payload),
      );

      final data = response.data;
      if (data is Map<String, dynamic>) {
        final secureUrl = data['secure_url']?.toString();
        if (secureUrl != null && secureUrl.isNotEmpty) {
          return secureUrl;
        }
      }

      throw 'Cloudinary n a pas retourne d URL image';
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map<String, dynamic>) {
        final message = data['error'] is Map<String, dynamic>
            ? data['error']['message']?.toString()
            : data['message']?.toString();
        if (message != null && message.isNotEmpty) {
          throw 'Upload Cloudinary impossible: $message';
        }
      }
      throw 'Upload Cloudinary impossible';
    }
  }

  String _safeFileName(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return 'terrain.jpg';
    return trimmed.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
  }
}
