import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_service.dart';
import 'tracking_service.dart';

/// Stores every answered quiz question on the device (survives app restarts).
/// Each entry: {'t': topic key, 'c': correct?, 'ts': epoch millis}
///
/// The log is kept per account, so XP and stats belong to the student who
/// is logged in, not to whoever used the phone before.
class Analytics {
  static const _keyPrefix = 'lamcode_answer_log';
  static final List<Map<String, dynamic>> log = [];
  static Future<void>? _loading;
  static int? _owner;

  static String _key(int? id) => id == null ? _keyPrefix : '${_keyPrefix}_$id';

  static Future<void> load() {
    final id = AuthService.currentStudent?.id;
    if (id != _owner) {
      // another account logged in – drop the previous student's answers
      _owner = id;
      log.clear();
      _loading = null;
    }
    return _loading ??= () async {
      try {
        final raw = (await SharedPreferences.getInstance()).getString(_key(id));
        if (raw != null && id == _owner) {
          log.insertAll(
            0,
            (jsonDecode(raw) as List).map((e) => Map<String, dynamic>.from(e as Map)),
          );
        }
      } catch (_) {
        // unreadable log – start fresh
      }
    }();
  }

  /// Fire-and-forget: call from any quiz when an answer is checked.
  static Future<void> record(String topic, bool correct) async {
    await load();
    final ts = DateTime.now().millisecondsSinceEpoch;
    log.add({
      't': topic,
      'c': correct,
      'ts': ts,
    });
    TrackingService.answer(topic, correct, ts); // for the teacher dashboard
    if (log.length > 2000) log.removeAt(0);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key(_owner), jsonEncode(log));
  }
}
