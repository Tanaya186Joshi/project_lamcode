import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'package:http/http.dart' as http;

import '../utils/progress.dart';
import '../widgets/streak_flame.dart';
import 'analytics_service.dart';
import 'api_config.dart';
import 'tracking_service.dart';

class Student {
  final int id;
  final String username;
  final String fullName;
  final String role; // 'student' or 'teacher'

  const Student({
    required this.id,
    required this.username,
    required this.fullName,
    this.role = 'student',
  });

  bool get isTeacher => role == 'teacher';

  factory Student.fromJson(Map<String, dynamic> json) => Student(
        id: json['id'] as int,
        username: json['username'] as String,
        fullName: (json['fullName'] ?? '') as String,
        role: (json['role'] ?? 'student') as String,
      );

  String get displayName => fullName.isNotEmpty ? fullName : username;
}

class AuthResult {
  final bool success;
  final String message;

  const AuthResult(this.success, [this.message = '']);
}

/// Keeps the logged-in student + token for the running session.
class AuthService {
  static String? _token;

  /// The logged-in account (student or teacher). Listen to rebuild on
  /// login / logout (used by the floating Mr. Lam puppet).
  static final ValueNotifier<Student?> session = ValueNotifier<Student?>(null);

  static Student? get currentStudent => session.value;
  static set currentStudent(Student? s) => session.value = s;

  static bool get isLoggedIn => _token != null;

  /// Headers for any request that needs the student to be logged in.
  static Map<String, String> authHeaders() => {
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  static Future<AuthResult> login(String username, String password) {
    return _send('/api/auth/login', {
      'username': username,
      'password': password,
    });
  }

  static Future<AuthResult> register(
    String username,
    String password, {
    String fullName = '',
    bool teacher = false,
    String teacherCode = '',
  }) {
    return _send('/api/auth/register', {
      'username': username,
      'password': password,
      'fullName': fullName,
      if (teacher) 'role': 'teacher',
      if (teacher) 'teacherCode': teacherCode,
    });
  }

  static void logout() {
    TrackingService.flushNow(); // last taps / time, sent while still logged in
    _token = null;
    currentStudent = null;
    Progress.reset();
    StreakData.clear();
  }

  /// Loads the student's own progress, streak and answer log: what this
  /// device saved for them plus what the server remembers (new device).
  static Future<void> _restoreStudentData(Student s) async {
    Map<String, dynamic>? serverProgress;
    List<String> serverDays = const [];
    if (!s.isTeacher) {
      try {
        final r = await http
            .get(Uri.parse('${ApiConfig.baseUrl}/api/track/me'), headers: authHeaders())
            .timeout(const Duration(seconds: 6));
        final data = jsonDecode(r.body);
        if (r.statusCode == 200 && data is Map && data['success'] == true) {
          if (data['progress'] is Map) {
            serverProgress = Map<String, dynamic>.from(data['progress'] as Map);
          }
          if (data['days'] is List) {
            serverDays = (data['days'] as List).map((e) => '$e').toList();
          }
        }
      } catch (_) {
        // offline or older server – the device copy is enough
      }
    }
    await Progress.loadFor(s.id, server: serverProgress);
    await StreakData.loadFor(s.id, serverDays: serverDays);
  }

  static Future<AuthResult> _send(
    String path,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}$path'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (data['success'] == true) {
        _token = data['token'] as String;
        final student = Student.fromJson(
          data['student'] as Map<String, dynamic>,
        );
        await _restoreStudentData(student);
        currentStudent = student; // after loading, so screens see the right data
        await Analytics.load(); // this student's answer log (XP, stats)
        return const AuthResult(true);
      }
      return AuthResult(
        false,
        (data['message'] ?? 'Something went wrong.') as String,
      );
    } catch (_) {
      return const AuthResult(
        false,
        'Cannot reach the server. Is the backend running (npm start)?',
      );
    }
  }
}
