import 'dart:async';

import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../services/teacher_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/meadow.dart';
import '../../widgets/teacher_widgets.dart';
import '../auth/login_screen.dart';
import 'teacher_student_screen.dart';

/// Teacher room: insights for ALL students – class health, topics to repeat
/// in class, each student's strengths/weaknesses, app time and activity.
class TeacherDashboardScreen extends StatefulWidget {
  const TeacherDashboardScreen({super.key});

  @override
  State<TeacherDashboardScreen> createState() => _TeacherDashboardScreenState();
}

enum _Tab { classroom, topics, students, activity }

enum _Sort { name, accuracy, appTime, lastActive, needsHelp }

class _TeacherDashboardScreenState extends State<TeacherDashboardScreen> {
  late Future<Map<String, dynamic>> _future = TeacherService.overview();
  _Tab _tab = _Tab.classroom;
  _Sort _sort = _Sort.needsHelp;
  String _query = '';
  String _statusFilter = 'all';
  Map<String, dynamic>? _last; // shown while a refresh is loading
  Timer? _auto;

  @override
  void initState() {
    super.initState();
    // live: new taps, typing and screens show up without pressing refresh
    _auto = Timer.periodic(const Duration(seconds: 20), (_) {
      if (mounted && (ModalRoute.of(context)?.isCurrent ?? true)) _refresh();
    });
  }

  @override
  void dispose() {
    _auto?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    final f = TeacherService.overview();
    setState(() => _future = f);
    await f.catchError((_) => <String, dynamic>{});
  }

