import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'api_service.dart';

class OcrException implements Exception {
  final String message;
  OcrException(this.message);
  @override
  String toString() => message;
}

/// Sends a screenshot to YOUR backend (/ocr), which reads the text.
/// Works on Chrome and on phones. The image is not stored by the server.
class OcrService {
  OcrService._();

  static Future<String> extractText(Uint8List bytes, String filename) async {
    try {
      final req =
          http.MultipartRequest('POST', Uri.parse('${ApiService.baseUrl}/ocr'))
            ..files.add(
              http.MultipartFile.fromBytes(
                'file',
                bytes,
                filename: filename.isEmpty ? 'screenshot.png' : filename,
              ),
            );
      final streamed = await req.send().timeout(const Duration(seconds: 40));
      final res = await http.Response.fromStream(streamed);

      if (res.statusCode == 200) {
        final j =
            jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
        return (j['text'] as String?) ?? '';
      }
      var detail = 'Could not read the image. Try another screenshot.';
      try {
        detail =
            (jsonDecode(utf8.decode(res.bodyBytes)) as Map)['detail']
                as String? ??
            detail;
      } catch (_) {}
      throw OcrException(detail);
    } on OcrException {
      rethrow;
    } on TimeoutException {
      throw OcrException(
        'Reading the image took too long. Try a smaller screenshot.',
      );
    } catch (_) {
      throw OcrException(
        'Cannot reach the server. Start the backend to read screenshots.',
      );
    }
  }
}
