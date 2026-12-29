import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import '../../loi/hang_so/hang_so_ung_dung.dart';

class DichVuCloudinary {
  static const String cloudName = HangSoUngDung.cloudinaryCloudName;
  static const String uploadPreset = HangSoUngDung.cloudinaryUploadPreset;

  /// Upload ảnh từ bytes (chạy mượt trên cả Android, iOS và Flutter Web)
  static Future<String?> taiLenBytes(
    Uint8List bytes, {
    String filename = 'upload.jpg',
    String folder = 'general',
  }) async {
    try {
      final uri = Uri.parse(
        'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
      );
      final request = http.MultipartRequest('POST', uri)
        ..fields['upload_preset'] = uploadPreset
        ..fields['folder'] = folder
        ..files.add(
          http.MultipartFile.fromBytes('file', bytes, filename: filename),
        );

      final response = await request.send();
      final resStr = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        final data = jsonDecode(resStr) as Map<String, dynamic>;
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

  /// Upload 1 XFile lên Cloudinary và trả về secure_url
  static Future<String?> taiLenXFile(
    XFile file, {
    String folder = 'general',
  }) async {
    final bytes = await file.readAsBytes();
    final name = file.name.isNotEmpty ? file.name : 'image.jpg';
    return taiLenBytes(bytes, filename: name, folder: folder);
  }

  /// Upload nhiều XFile cùng lúc
  static Future<List<String>> taiLenNhieuXFile(
    List<XFile> files, {
    String folder = 'general',
  }) async {
    final List<String> urls = [];
    for (final file in files) {
      final url = await taiLenXFile(file, folder: folder);
      if (url != null) {
        urls.add(url);
      }
    }
    return urls;
  }
}
