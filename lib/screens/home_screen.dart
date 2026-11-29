import 'package:flutter/material.dart';
import '../widgets/mr_lam.dart';

import '../theme/app_theme.dart';
import '../utils/nav.dart';
import '../utils/progress.dart';
import '../widgets/meadow.dart';
import 'analytics_screen.dart';
import 'array/array_map_screen.dart';
import 'Linked List/linked_list_building_screen.dart';
import 'stack/stack_building_screen.dart';
import 'queue/queue_building_screen.dart';
import 'trees/tree_building_screen.dart';
import 'graph/graph_building_screen.dart';
import 'welcome_screen.dart';

class _Topic {
  final String title;
  final String level;
  final Color color;
  final bool unlocked;
  final bool Function() mastered;
  final WidgetBuilder? page;
  const _Topic(this.title, this.level, this.color, this.unlocked, this.mastered, this.page);
}

/// The classroom: a winding meadow path through the seven topics.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static bool _never() => false;

  final List<_Topic> _topics = [
    _Topic("Arrays", "1", LamColors.orange, true, () => Progress.arrayMasterCompleted, (_) => const ArrayMapScreen()),
    _Topic("Linked Lists", "2", LamColors.green, true, () => Progress.linkedListMasterCompleted, (_) => const LinkedListBuildingScreen()),
    _Topic("Stacks", "3", LamColors.coral, true, () => Progress.stackMasterCompleted, (_) => const StackBuildingScreen()),
    _Topic("Queues", "4", LamColors.blue, true, () => Progress.queueMasterCompleted, (_) => const QueueBuildingScreen()),
    _Topic("Trees", "5", LamColors.teal, true, () => Progress.treeMasterCompleted, (_) => const TreeBuildingScreen()),
    _Topic("Graphs", "6", LamColors.lavender, true, () => Progress.graphMasterCompleted, (_) => const GraphBuildingScreen()),
    const _Topic("Tries", "7", LamColors.indigo, false, _never, null),
  ];

  void _open(_Topic t) {
    if (!t.unlocked || t.page == null) return;
    pushTopicBuilding(context, t.page!).then((_) {
      if (mounted) setState(() {});
    });
  }

  void _backToHub() {
    final nav = Navigator.of(context);
    if (nav.canPop()) {
      nav.pop();
      return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
    );
  }

  int get _currentIndex {
    for (var i = 0; i < _topics.length; i++) {
      if (_topics[i].unlocked && !_topics[i].mastered()) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final current = _currentIndex;
    final cur = _topics[current];
    final done = _topics.where((t) => t.mastered()).length;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _backToHub();
      },
      child: Stack(
        children: [
          MeadowScaffold(
            title: 'classroom',
            subtitle: '$done of 6 topics mastered',
            showStats: true,
            onBack: _backToHub,
            hills: .62,
            flowers: 22,
            seed: 9,
            farHill: true,
            trees: false,
            actions: [
              Tooltip(
                message: 'my stats',
                child: LamCircleButton(
                  size: 40,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AnalyticsScreen()),
                  ),
                  child: const Icon(Icons.insights_rounded, size: 20, color: LamColors.ink),
                ),
              ),
            ],
            body: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 4, 16, 0),
                  child: LamTip('pick a topic! every expert once printed "hello world".'),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, box) {
                      const step = 78.0;
                      final height = step * (_topics.length - 1) + 110;
                      final w = box.maxWidth;
                      // node centres, bottom (arrays) to top (tries)
                      final pts = [
                        for (var i = 0; i < _topics.length; i++)
                          Offset(i.isEven ? w * .70 : w * .38, height - 50 - i * step),
                      ];
                      return SingleChildScrollView(
                        reverse: true,
                        padding: const EdgeInsets.only(top: 12),
                        child: SizedBox(
                          height: height,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Positioned.fill(child: CustomPaint(painter: _PathPainter(pts))),
                              Positioned(left: 8, top: height * .55, child: const MeadowTree(scale: .55, tone: 1)),
                              Positioned(right: 4, top: height * .2, child: const MeadowTree(scale: .5, tone: 2)),
                              for (var i = 0; i < _topics.length; i++)
                                _nodeAt(pts[i], i, current, w),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: LamCard(
                      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                      onTap: () => _open(cur),
                      child: Row(
                        children: [
                          Container(
                            width: 50,
                            height: 50,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: cur.color,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: LamColors.ink, width: 2.5),
                            ),
                            child: Text(cur.level, style: LamText.h(22)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('continue learning', style: LamText.small()),
                                const SizedBox(height: 3),
                                Text(cur.title.toLowerCase(), style: LamText.h(19)),
                                const SizedBox(height: 7),
                                LamProgressBar(value: done / 6),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          SizedBox(width: 64, child: LamPill(label: 'go', height: 46, fontSize: 18, onTap: () => _open(cur))),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const MrLam('classroom'),
        ],
      ),
    );
  }

  Widget _nodeAt(Offset p, int i, int current, double w) {
    final t = _topics[i];
    final state = !t.unlocked
        ? NodeState.locked
        : t.mastered()
            ? NodeState.done
            : i == current
                ? NodeState.now
                : NodeState.open;
    final labelOnLeft = p.dx > w / 2;
    const size = 54.0;
    final label = GestureDetector(
      onTap: () => _open(t),
      child: Container(
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: t.unlocked ? (state == NodeState.now ? LamColors.yellow : Colors.white) : Colors.white.withValues(alpha: .7),
          borderRadius: BorderRadius.circular(99),
          boxShadow: const [BoxShadow(color: Color(0x292D5A78), blurRadius: 10, offset: Offset(0, 4))],
        ),
        child: Text(
          t.title.toLowerCase(),
          style: LamText.h(17, color: t.unlocked ? LamColors.ink : const Color(0xFF7D776D)),
        ),
      ),
    );
    return Positioned(
      left: labelOnLeft ? null : p.dx - size / 2,
      right: labelOnLeft ? w - p.dx - size / 2 : null,
      top: p.dy - size / 2,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: labelOnLeft
            ? [label, const SizedBox(width: 10), LamNode(state: state, label: t.level, color: t.color, size: size, onTap: () => _open(t))]
            : [LamNode(state: state, label: t.level, color: t.color, size: size, onTap: () => _open(t)), const SizedBox(width: 10), label],
      ),
    );
  }
}

class _PathPainter extends CustomPainter {
  final List<Offset> pts;
  _PathPainter(this.pts);

  @override
  void paint(Canvas canvas, Size size) {
    if (pts.isEmpty) return;
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) {
      final a = pts[i - 1], b = pts[i];
      final midY = (a.dy + b.dy) / 2;
      path.cubicTo(a.dx, midY, b.dx, midY, b.dx, b.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFF3DFA6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 30
        ..strokeCap = StrokeCap.round,
    );
    final dash = Paint()
      ..color = const Color(0xFFFFF1C8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    for (final m in path.computeMetrics()) {
      for (double d = 0; d < m.length; d += 14) {
        final seg = m.extractPath(d, d + 2);
        canvas.drawPath(seg, dash);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PathPainter old) => old.pts != pts;
}
