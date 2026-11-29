import 'dart:math';

import 'package:flutter/material.dart';

import '../services/analytics_service.dart';
import '../theme/app_theme.dart';
import '../utils/rewards.dart';
import '../widgets/meadow.dart';
import '../widgets/streak_flame.dart';

/// Streak, XP level and badges – opened from the hub's calendar / XP icons.
class StreakScreen extends StatelessWidget {
  const StreakScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MeadowScaffold(
      title: 'streak & xp',
      subtitle: 'keep the flame alive!',
      hills: .16,
      seed: 121,
      body: FutureBuilder<void>(
        future: Analytics.load(),
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final rank = rankFor(currentXp());
          final all = badges();
          final earned = all.where((b) => b.earned).length;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              // ---------- level ring ----------
              LamCard(
                child: Row(children: [
                  SizedBox(
                    width: 104,
                    height: 104,
                    child: CustomPaint(
                      painter: _RingPainter(rank.progress),
                      child: Center(
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          Text('${rank.level}', style: LamText.h(32)),
                          Text('level', style: LamText.small()),
                        ]),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('current rank', style: LamText.small()),
                      const SizedBox(height: 4),
                      Text(rank.name, style: LamText.h(26)),
                      const SizedBox(height: 6),
                      Text.rich(
                        TextSpan(style: LamText.b(13.5), children: [
                          TextSpan(text: formatThousands(rank.xp), style: const TextStyle(fontWeight: FontWeight.w800)),
                          TextSpan(text: ' / ${formatThousands(rank.next)} xp\n'),
                          TextSpan(text: '${rank.next - rank.xp} xp to '),
                          TextSpan(text: rank.nextName, style: const TextStyle(fontWeight: FontWeight.w800)),
                        ]),
                      ),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(height: 14),

              // ---------- streak ----------
              LamCard(
                padding: const EdgeInsets.fromLTRB(8, 14, 8, 10),
                child: Column(children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(children: [
                      const FlameIcon(size: 24),
                      const SizedBox(width: 6),
                      Text('${StreakData.current} day streak', style: LamText.h(21)),
                      const Spacer(),
                      Text('last 7 days', style: LamText.small()),
                    ]),
                  ),
                  const StreakFlame(),
                ]),
              ),
              const SizedBox(height: 14),

              // ---------- badges ----------
              LamCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Text('badges', style: LamText.h(21)),
                    const Spacer(),
                    Text('$earned of ${all.length}', style: LamText.small()),
                  ]),
                  const SizedBox(height: 14),
                  LayoutBuilder(builder: (context, c) {
                    final cols = max(3, (c.maxWidth / 86).floor());
                    final w = c.maxWidth / cols;
                    return Wrap(
                      runSpacing: 14,
                      children: [for (final b in all) SizedBox(width: w, child: BadgeMedal(b))],
                    );
                  }),
                ]),
              ),
              const SizedBox(height: 14),
              const LamTip('in my day, a streak meant something else entirely.'),
            ],
          );
        },
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double value;
  _RingPainter(this.value);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 8;
    final track = Paint()
      ..color = const Color(0xFFEFE8D6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12;
    final fill = Paint()
      ..color = LamColors.yellowDeep
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(c, r, track);
    canvas.drawArc(Rect.fromCircle(center: c, radius: r), -pi / 2, 2 * pi * value.clamp(0.0, 1.0).toDouble(), false, fill);
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.value != value;
}
