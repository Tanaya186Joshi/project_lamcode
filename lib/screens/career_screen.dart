import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/rewards.dart';
import '../widgets/meadow.dart';
import 'home_screen.dart';
import 'lab_screen.dart';

class _Stop {
  final String title;
  final String sub;
  final NodeState state;
  final WidgetBuilder? page;
  const _Stop(this.title, this.sub, this.state, [this.page]);
}

/// Career roadmap – a winding road from DSA basics to the first job.
class CareerScreen extends StatelessWidget {
  const CareerScreen({super.key});

  void _soon(BuildContext context, String what) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$what is coming soon to lamcode!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mastered = masteredTopics();
    final dsaDone = mastered == 6;
    final stops = [
      _Stop('dsa foundations', '$mastered of 6 topics mastered', dsaDone ? NodeState.done : NodeState.now, (_) => const HomeScreen()),
      _Stop('code lab', '16 C experiments', dsaDone ? NodeState.now : NodeState.open, (_) => const LabScreen()),
      const _Stop('interview prep', 'mock rounds with mr. lam', NodeState.locked),
      const _Stop('projects & resume', 'show what you built', NodeState.locked),
    ];
    final progress = (mastered / 6) * .5;

    return MeadowScaffold(
      title: 'career',
      subtitle: 'your road to the first job',
      showStats: true,
      hills: .62,
      flowers: 20,
      seed: 131,
      farHill: true,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
            child: LamCard(
              padding: const EdgeInsets.fromLTRB(14, 12, 16, 12),
              child: Row(children: [
                const LamAvatar(size: 50),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('goal', style: LamText.small()),
                    const SizedBox(height: 3),
                    Text('software engineer intern', style: LamText.h(19)),
                    const SizedBox(height: 7),
                    LamProgressBar(value: progress),
                  ]),
                ),
                const SizedBox(width: 10),
                Text('${(progress * 100).round()}%', style: LamText.h(20)),
              ]),
            ),
          ),
          Expanded(
            child: LayoutBuilder(builder: (context, box) {
              final w = box.maxWidth;
              const step = 96.0;
              final h = step * stops.length + 120;
              final pts = [
                for (var i = 0; i < stops.length; i++) Offset(i.isEven ? w * .26 : w * .66, h - 60 - i * step),
              ];
              final hq = Offset(w / 2, 52);
              return SingleChildScrollView(
                reverse: true,
                child: SizedBox(
                  height: h,
                  child: Stack(clipBehavior: Clip.none, children: [
                    Positioned.fill(child: CustomPaint(painter: _RoadPainter([...pts, hq]))),
                    // dream job HQ
                    Positioned(
                      left: hq.dx - 46,
                      top: 0,
                      child: Column(children: [
                        Text('dream job hq', style: LamText.h(14)),
                        const SizedBox(height: 4),
                        const SizedBox(width: 92, height: 62, child: CustomPaint(painter: _HousePainter())),
                      ]),
                    ),
                    for (var i = 0; i < stops.length; i++) _stopAt(context, stops[i], pts[i], w),
                  ]),
                ),
              );
            }),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Column(children: [
                const LamTip('one step at a time. even linked lists do it that way.'),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: LamPill(label: 'mock interview', fontSize: 18, onTap: () => _soon(context, 'Mock interview'))),
                  const SizedBox(width: 10),
                  Expanded(child: LamPill.white(label: 'resume tips', fontSize: 18, onTap: () => _soon(context, 'Resume tips'))),
                ]),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stopAt(BuildContext context, _Stop s, Offset p, double w) {
    final leftSide = p.dx < w / 2;
    void open() {
      if (s.page != null) Navigator.push(context, MaterialPageRoute(builder: s.page!));
    }

    final card = GestureDetector(
      onTap: open,
      child: Container(
        constraints: BoxConstraints(maxWidth: w * .5),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: s.state == NodeState.locked ? LamColors.cream.withValues(alpha: .85) : LamColors.cream,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [BoxShadow(color: Color(0x292D5578), blurRadius: 12, offset: Offset(0, 5))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Text(s.title, style: LamText.h(16)),
          const SizedBox(height: 2),
          Text(s.sub, style: LamText.small().copyWith(fontSize: 11)),
        ]),
      ),
    );
    final node = LamNode(state: s.state, label: '', color: LamColors.green, size: 48, onTap: open);
    return Positioned(
      left: leftSide ? p.dx - 24 : null,
      right: leftSide ? null : w - p.dx - 24,
      top: p.dy - 24,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: leftSide ? [node, const SizedBox(width: 10), card] : [card, const SizedBox(width: 10), node],
      ),
    );
  }
}

class _RoadPainter extends CustomPainter {
  final List<Offset> pts;
  _RoadPainter(this.pts);

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..moveTo(size.width / 2, size.height + 20);
    var prev = Offset(size.width / 2, size.height + 20);
    for (final p in pts) {
      final midY = (prev.dy + p.dy) / 2;
      path.cubicTo(prev.dx, midY, p.dx, midY, p.dx, p.dy);
      prev = p;
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFF3DFA6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 32
        ..strokeCap = StrokeCap.round,
    );
    final dash = Paint()
      ..color = const Color(0xFFFFF6D8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    for (final m in path.computeMetrics()) {
      for (double d = 0; d < m.length; d += 22) {
        canvas.drawPath(m.extractPath(d, d + 10), dash);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _RoadPainter old) => old.pts != pts;
}

class _HousePainter extends CustomPainter {
  const _HousePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final ink = Paint()
      ..color = LamColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeJoin = StrokeJoin.round;
    final body = Rect.fromLTWH(10, 24, size.width - 20, size.height - 26);
    canvas.drawRRect(RRect.fromRectAndRadius(body, const Radius.circular(5)), Paint()..color = const Color(0xFFFFF4D8));
    canvas.drawRRect(RRect.fromRectAndRadius(body, const Radius.circular(5)), ink);
    final roof = Path()
      ..moveTo(2, 28)
      ..lineTo(size.width / 2, 2)
      ..lineTo(size.width - 2, 28)
      ..close();
    canvas.drawPath(roof, Paint()..color = LamColors.blue);
    canvas.drawPath(roof, ink);
    final door = Rect.fromLTWH(size.width / 2 - 8, size.height - 26, 16, 24);
    canvas.drawRect(door, Paint()..color = const Color(0xFFA8693E));
    canvas.drawRect(door, ink..strokeWidth = 2);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
