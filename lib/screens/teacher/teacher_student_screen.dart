import 'dart:async';

import 'package:flutter/material.dart';

import '../../services/teacher_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/meadow.dart';
import '../../widgets/teacher_widgets.dart';

/// One student, in detail: app time, strengths/weaknesses per topic,
/// progress through every floor, lab runs and questions to Mr. Lam.
class TeacherStudentScreen extends StatefulWidget {
  final int studentId;
  final String name;
  const TeacherStudentScreen({super.key, required this.studentId, required this.name});

  @override
  State<TeacherStudentScreen> createState() => _TeacherStudentScreenState();
}

class _TeacherStudentScreenState extends State<TeacherStudentScreen> {
  late Future<Map<String, dynamic>> _future = TeacherService.student(widget.studentId);
  Map<String, dynamic>? _last; // shown while a refresh is loading
  Timer? _auto;

  @override
  void initState() {
    super.initState();
    _auto = Timer.periodic(const Duration(seconds: 20), (_) {
      if (mounted) _refresh();
    });
  }

  @override
  void dispose() {
    _auto?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    final f = TeacherService.student(widget.studentId);
    setState(() => _future = f);
    await f.catchError((_) => <String, dynamic>{});
  }

  static const _topicOrder = ['array', 'linkedlist', 'stack', 'queue', 'tree', 'graph'];
  static const _topicNames = {
    'array': 'Arrays',
    'linkedlist': 'Linked Lists',
    'stack': 'Stacks',
    'queue': 'Queues',
    'tree': 'Trees',
    'graph': 'Graphs',
  };

