import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_config.dart';
import 'auth_service.dart';

/// Reads the class-wide insights for the teacher dashboard.
class TeacherService {
  static Future<Map<String, dynamic>> overview() => _get('/api/teacher/overview');

  static Future<Map<String, dynamic>> student(int id) => _get('/api/teacher/students/$id');

  static Future<Map<String, dynamic>> _get(String path) async {
    http.Response r;
    try {
      r = await http
          .get(Uri.parse('${ApiConfig.baseUrl}$path'), headers: AuthService.authHeaders())
          .timeout(const Duration(seconds: 15));
    } catch (_) {
      throw Exception('Cannot reach the server. Is the backend running (npm start)?');
    }
    final Map<String, dynamic> data;
    try {
      data = jsonDecode(r.body) as Map<String, dynamic>;
    } catch (_) {
      throw Exception('The server sent an unexpected reply (HTTP ${r.statusCode}). Restart it with npm start.');
    }
    if (data['success'] != true) {
      throw Exception((data['message'] ?? 'Something went wrong.') as String);
    }
    return data;
  }
}

/// "1h 05m", "12m", "40s"
String formatDuration(num seconds) {
  final s = seconds.round();
  if (s < 60) return '${s}s';
  final m = s ~/ 60;
  if (m < 60) return '${m}m';
  final h = m ~/ 60;
  return '${h}h ${(m % 60).toString().padLeft(2, '0')}m';
}

/// "just now", "5m ago", "3h ago", "2d ago", "never"
String timeAgo(num? epochMs) {
  if (epochMs == null) return 'never';
  final d = DateTime.now().difference(DateTime.fromMillisecondsSinceEpoch(epochMs.toInt()));
  if (d.inMinutes < 2) return 'just now';
  if (d.inHours < 1) return '${d.inMinutes}m ago';
  if (d.inDays < 1) return '${d.inHours}h ago';
  if (d.inDays < 30) return '${d.inDays}d ago';
  return '${d.inDays ~/ 30}mo ago';
}
