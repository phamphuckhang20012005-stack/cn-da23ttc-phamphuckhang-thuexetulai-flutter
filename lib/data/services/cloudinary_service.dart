import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class CloudinaryService {
  static const String cloudName = 'p75jxdum';
  static const String uploadPreset = 'dacn_thuexe';

  /// Upload 1 ảnh lên Cloudinary và trả về đường dẫn HTTPS (secure_url)
  static Future<String?> uploadImage(
    File imageFile, {
    String folder = 'general',
  }) async {
    try {
      final uri = Uri.parse(
        'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
      );
      final request = http.MultipartRequest('POST', uri)
        ..fields['upload_preset'] = uploadPreset
        ..fields['folder'] = folder
        ..files.add(await http.MultipartFile.fromPath('file', imageFile.path));

      final response = await request.send();
      final resStr = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        final data = jsonDecode(resStr);
        return data['secure_url'] as String?;
      } else {
        debugPrint('Cloudinary upload failed (${response.statusCode}): $resStr');
        return null;
      }
    } catch (e) {
      debugPrint('Cloudinary upload error: $e');
      return null;
    }
  }

  /// Upload nhiều ảnh cùng lúc (dùng cho ảnh xe, ảnh bàn giao, ảnh sự cố)
  static Future<List<String>> uploadMultipleImages(
    List<File> imageFiles, {
    String folder = 'general',
  }) async {
    final List<String> urls = [];
    for (final file in imageFiles) {
      final url = await uploadImage(file, folder: folder);
      if (url != null) {
        urls.add(url);
      }
    }
    return urls;
  }
}