  @override
  Widget build(BuildContext context) {
    return MeadowScaffold(
      title: widget.name,
      subtitle: 'student report',
      hills: .12,
      seed: 152,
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
      body: FutureBuilder<Map<String, dynamic>>(
        future: _future,
        builder: (context, snap) {
          if (snap.hasData) _last = snap.data;
          final data = snap.data ?? _last;
          if (data == null && snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (data == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: LamCard(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text('${snap.error ?? 'Could not load this student.'}'.replaceFirst('Exception: ', ''),
                        textAlign: TextAlign.center, style: LamText.h(17, weight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    LamPill(label: 'try again', height: 46, onTap: _refresh),
                  ]),
                ),
              ),
            );
          }
          return RefreshIndicator(onRefresh: _refresh, child: _report(data));
        },
      ),
    );
  }

  Widget _report(Map<String, dynamic> d) {
    final st = d['student'] as Map<String, dynamic>;
    final time = d['time'] as Map<String, dynamic>;
    final topics = (d['topics'] as List).cast<Map<String, dynamic>>();
    final progress = d['progress'] as Map<String, dynamic>;
    final pTopics = progress['topics'] as Map<String, dynamic>;
    final lab = (d['lab'] as List).cast<Map<String, dynamic>>();
    final questions = (d['questions'] as List).cast<Map<String, dynamic>>();
    final screens = (d['screens'] as List).cast<Map<String, dynamic>>();
    final daily = lastDays(d['daily'] as List);
    final week = lastDays(d['daily'] as List, days: 7);
    final strong = topics.where((t) => t['verdict'] == 'strong').map((t) => t['name']).toList();
    final weak = topics.where((t) => t['verdict'] == 'weak').map((t) => t['name']).toList();
    final name = st['name'] as String;

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 28),
      children: [
        LamCard(
          child: Row(children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: LamColors.yellow,
              child: Text(name.isEmpty ? '?' : name[0].toUpperCase(), style: LamText.h(26)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(name, style: LamText.h(22)),
                const SizedBox(height: 3),
                Text('@${st['username']} · joined ${(st['joined'] as String? ?? '').split(' ').first}', style: LamText.small()),
                const SizedBox(height: 3),
                Text('last active ${timeAgo(st['lastActive'] as num?)}', style: LamText.small(color: LamColors.ink)),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        TileGrid(children: [
          KpiTile(value: formatDuration(time['today'] as num), label: 'app time today', accent: LamColors.yellow, icon: Icons.today_rounded),
          KpiTile(value: formatDuration(time['week'] as num), label: 'app time this week', accent: LamColors.blue, icon: Icons.date_range_rounded),
          KpiTile(value: formatDuration(time['total'] as num), label: 'app time total', accent: LamColors.lavender, icon: Icons.timer_rounded),
          KpiTile(value: '${time['sessions']}', label: 'sessions · avg ${formatDuration(time['avgSession'] as num)}', accent: LamColors.teal, icon: Icons.login_rounded),
          KpiTile(value: '${time['activeDays']}', label: 'active days', accent: LamColors.green, icon: Icons.local_fire_department_rounded),
          KpiTile(
              value: d['accuracy'] == null ? '—' : '${d['accuracy']}%',
              label: '${d['answers']} quiz answers',
              accent: LamColors.orange,
              icon: Icons.track_changes_rounded),
        ]),
        _activityCard(d['activity'] as Map<String, dynamic>?),
        SectionCard(
          title: 'insights',
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            InsightList((d['insights'] as List).cast<String>()),
            if (strong.isNotEmpty || weak.isNotEmpty) ...[
              const SizedBox(height: 6),
              Wrap(spacing: 6, runSpacing: 6, children: [
                for (final s in strong) LamTag('strong: $s', color: LamColors.green),
                for (final w in weak) LamTag('repeat: $w', color: LamColors.coral),
              ]),
            ],
          ]),
        ),
        SectionCard(
          title: 'topics',
          trailing: 'all time · last 7 days',
          child: Column(children: [
            for (final t in topics)
              AccuracyRow(
                name: t['name'] as String,
                accuracy: t['accuracy'] as num?,
                answers: t['n'] as int,
                color: LamColors.topic(t['key'] as String),
                tag: t['verdict'] as String,
                note: t['recentAccuracy'] == null ? null : 'last 7 days: ${t['recentAccuracy']}%',
              ),
          ]),
        ),
        SectionCard(
          title: 'progress',
          trailing: '${progress['floors']}/${progress['floorsTotal']} floors',
          child: Column(children: [
            Row(children: [
              const Expanded(child: SizedBox()),
              for (final f in const ['learn', 'animate', 'master'])
                SizedBox(width: 62, child: Text(f, textAlign: TextAlign.center, style: LamText.small())),
            ]),
            for (final k in _topicOrder)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(children: [
                  Expanded(child: Text(_topicNames[k]!.toLowerCase(), style: LamText.h(15))),
                  for (final f in const ['learn', 'animate', 'master'])
                    SizedBox(
                      width: 62,
                      child: Center(
                        child: _floorDot(((pTopics[k] as Map?)?[f] ?? false) == true, LamColors.topic(k)),
                      ),
                    ),
                ]),
              ),
            if (progress['updatedAt'] == null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text('Progress appears after the student opens the app.', style: LamText.small()),
              ),
          ]),
        ),
        SectionCard(
          title: 'app time · last 14 days',
          child: MiniBars(values: daily.values, labels: daily.labels, format: fmtMinutes, highlight: daily.values.length - 1),
        ),
        SectionCard(
          title: 'this week',
          child: MiniBars(values: week.values, labels: week.labels, format: fmtMinutes, highlight: week.values.length - 1),
        ),
        SectionCard(
          title: 'where the time goes',
          child: screens.isEmpty
              ? Text('No app time recorded yet.', style: LamText.b(14))
              : Column(children: [
                  for (final sc in screens)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(children: [
                        Expanded(child: Text(sc['screen'] as String, style: LamText.h(14))),
                        Text(formatDuration(sc['seconds'] as num), style: LamText.small(color: LamColors.ink)),
                      ]),
                    ),
                ]),
        ),
        SectionCard(
          title: 'code lab runs',
          trailing: '${lab.length} recent',
          child: lab.isEmpty
              ? Text('No lab runs yet.', style: LamText.b(14))
              : Column(children: [
                  for (final l in lab)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(children: [
                        Icon(
                          (l['ok'] as int) == 1 ? Icons.check_circle_rounded : Icons.error_rounded,
                          size: 20,
                          color: (l['ok'] as int) == 1 ? LamColors.successDark : LamColors.danger,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text('${l['title'] ?? 'untitled'}', maxLines: 1, overflow: TextOverflow.ellipsis, style: LamText.h(14)),
                        ),
                        Text(
                          '${l['status'] ?? ''}${l['score'] == null ? '' : ' · ${l['score']}/8'} · ${timeAgo(l['ts'] as num?)}',
                          style: LamText.small(),
                        ),
                      ]),
                    ),
                ]),
        ),
        SectionCard(
          title: 'questions to mr. lam',
          trailing: '${questions.length} recent',
          child: questions.isEmpty
              ? Text('No questions yet.', style: LamText.b(14))
              : Column(children: [
                  for (final q in questions)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('"${q['question']}"', style: LamText.b(14, weight: FontWeight.w700)),
                        Text('${q['topic']} · ${timeAgo(q['ts'] as num?)}', style: LamText.small()),
                      ]),
                    ),
                ]),
        ),
      ],
    );
  }

  Widget _floorDot(bool done, Color color) => Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: done ? color : LamColors.locked,
          border: Border.all(color: done ? LamColors.ink : LamColors.lockedLine, width: 2),
        ),
        child: done ? const Icon(Icons.check_rounded, size: 17, color: LamColors.ink) : null,
      );

  /// Taps, typing, where they are right now and the screens they opened.
  Widget _activityCard(Map<String, dynamic>? a) {
    if (a == null) return const SizedBox.shrink();
    final visits = ((a['visits'] as List?) ?? const []).cast<Map<String, dynamic>>();
    final online = a['online'] == true;
    return SectionCard(
      title: 'activity',
      trailing: online ? 'online now' : 'updates every 20 s',
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (online && a['currentScreen'] != null) ...[
          Row(children: [
            Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(color: LamColors.success, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text('using the app now · on "${a['currentScreen']}"',
                  style: LamText.b(14, weight: FontWeight.w800, color: LamColors.successDark)),
            ),
          ]),
          const SizedBox(height: 10),
        ],
        TileGrid(children: [
          KpiTile(value: '${a['tapsToday']}', label: 'taps / clicks today', accent: LamColors.coral, icon: Icons.touch_app_rounded),
          KpiTile(value: '${a['typedToday']}', label: 'characters typed today', accent: LamColors.indigo, icon: Icons.keyboard_rounded),
          KpiTile(value: '${a['tapsWeek']}', label: 'taps this week', accent: LamColors.yellow, icon: Icons.ads_click_rounded),
          KpiTile(value: '${a['typedWeek']}', label: 'typed this week', accent: LamColors.blue, icon: Icons.edit_note_rounded),
        ]),
        const SizedBox(height: 8),
        Text('screens opened', style: LamText.small()),
        const SizedBox(height: 4),
        if (visits.isEmpty)
          Text('Nothing yet.', style: LamText.b(14))
        else
          for (final v in visits.take(15))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(children: [
                const Icon(Icons.chevron_right_rounded, size: 18, color: LamColors.muted),
                const SizedBox(width: 4),
                Expanded(child: Text('${v['screen']}', style: LamText.b(14, weight: FontWeight.w700))),
                Text(timeAgo(v['ts'] as num?), style: LamText.small()),
              ]),
            ),
      ]),
    );
  }
}
