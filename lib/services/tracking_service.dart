import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/progress.dart';
import '../widgets/streak_flame.dart';
import 'api_config.dart';
import 'auth_service.dart';

/// Sends a logged-in student's activity to the server so their teacher can
/// see it on the teacher dashboard:
///  - every quiz answer (queued on the phone, so nothing is lost offline)
///  - app time: a heartbeat every 15 s while the app is open (and right
///    after login, and before logout), with the screen the student is on and
///    a snapshot of their learn/animate/master progress
///  - activity: how many taps and typed characters, and which screens they
///    opened (with the time), so the teacher can see what they did
/// Teachers' own activity is never tracked.
class TrackingService with WidgetsBindingObserver {
  TrackingService._();
  static final TrackingService _i = TrackingService._();

  static const _queueKey = 'lamcode_answer_queue';
  static const _tick = Duration(seconds: 15);
  static const _newSessionGap = Duration(minutes: 5);

  /// Title of the screen on show (set by MeadowScaffold and a few screens).
  static String get screen => _screen;
  static set screen(String value) {
    final v = value.trim().toLowerCase();
    if (v.isEmpty || v == _screen) return;
    _screen = v;
    if (_active) {
      _visits.add({'screen': v, 'ts': DateTime.now().millisecondsSinceEpoch});
      if (_visits.length > 200) _visits.removeAt(0);
    }
  }

  static String _screen = '';
  static int _taps = 0;
  static int _typed = 0;
  static final List<Map<String, dynamic>> _visits = [];

  /// Every tap/click anywhere in the app (from the Listener in PuppetHost).
  static void tap() {
    if (_active) _taps++;
  }

  /// Counts characters the student types into [c] (lab editor, chat, ...).
  static void watchTyping(TextEditingController c) {
    var last = c.text.length;
    c.addListener(() {
      final now = c.text.length;
      if (now > last && _active) _typed += now - last;
      last = now;
    });
  }

  /// Sends what is not yet on the server (called just before logout, while
  /// the login token is still valid).
  static void flushNow() {
    _i._heartbeat(force: true);
    _i._flushAnswers();
  }

  Timer? _timer;
  bool _foreground = true;
  bool _newSession = true;
  DateTime _last = DateTime.now();
  DateTime? _pausedAt;
  bool _flushing = false;

  static bool get _active {
    final s = AuthService.currentStudent;
    return AuthService.isLoggedIn && s != null && !s.isTeacher;
  }

  /// Call once from main().
  static void start() {
    WidgetsBinding.instance.addObserver(_i);
    AuthService.session.addListener(_i._onSession);
    _i._timer ??= Timer.periodic(_tick, (_) => _i._heartbeat());
  }

  void _onSession() {
    _taps = 0;
    _typed = 0;
    _visits.clear();
    if (_active) {
      _newSession = true;
      _last = DateTime.now();
      if (_screen.isNotEmpty) {
        _visits.add({'screen': _screen, 'ts': DateTime.now().millisecondsSinceEpoch});
      }
      _heartbeat(force: true); // the teacher sees the student straight away
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_pausedAt != null && DateTime.now().difference(_pausedAt!) > _newSessionGap) {
        _newSession = true;
      }
      _foreground = true;
      _last = DateTime.now();
      if (_active) StreakData.markToday(); // app left open past midnight
      _flushAnswers();
    } else if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive || state == AppLifecycleState.hidden) {
      if (_foreground) _heartbeat(); // count the time up to now
      _foreground = false;
      _pausedAt = DateTime.now();
    }
  }

  Future<void> _heartbeat({bool force = false}) async {
    final now = DateTime.now();
    final seconds = now.difference(_last).inSeconds;
    _last = now;
    if (!_active) return;
    if (!force && (!_foreground || seconds <= 0) && _taps == 0 && _typed == 0 && _visits.isEmpty) return;
    StreakData.markToday();
    final taps = _taps, typed = _typed;
    final visits = List<Map<String, dynamic>>.from(_visits);
    _taps = 0;
    _typed = 0;
    _visits.clear();
    final body = {
      'seconds': _foreground ? seconds.clamp(0, 900).toInt() : 0,
      'newSession': _newSession,
      'screen': screen,
      'taps': taps,
      'typed': typed,
      'visits': visits,
      'progress': Progress.snapshot(),
    };
    var sent = false;
    try {
      final r = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}/api/track/ping'),
            headers: AuthService.authHeaders(),
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (r.statusCode == 200) {
        _newSession = false;
        sent = true;
      }
    } catch (_) {
      // offline – keep the counts for the next heartbeat (time is not counted)
    }
    if (!sent && _active) {
      _taps += taps;
      _typed += typed;
      _visits.insertAll(0, visits);
    }
    _flushAnswers();
  }

  /// Called by Analytics.record for every checked quiz answer.
  static Future<void> answer(String topic, bool correct, int ts) async {
    if (!_active) return;
    final prefs = await SharedPreferences.getInstance();
    final queue = prefs.getStringList(_queueKey) ?? [];
    final sid = AuthService.currentStudent!.id;
    queue.add(jsonEncode({
      'sid': sid,
      'cid': '$sid-$ts-${queue.length}',
      'topic': topic,
      'correct': correct,
      'ts': ts,
    }));
    await prefs.setStringList(_queueKey, queue);
    _i._flushAnswers();
  }

  Future<void> _flushAnswers() async {
    if (_flushing || !_active) return;
    _flushing = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final sid = AuthService.currentStudent!.id;
      final all = prefs.getStringList(_queueKey) ?? [];
      // answers queued by another account on this phone can't be sent for them
      final queue = all.where((e) => (jsonDecode(e) as Map)['sid'] == sid).toList();
      if (queue.length != all.length) await prefs.setStringList(_queueKey, queue);
      if (queue.isEmpty) return;
      final r = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}/api/track/answers'),
            headers: AuthService.authHeaders(),
            body: jsonEncode({'answers': queue.map(jsonDecode).toList()}),
          )
          .timeout(const Duration(seconds: 10));
      if (r.statusCode == 200) {
        // keep anything recorded while we were sending
        final now = prefs.getStringList(_queueKey) ?? [];
        await prefs.setStringList(_queueKey, now.skip(queue.length).toList());
      }
    } catch (_) {
      // try again on the next heartbeat
    } finally {
      _flushing = false;
    }
  }
}
