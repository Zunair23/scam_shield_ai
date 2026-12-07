import '../models/scan_result.dart';
import 'api_service.dart';
import 'local_analyzer.dart';

/// Tries the AI server first (trained models). If the server is off or
/// unreachable, falls back to the basic on-device rules so the app never breaks.
class AnalysisService {
  AnalysisService._();

  static Future<ScanResult> analyze(String content) async {
    try {
      return await ApiService.analyze(content);
    } catch (_) {
      return LocalAnalyzer.analyze(content); // source = 'on-device'
    }
  }
}
