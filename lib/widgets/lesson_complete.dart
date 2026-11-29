import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'mr_lam.dart';
import '../screens/home_screen.dart';
import '../theme/app_theme.dart';
import 'confetti_burst.dart';
import 'meadow.dart';

class LessonComplete extends StatelessWidget {
  final int xp;
  final int coins;
  final double accuracy;
  final VoidCallback onContinue;

  const LessonComplete({
    super.key,
    required this.xp,
    required this.coins,
    required this.accuracy,
    required this.onContinue,
  });

  void _goHome(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const HomeScreen(),
      ),
      (route) => false,
    );
  }

  Widget _stat(Widget icon, String value, String label) => Expanded(
        child: LamCard(
          margin: const EdgeInsets.symmetric(horizontal: 5),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          child: Column(children: [
            icon,
            const SizedBox(height: 4),
            FittedBox(child: Text(value, style: LamText.h(24))),
            const SizedBox(height: 2),
            Text(label, style: LamText.small()),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LamColors.sky4,
      body: Stack(children: [
        const Positioned.fill(child: MeadowBackground(hills: .3, seed: 81, flowers: 18)),
        SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
                child: Row(children: [
                  LamBackButton(
                    onPressed: () {
                      final nav = Navigator.of(context);
                      if (nav.canPop()) {
                        nav.pop();
                      } else {
                        _goHome(context);
                      }
                    },
                  ),
                  const Spacer(),
                  const StatChips(),
                ]),
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text("lesson complete!", textAlign: TextAlign.center, style: LamText.h(38)),
                          const SizedBox(height: 18),
                          TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: 1),
                            duration: const Duration(milliseconds: 900),
                            curve: Curves.elasticOut,
                            builder: (context, t, child) => Transform.scale(scale: t, child: child),
                            child: const SizedBox(width: 170, height: 190, child: CustomPaint(painter: _MedalPainter())),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(99),
                              boxShadow: const [BoxShadow(color: Color(0x292D5A78), blurRadius: 12, offset: Offset(0, 5))],
                            ),
                            child: Text(
                              "🏅 Array Explorer Badge Unlocked!",
                              textAlign: TextAlign.center,
                              style: LamText.h(16),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Row(children: [
                            _stat(const XpCoin(size: 26), "+$xp", "xp earned"),
                            _stat(const Icon(Icons.monetization_on_rounded, size: 28, color: LamColors.yellowDeep), "$coins", "coins"),
                            _stat(const Icon(Icons.track_changes_rounded, size: 28, color: LamColors.coral), "${accuracy.toStringAsFixed(0)}%", "accuracy"),
                          ]),
                          const SizedBox(height: 26),
                          LamPill(
                            label: "back to home page",
                            height: 58,
                            fontSize: 21,
                            onTap: () => _goHome(context),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const Positioned.fill(child: IgnorePointer(child: ConfettiBurst())),
        const MrLam('complete'),
      ]),
    );
  }
}

class _MedalPainter extends CustomPainter {
  const _MedalPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 200, size.height / 220);
    final ink = Paint()
      ..color = LamColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeJoin = StrokeJoin.round;
    final left = Path()
      ..moveTo(62, 140)
      ..lineTo(40, 214)
      ..lineTo(70, 198)
      ..lineTo(84, 220)
      ..lineTo(104, 150)
      ..close();
    final right = Path()
      ..moveTo(138, 140)
      ..lineTo(160, 214)
      ..lineTo(130, 198)
      ..lineTo(116, 220)
      ..lineTo(96, 150)
      ..close();
    canvas.drawPath(left, Paint()..color = LamColors.coral);
    canvas.drawPath(left, ink);
    canvas.drawPath(right, Paint()..color = LamColors.blue);
    canvas.drawPath(right, ink);
    canvas.drawCircle(const Offset(100, 92), 78, Paint()..color = LamColors.yellow);
    canvas.drawCircle(const Offset(100, 92), 78, ink..strokeWidth = 3.5);
    canvas.drawCircle(const Offset(100, 92), 62, Paint()..color = const Color(0xFFFFE893));
    canvas.drawCircle(
      const Offset(100, 92),
      62,
      Paint()
        ..color = const Color(0xFFE2A800)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    final star = Path();
    for (var i = 0; i < 10; i++) {
      final r = i.isEven ? 34.0 : 15.0;
      final a = -1.5708 + i * 0.6283;
      final x = 100 + r * math.cos(a), y = 92 + r * math.sin(a);
      if (i == 0) {
        star.moveTo(x, y);
      } else {
        star.lineTo(x, y);
      }
    }
    star.close();
    canvas.drawPath(star, Paint()..color = Colors.white);
    canvas.drawPath(star, ink..strokeWidth = 3);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
