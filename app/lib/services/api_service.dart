import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/scan_result.dart';

/// Talks to the FastAPI backend (the one with the trained models).
/// Web-safe: no dart:io.
class ApiService {
  ApiService._();

  /// Chrome / desktop:        http://127.0.0.1:8000   (default)
  /// Android emulator:        flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
  /// Real phone (same Wi-Fi): `flutter run --dart-define=API_BASE_URL=http://<PC-IP>:8000`
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8000',
  );

  static const Duration _timeout = Duration(seconds: 8);

  /// 'email' if it looks like pasted email headers, 'link' if the whole input
  /// is one URL, otherwise 'text'.
  static String detectType(String content) {
    final t = content.trim();
    if (RegExp(
      r'^(from|subject|reply-to):',
      caseSensitive: false,
      multiLine: true,
    ).hasMatch(t)) {
      return 'email';
    }
    if (RegExp(r'^(https?://|www\.)\S+$', caseSensitive: false).hasMatch(t)) {
      return 'link';
    }
    return 'text';
  }

  /// Throws on any failure so the caller can fall back to the on-device rules.
  static Future<ScanResult> analyze(String content) async {
    final res = await http
        .post(
          Uri.parse('$baseUrl/analyze'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'type': detectType(content), 'content': content}),
        )
        .timeout(_timeout);

    if (res.statusCode != 200) {
      throw Exception('Server error ${res.statusCode}');
    }
    final json = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    return ScanResult(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      input: content,
      score: (json['score'] as num).round(),
      flags: (json['flags'] as List).map((e) => e.toString()).toList(),
      explanation: json['explanation'] as String,
      tip: json['tip'] as String,
      scannedAt: DateTime.now(),
      source: 'server',
    );
  }

  /// Sends a user correction so the model can be retrained.
  /// Only call this after the user agreed to share the message.
  static Future<bool> sendFeedback(
    String content, {
    required bool isScam,
  }) async {
    try {
      final res = await http
          .post(
            Uri.parse('$baseUrl/feedback'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'content': content,
              'correct_label': isScam ? 'scam' : 'safe',
            }),
          )
          .timeout(_timeout);
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