  Future<void> _confirmLogout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('leave the teacher room?'),
        content: const Text('Going back will log you out.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('stay')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('log out')),
        ],
      ),
    );
    if (ok == true && mounted) {
      AuthService.logout();
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (_) => false,
      );
    }
  }

  void _openStudent(Map<String, dynamic> s) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TeacherStudentScreen(studentId: s['id'] as int, name: s['name'] as String),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final teacher = AuthService.currentStudent;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLogout();
      },
      child: MeadowScaffold(
        title: 'teacher room',
        subtitle: 'all students · live insights${teacher != null ? ' · ${teacher.displayName.toLowerCase()}' : ''}',
        onBack: _confirmLogout,
        hills: .12,
        seed: 151,
        actions: [
          Tooltip(
            message: 'Refresh',
            child: LamCircleButton(
              size: 40,
              onTap: _refresh,
              child: const Icon(Icons.refresh_rounded, size: 21, color: LamColors.ink),
            ),
          ),
        ],
        body: Column(
          children: [
            _tabs(),
            Expanded(
              child: FutureBuilder<Map<String, dynamic>>(
                future: _future,
                builder: (context, snap) {
                  if (snap.hasData) _last = snap.data;
                  final d = snap.data ?? _last;
                  if (d == null) {
                    if (snap.connectionState != ConnectionState.done) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    return _error('${snap.error ?? 'Could not load the dashboard.'}'.replaceFirst('Exception: ', ''));
                  }
                  return RefreshIndicator(
                    onRefresh: _refresh,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(14, 4, 14, 28),
                      children: switch (_tab) {
                        _Tab.classroom => _classTab(d),
                        _Tab.topics => _topicsTab(d),
                        _Tab.students => _studentsTab(d),
                        _Tab.activity => _activityTab(d),
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabs() {
    const labels = {
      _Tab.classroom: 'class',
      _Tab.topics: 'topics',
      _Tab.students: 'students',
      _Tab.activity: 'activity',
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .85),
          borderRadius: BorderRadius.circular(99),
        ),
        child: Row(
          children: [
            for (final t in _Tab.values)
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _tab = t),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _tab == t ? LamColors.yellow : Colors.transparent,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(labels[t]!, style: LamText.h(15, color: _tab == t ? LamColors.ink : LamColors.muted)),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _error(String msg) => ListView(
        padding: const EdgeInsets.all(24),
        children: [
          LamCard(
            child: Column(children: [
              const Icon(Icons.wifi_off_rounded, size: 48, color: LamColors.muted),
              const SizedBox(height: 10),
              Text(msg, textAlign: TextAlign.center, style: LamText.h(17, weight: FontWeight.w700)),
              const SizedBox(height: 14),
              LamPill(label: 'try again', onTap: _refresh, height: 48),
            ]),
          ),
        ],
      );

  /* ------------------------------- class tab ------------------------------ */

  List<Widget> _classTab(Map<String, dynamic> d) {
    final s = d['summary'] as Map<String, dynamic>;
    final students = (d['students'] as List).cast<Map<String, dynamic>>();
    final topics = (d['topics'] as List).cast<Map<String, dynamic>>();
    final daily = lastDays(d['daily'] as List);
    final help = students.where((x) => x['status'] == 'needs help').toList();
    final inactive = students.where((x) => x['status'] == 'inactive').toList();
    final excelling = students.where((x) => x['status'] == 'excelling').toList();
    final repeat = topics.where((t) => t['action'] == 'repeat in class').toList();

    return [
      TileGrid(children: [
        KpiTile(value: '${s['students']}', label: 'students', accent: LamColors.blue, icon: Icons.groups_rounded),
        KpiTile(value: '${s['activeToday']}', label: 'active today', accent: LamColors.green, icon: Icons.today_rounded),
        KpiTile(value: '${s['active7']}', label: 'active this week', accent: LamColors.teal, icon: Icons.date_range_rounded),
        KpiTile(
            value: s['avgAccuracy'] == null ? '—' : '${s['avgAccuracy']}%',
            label: 'class accuracy',
            accent: LamColors.yellow,
            icon: Icons.track_changes_rounded),
        KpiTile(value: formatDuration(s['avgAppTimeWeek'] as num), label: 'avg app time / week', accent: LamColors.lavender, icon: Icons.timer_rounded),
        KpiTile(value: '${s['totalAnswers']}', label: 'quiz answers', accent: LamColors.orange, icon: Icons.quiz_rounded),
        KpiTile(value: '${s['onlineNow'] ?? 0}', label: 'using the app now', accent: LamColors.green, icon: Icons.wifi_tethering_rounded),
        KpiTile(value: '${s['tapsToday'] ?? 0}', label: 'taps / clicks today', accent: LamColors.coral, icon: Icons.touch_app_rounded),
        KpiTile(value: '${s['typedToday'] ?? 0}', label: 'characters typed today', accent: LamColors.indigo, icon: Icons.keyboard_rounded),
      ]),
      SectionCard(
        title: 'what to do in class',
        child: InsightList((d['insights'] as List).cast<String>()),
      ),
      if (repeat.isNotEmpty)
        SectionCard(
          title: 'repeat in class',
          trailing: '< 60% class accuracy',
          child: Column(children: [
            for (final t in repeat)
              AccuracyRow(
                name: t['name'] as String,
                accuracy: t['accuracy'] as num?,
                answers: t['answers'] as int,
                color: LamColors.coral,
                tag: t['action'] as String,
                note: (t['weakStudents'] as List).isEmpty ? null : 'struggling: ${(t['weakStudents'] as List).join(', ')}',
              ),
          ]),
        ),
      SectionCard(
        title: 'needs attention',
        trailing: '${help.length + inactive.length} students',
        child: help.isEmpty && inactive.isEmpty
            ? Text('Nobody is falling behind right now. 🎉', style: LamText.b(14.5))
            : Column(children: [
                for (final st in [...help, ...inactive]) _studentRow(st, compact: true),
              ]),
      ),
      if (excelling.isNotEmpty)
        SectionCard(
          title: 'excelling',
          trailing: 'could mentor others',
          child: Column(children: [for (final st in excelling) _studentRow(st, compact: true)]),
        ),
      SectionCard(
        title: 'class app time · last 14 days',
        child: MiniBars(values: daily.values, labels: daily.labels, format: fmtMinutes, highlight: daily.values.length - 1),
      ),
    ];
  }

  /* ------------------------------ topics tab ------------------------------ */

  List<Widget> _topicsTab(Map<String, dynamic> d) {
    final topics = (d['topics'] as List).cast<Map<String, dynamic>>();
    final total = (d['summary'] as Map)['students'] as int;
    return [
      LamCard(
        color: const Color(0xFFFFF4CC),
        child: Text(
          'Accuracy is from every Master quiz answer. "Repeat in class" = under 60% class-wide, '
          '"quick revision" = 60–74%, "class is strong" = 75%+. Topics need 10+ answers for a verdict.',
          style: LamText.b(13.5, weight: FontWeight.w700),
        ),
      ),
      for (final t in topics)
        SectionCard(
          title: (t['name'] as String).toLowerCase(),
          trailing: '${t['studentsAttempted']}/$total students tried',
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            AccuracyRow(
              name: 'class accuracy',
              accuracy: t['accuracy'] as num?,
              answers: t['answers'] as int,
              color: LamColors.topic(t['key'] as String),
              tag: t['action'] as String,
            ),
            const SizedBox(height: 4),
            Text('${t['studentsReachedLearn']} of $total finished the Learn floor', style: LamText.small()),
            if ((t['weakStudents'] as List).isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('struggling (under 60%):', style: LamText.small()),
              const SizedBox(height: 6),
              Wrap(spacing: 6, runSpacing: 6, children: [
                for (final n in (t['weakStudents'] as List)) LamTag('$n', color: const Color(0xFFFFD7D3)),
              ]),
            ],
          ]),
        ),
    ];
  }

  /* ----------------------------- students tab ----------------------------- */

  List<Widget> _studentsTab(Map<String, dynamic> d) {
    var list = (d['students'] as List).cast<Map<String, dynamic>>().where((s) {
      final q = _query.toLowerCase();
      final matches = q.isEmpty ||
          (s['name'] as String).toLowerCase().contains(q) ||
          (s['username'] as String).toLowerCase().contains(q);
      return matches && (_statusFilter == 'all' || s['status'] == _statusFilter);
    }).toList();

    int statusRank(Map s) => const {'needs help': 0, 'inactive': 1, 'on track': 2, 'excelling': 3}[s['status']] ?? 4;
    list.sort((a, b) => switch (_sort) {
          _Sort.name => (a['name'] as String).toLowerCase().compareTo((b['name'] as String).toLowerCase()),
          _Sort.accuracy => ((a['accuracy'] ?? -1) as num).compareTo((b['accuracy'] ?? -1) as num),
          _Sort.appTime => (b['appTimeWeek'] as num).compareTo(a['appTimeWeek'] as num),
          _Sort.lastActive => ((b['lastActive'] ?? 0) as num).compareTo((a['lastActive'] ?? 0) as num),
          _Sort.needsHelp => statusRank(a).compareTo(statusRank(b)),
        });

    const sorts = {
      _Sort.needsHelp: 'needs help first',
      _Sort.accuracy: 'lowest accuracy',
      _Sort.appTime: 'most app time',
      _Sort.lastActive: 'recently active',
      _Sort.name: 'name',
    };
    return [
      TextField(
        onChanged: (v) => setState(() => _query = v),
        style: LamText.b(15.5, weight: FontWeight.w700),
        decoration: const InputDecoration(
          hintText: 'search students',
          prefixIcon: Icon(Icons.search_rounded),
        ),
      ),
      const SizedBox(height: 10),
      SizedBox(
        height: 38,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: [
            for (final f in const ['all', 'needs help', 'inactive', 'on track', 'excelling'])
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(f, style: LamText.h(13.5)),
                  selected: _statusFilter == f,
                  selectedColor: LamColors.yellow,
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: LamColors.ink, width: 1.6),
                  shape: const StadiumBorder(),
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _statusFilter = f),
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 6),
      Row(children: [
        Text('sort:', style: LamText.small()),
        const SizedBox(width: 6),
        DropdownButton<_Sort>(
          value: _sort,
          underline: const SizedBox.shrink(),
          borderRadius: BorderRadius.circular(16),
          style: LamText.h(14.5),
          items: [for (final e in sorts.entries) DropdownMenuItem(value: e.key, child: Text(e.value))],
          onChanged: (v) => setState(() => _sort = v ?? _sort),
        ),
        const Spacer(),
        Text('${list.length} shown', style: LamText.small()),
      ]),
      if (list.isEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 30),
          child: Text('No students match.', textAlign: TextAlign.center, style: LamText.h(17, color: LamColors.muted)),
        ),
      for (final s in list) _studentRow(s),
    ];
  }

  Widget _studentRow(Map<String, dynamic> s, {bool compact = false}) {
    final acc = s['accuracy'];
    final name = s['name'] as String;
    final card = LamCard(
      radius: 18,
      padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
      color: compact ? LamColors.paper : LamColors.cream,
      onTap: () => _openStudent(s),
      child: Row(children: [
        CircleAvatar(
          radius: 21,
          backgroundColor: InsightTag.colorFor(s['status'] as String),
          child: Text(name.isEmpty ? '?' : name[0].toUpperCase(), style: LamText.h(18)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              if (s['online'] == true) ...[
                Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(color: LamColors.success, shape: BoxShape.circle),
                ),
                const SizedBox(width: 6),
              ],
              Flexible(child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: LamText.h(16.5))),
              const SizedBox(width: 6),
              InsightTag(s['status'] as String),
            ]),
            if (s['online'] == true && s['currentScreen'] != null) ...[
              const SizedBox(height: 3),
              Text('online now · on "${s['currentScreen']}"',
                  style: LamText.small(color: LamColors.successDark)),
            ],
            const SizedBox(height: 4),
            Text(
              [
                acc == null ? 'no quiz yet' : '$acc% accuracy',
                '${formatDuration(s['appTimeWeek'] as num)} this week',
                'seen ${timeAgo(s['lastActive'] as num?)}',
              ].join(' · '),
              style: LamText.small(),
            ),
            const SizedBox(height: 2),
            Text(
              'today: ${s['tapsToday'] ?? 0} taps · ${s['typedToday'] ?? 0} characters typed',
              style: LamText.small(),
            ),
            if (!compact && (s['weakest'] != null || s['strongest'] != null)) ...[
              const SizedBox(height: 3),
              Text(
                [
                  if (s['strongest'] != null) 'strong: ${s['strongest']}',
                  if (s['weakest'] != null) 'weak: ${s['weakest']}',
                ].join('   '),
                style: LamText.b(12.5, weight: FontWeight.w800),
              ),
            ],
          ]),
        ),
        const Icon(Icons.chevron_right_rounded, color: LamColors.ink),
      ]),
    );
    return Padding(padding: const EdgeInsets.only(top: 10), child: card);
  }

  /* ----------------------------- activity tab ----------------------------- */

  List<Widget> _activityTab(Map<String, dynamic> d) {
    final screens = (d['screens'] as List).cast<Map<String, dynamic>>();
    final lab = (d['lab'] as List).cast<Map<String, dynamic>>();
    final chatTopics = (d['chatTopics'] as List).cast<Map<String, dynamic>>();
    final questions = (d['recentQuestions'] as List).cast<Map<String, dynamic>>();
    final maxScreen = screens.isEmpty ? 1 : (screens.first['seconds'] as num).toDouble();
    final recent = ((d['recentActivity'] as List?) ?? const []).cast<Map<String, dynamic>>();

    return [
      SectionCard(
        title: 'live activity',
        trailing: 'updates every 20 s',
        child: recent.isEmpty
            ? Text('No activity yet. It appears here a few seconds after a student opens a screen.',
                style: LamText.b(14))
            : Column(children: [
                for (final v in recent)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(children: [
                      const Icon(Icons.touch_app_rounded, size: 18, color: LamColors.muted),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text('${v['student']} opened "${v['screen']}"',
                            maxLines: 2, overflow: TextOverflow.ellipsis, style: LamText.b(14, weight: FontWeight.w700)),
                      ),
                      const SizedBox(width: 8),
                      Text(timeAgo(v['ts'] as num?), style: LamText.small()),
                    ]),
                  ),
              ]),
      ),
      SectionCard(
        title: 'where class time goes',
        trailing: 'all time',
        child: screens.isEmpty
            ? Text('No app time recorded yet.', style: LamText.b(14))
            : Column(children: [
                for (final sc in screens)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(children: [
                      SizedBox(width: 130, child: Text(sc['screen'] as String, maxLines: 1, overflow: TextOverflow.ellipsis, style: LamText.h(14))),
                      Expanded(child: LamProgressBar(value: (sc['seconds'] as num) / (maxScreen == 0 ? 1 : maxScreen), color: LamColors.blue)),
                      SizedBox(width: 64, child: Text(formatDuration(sc['seconds'] as num), textAlign: TextAlign.right, style: LamText.small(color: LamColors.ink))),
                    ]),
                  ),
              ]),
      ),
      SectionCard(
        title: 'code lab experiments',
        trailing: 'compile success',
        child: lab.isEmpty
            ? Text('No lab runs yet.', style: LamText.b(14))
            : Column(children: [
                for (final l in lab)
                  AccuracyRow(
                    name: l['title'] as String,
                    accuracy: l['successRate'] as num?,
                    answers: l['runs'] as int,
                    color: (l['successRate'] as num? ?? 0) < 50 ? LamColors.coral : LamColors.green,
                    note: '${l['students']} students · avg check score ${l['avgScore'] == null ? '—' : (l['avgScore'] as num).toStringAsFixed(1)}/8',
                  ),
              ]),
      ),
      SectionCard(
        title: 'what they ask mr. lam',
        trailing: 'last 7 days',
        child: chatTopics.isEmpty
            ? Text('No questions yet.', style: LamText.b(14))
            : Wrap(spacing: 8, runSpacing: 8, children: [
                for (final c in chatTopics)
                  LamTag('${c['name']} · ${c['n']} q · ${c['students']} students', color: const Color(0xFFE7E0FB)),
              ]),
      ),
      SectionCard(
        title: 'latest questions',
        child: questions.isEmpty
            ? Text('Nothing asked yet.', style: LamText.b(14))
            : Column(children: [
                for (final q in questions)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Icon(Icons.chat_bubble_outline_rounded, size: 18, color: LamColors.muted),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('"${q['question']}"', maxLines: 3, overflow: TextOverflow.ellipsis, style: LamText.b(14, weight: FontWeight.w700)),
                          const SizedBox(height: 2),
                          Text('${q['student']} · ${q['topic']} · ${timeAgo(q['ts'] as num?)}', style: LamText.small()),
                        ]),
                      ),
                    ]),
                  ),
              ]),
      ),
    ];
  }
}
