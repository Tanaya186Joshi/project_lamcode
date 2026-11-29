import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Days the logged-in student used the app, kept on the device per account
/// (and merged with the days the server saw, so a new phone keeps the
/// streak). Today is added when they log in and while the app is open.
class StreakData {
  static final Set<String> _used = {};
  static int? _owner;

  static String _key(int id) => 'lamcode_days_$id';

  static String _day(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static DateTime _today() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  /// Last 7 days, oldest -> today. true = the app was used that day.
  static List<bool> get days {
    final t = _today();
    return [for (var i = 6; i >= 0; i--) _used.contains(_day(t.subtract(Duration(days: i))))];
  }

  /// Days in a row up to today (or up to yesterday, if today has not
  /// counted yet).
  static int get current {
    var d = _today();
    if (!_used.contains(_day(d))) d = d.subtract(const Duration(days: 1));
    var n = 0;
    while (_used.contains(_day(d))) {
      n++;
      d = d.subtract(const Duration(days: 1));
    }
    return n;
  }

  /// Loads [studentId]'s days, adds [serverDays] ('yyyy-mm-dd') and today.
  static Future<void> loadFor(int? studentId, {Iterable<String> serverDays = const []}) async {
    _used.clear();
    _owner = studentId;
    if (studentId == null) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      _used.addAll(prefs.getStringList(_key(studentId)) ?? const []);
    } catch (_) {}
    _used.addAll(serverDays);
    await markToday();
  }

  /// Counts today (called on login and when the app comes back).
  static Future<void> markToday() async {
    final id = _owner;
    if (id == null) return;
    if (!_used.add(_day(_today()))) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = _used.toList()..sort();
      await prefs.setStringList(_key(id), list.length > 400 ? list.sublist(list.length - 400) : list);
    } catch (_) {}
  }

  static void clear() {
    _used.clear();
    _owner = null;
  }
}

class StreakFlame extends StatefulWidget {
  const StreakFlame({super.key});

  @override
  State<StreakFlame> createState() => _StreakFlameState();
}

class _StreakFlameState extends State<StreakFlame>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  )..repeat(reverse: true);

  final List<bool> _usedDays = StreakData.days;
  final int _streak = StreakData.current;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _dot(int i, DateTime today) {
    final d = today.subtract(Duration(days: _usedDays.length - 1 - i));
    final on = _usedDays[i];
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 400 + i * 120),
      curve: Curves.elasticOut,
      builder: (context, t, child) => Transform.scale(scale: t, child: child),
      child: Padding(
        padding: const EdgeInsets.only(left: 5),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('MTWTFSS'[d.weekday - 1],
              style: const TextStyle(
                  fontSize: 10, color: Color(0xFF7A746A), fontWeight: FontWeight.w800)),
          const SizedBox(height: 3),
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: on ? const Color(0xFFFFE2CC) : const Color(0xFFF4F0E6),
              border: i == _usedDays.length - 1
                  ? Border.all(color: const Color(0xFF1E1B18), width: 2.5)
                  : null,
            ),
            child: on
                ? const Icon(Icons.local_fire_department_rounded,
                    size: 15, color: Color(0xFFFF8A3D))
                : null,
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutBack,
      builder: (context, t, child) => Transform.translate(
        offset: Offset(0, -80 * (1 - t)),
        child: Opacity(opacity: t.clamp(0.0, 1.0).toDouble(), child: child),
      ),
      child: Container(
        margin: const EdgeInsets.all(14),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        constraints: const BoxConstraints(maxWidth: 380),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFCF3),
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(blurRadius: 22, offset: Offset(0, 8), color: Color(0x292D5578)),
          ],
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            AnimatedBuilder(
              animation: _c,
              builder: (context, child) => Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [
                  BoxShadow(
                    blurRadius: 10 + 22 * _c.value,
                    color: Colors.deepOrange.withValues(alpha: .45),
                  ),
                ]),
                child: Transform.scale(scale: .9 + .25 * _c.value, child: child),
              ),
              child: const Icon(Icons.local_fire_department_rounded,
                  size: 44, color: Color(0xFFFF8A3D)),
            ),
            const SizedBox(width: 10),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              TweenAnimationBuilder<int>(
                tween: IntTween(begin: 0, end: _streak),
                duration: const Duration(milliseconds: 900),
                builder: (context, n, _) => Text('$n',
                    style: const TextStyle(
                        fontFamily: 'LeagueSpartan',
                        fontSize: 30,
                        height: 1,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1E1B18))),
              ),
              const Text('day streak',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF5D5A55))),
            ]),
            const SizedBox(width: 14),
            for (var i = 0; i < _usedDays.length; i++) _dot(i, today),
          ]),
        ),
      ),
    );
  }
}
