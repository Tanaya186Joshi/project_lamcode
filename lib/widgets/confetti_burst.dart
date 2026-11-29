import 'dart:math';
import 'package:flutter/material.dart';

// lamcode meadow pastels
const _colors = [
  Color(0xFFFFD95A), Color(0xFFFF8E86), Color(0xFF7EC8F2),
  Color(0xFF8FD694), Color(0xFFFFB36B), Color(0xFFB9A2F0),
];

class _Piece {
  final double angle, speed, size, spin;
  final Color color;
  _Piece(Random r)
      : angle = -pi / 2 + (r.nextDouble() - .5) * pi * 1.4,
        speed = 350 + r.nextDouble() * 550,
        size = 7 + r.nextDouble() * 9,
        spin = 4 + r.nextDouble() * 12,
        color = _colors[r.nextInt(_colors.length)];
}

/// Fire-and-forget confetti burst. Drop it in a Stack; it plays once on build.
class ConfettiBurst extends StatefulWidget {
  const ConfettiBurst({super.key});

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<ConfettiBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3000),
  )..forward();
  final _rnd = Random();
  late final List<_Piece> _pieces = List.generate(110, (_) => _Piece(_rnd));

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (context, child) => CustomPaint(
          size: Size.infinite,
          painter: _ConfettiPainter(_pieces, _c.value),
        ),
      );
}

class _ConfettiPainter extends CustomPainter {
  final List<_Piece> pieces;
  final double v;
  _ConfettiPainter(this.pieces, this.v);

  @override
  void paint(Canvas canvas, Size s) {
    final t = v * 3.0; // seconds
    final drag = (1 - exp(-2.5 * t)) / 2.5; // fast launch, then slows
    final fade = (1 - v * v).clamp(0.0, 1.0).toDouble();
    for (final p in pieces) {
      final x = s.width / 2 + cos(p.angle) * p.speed * drag;
      final y = s.height * .38 + sin(p.angle) * p.speed * drag + 420 * t * t;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.spin * t);
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * .5),
        Paint()..color = p.color.withValues(alpha: fade),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.v != v;
}
