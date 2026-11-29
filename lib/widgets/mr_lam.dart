import 'dart:math';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import 'lam_puppet.dart';

const _lines = {
  'login': [
    'Ah, {name}! Come in, come in. Class is about to begin.',
    'Welcome back, {name}! Today, not even a segmentation fault shall stop us.',
    'Good to see you, {name}. I was just debugging my coffee machine.',
  ],
  'classroom': [
    'Welcome to my classroom! Pick a topic. Every expert once printed "Hello, World".',
    'Remember: arrays start at zero. So does my patience on Monday mornings.',
    'In my day we debugged with punch cards. You young coders have it easy!',
  ],
  'lab': [
    'The Code Lab! Where code compiles... eventually.',
    'Compile early, compile often, and read the error messages. They are trying to help!',
    'Mind the semicolon. I taught C before you were born, and I still forget it.',
  ],
  'complete': [
    'Splendid work, {name}! That deserves a gold star.',
    'Level cleared! That took O(1) effort... well, maybe O(n).',
    'Bravo! You have made this old teacher very proud.',
  ],
};

/// Mr. Lam, the old CS teacher. He is a marionette that hangs on ONE
/// string and lives on every screen once a student is logged in (see
/// `lam_puppet.dart`). He never leaves – tap him to chat.
///
/// Drop `const MrLam('event')` into any screen (as before) to make him say a
/// random line for that event. `MrLam.pending()` says whatever event
/// `MrLam.queued` was set to before navigating (used when the screen that
/// finishes a level is replaced).
class MrLam extends StatefulWidget {
  final String? event;
  static String? queued;
  const MrLam(this.event, {super.key});
  const MrLam.pending({super.key}) : event = null;

  /// A random line for [event] with the student's name filled in.
  static String? lineFor(String event) {
    final lines = _lines[event];
    if (lines == null) return null;
    final name = AuthService.currentStudent?.displayName ?? 'my friend';
    return lines[Random().nextInt(lines.length)].replaceAll('{name}', name);
  }

  @override
  State<MrLam> createState() => _MrLamState();
}

class _MrLamState extends State<MrLam> {
  @override
  void initState() {
    super.initState();
    final e = widget.event ?? MrLam.queued;
    if (widget.event == null) MrLam.queued = null;
    final text = e == null ? null : MrLam.lineFor(e);
    if (text == null) return;
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) LamPuppet.say(text);
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

// =====================================================================
// MR. LAM ARTWORK (shared by the puppet and the small face in tips)
// Drawn in a 130 x 205 box.
// =====================================================================

class GrandpaPainter extends CustomPainter {
  /// 0..1 – how far the puppet strings pull the hands up (alternating).
  final double armLift;
  GrandpaPainter({this.armLift = 0});

  static Offset leftHand(double lift) => Offset(30, 130 - 16 * lift);
  static Offset rightHand(double lift) => Offset(92, 130 - 16 * (1 - lift));

  static final Paint _outline = Paint()
    ..color = const Color(0xFF3A2A22)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.5
    ..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 130, size.height / 205);
    void fillStroke(Path p, Color c) {
      canvas.drawPath(p, Paint()..color = c);
      canvas.drawPath(p, _outline);
    }

    // legs + shoes
    for (final x in [42.0, 62.0]) {
      fillStroke(
        Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, 124, 17, 64), const Radius.circular(5))),
        const Color(0xFFA3A3A0),
      );
    }
    canvas.drawOval(Rect.fromCenter(center: const Offset(48, 191), width: 26, height: 12), Paint()..color = const Color(0xFF6B4430));
    canvas.drawOval(Rect.fromCenter(center: const Offset(74, 191), width: 26, height: 12), Paint()..color = const Color(0xFF6B4430));

    // sweater
    fillStroke(
      Path()
        ..moveTo(34, 78)
        ..quadraticBezierTo(60, 62, 88, 78)
        ..lineTo(90, 132)
        ..quadraticBezierTo(60, 140, 32, 132)
        ..close(),
      const Color(0xFF8E3B3B),
    );
    canvas.drawPath(
      Path()
        ..moveTo(36, 126)
        ..quadraticBezierTo(60, 133, 86, 126),
      Paint()
        ..color = const Color(0xFFA65151)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    // green shawl drapes
    fillStroke(
      Path()
        ..moveTo(40, 72)
        ..quadraticBezierTo(20, 110, 24, 170)
        ..lineTo(42, 168)
        ..quadraticBezierTo(40, 120, 50, 76)
        ..close(),
      const Color(0xFF6E9A4A),
    );
    fillStroke(
      Path()
        ..moveTo(82, 72)
        ..quadraticBezierTo(102, 110, 98, 170)
        ..lineTo(80, 168)
        ..quadraticBezierTo(82, 120, 72, 76)
        ..close(),
      const Color(0xFF6E9A4A),
    );

    // arms (hands follow the strings)
    final arm = Paint()
      ..color = const Color(0xFF8E3B3B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 15
      ..strokeCap = StrokeCap.round;
    final lh = leftHand(armLift), rh = rightHand(armLift);
    canvas.drawPath(
      Path()
        ..moveTo(34, 80)
        ..quadraticBezierTo(18, 102, lh.dx, lh.dy - 4),
      arm,
    );
    canvas.drawPath(
      Path()
        ..moveTo(88, 80)
        ..quadraticBezierTo(104, 102, rh.dx, rh.dy - 4),
      arm,
    );
    for (final hand in [lh, rh]) {
      final p = Path()..addOval(Rect.fromCircle(center: hand, radius: 7.5));
      fillStroke(p, const Color(0xFFF4C7A6));
    }

    // neck + head
    canvas.drawRect(const Rect.fromLTWH(54, 60, 14, 12), Paint()..color = const Color(0xFFF4C7A6));
    paintHead(canvas);
  }

  /// Head drawn in the same 130 x 205 coordinate space (centre 61,40).
  static void paintHead(Canvas canvas) {
    final skin = Path()..addOval(Rect.fromCircle(center: const Offset(61, 40), radius: 23));
    canvas.drawPath(skin, Paint()..color = const Color(0xFFF6CBAA));
    canvas.drawPath(skin, _outline);
    canvas.drawOval(Rect.fromCenter(center: const Offset(54, 24), width: 18, height: 8), Paint()..color = Colors.white.withValues(alpha: .6));

    final hairFill = Paint()..color = const Color(0xFFF7F7F5);
    final hairLine = Paint()
      ..color = const Color(0xFF9A9A9A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final lHair = Path()
      ..moveTo(38, 36)
      ..relativeQuadraticBezierTo(-10, -4, -6, 8)
      ..relativeQuadraticBezierTo(-6, 4, 2, 10)
      ..relativeQuadraticBezierTo(2, 6, 8, 2);
    final rHair = Path()
      ..moveTo(84, 36)
      ..relativeQuadraticBezierTo(10, -4, 6, 8)
      ..relativeQuadraticBezierTo(6, 4, -2, 10)
      ..relativeQuadraticBezierTo(-2, 6, -8, 2);
    for (final p in [lHair, rHair]) {
      canvas.drawPath(p, hairFill);
      canvas.drawPath(p, hairLine);
    }
    final brow = Paint()
      ..color = const Color(0xFFEEEEEE)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(Path()..moveTo(46, 32)..relativeQuadraticBezierTo(5, -4, 10, -1), brow);
    canvas.drawPath(Path()..moveTo(66, 31)..relativeQuadraticBezierTo(5, -3, 10, 1), brow);

    final glass = Paint()
      ..color = const Color(0xFF2B2B2B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final c in const [Offset(52, 40), Offset(70, 40)]) {
      canvas.drawCircle(c, 7, Paint()..color = Colors.white.withValues(alpha: .35));
      canvas.drawCircle(c, 7, glass);
      canvas.drawCircle(c + const Offset(0, 1), 1.8, Paint()..color = const Color(0xFF2B2B2B));
    }
    canvas.drawLine(const Offset(59, 40), const Offset(63, 40), glass);

    final stache = Path()
      ..moveTo(47, 52)
      ..relativeQuadraticBezierTo(7, -6, 14, -1)
      ..relativeQuadraticBezierTo(7, -5, 14, 1)
      ..relativeQuadraticBezierTo(-6, 6, -14, 2)
      ..relativeQuadraticBezierTo(-8, 4, -14, -2)
      ..close();
    canvas.drawPath(stache, hairFill);
    canvas.drawPath(stache, hairLine..strokeWidth = 1);
    canvas.drawPath(
      Path()
        ..moveTo(55, 57)
        ..relativeQuadraticBezierTo(6, 4, 12, 0),
      Paint()
        ..color = const Color(0xFF7A3B2B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
  }

  @override
  bool shouldRepaint(covariant GrandpaPainter old) => old.armLift != armLift;
}

/// Mr. Lam's face in a yellow circle – used in tip strips.
class LamFace extends StatelessWidget {
  final double size;
  const LamFace({super.key, this.size = 44});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3C9),
        shape: BoxShape.circle,
        border: Border.all(color: LamColors.ink, width: 2.5),
      ),
      child: ClipOval(child: CustomPaint(painter: _FacePainter())),
    );
  }
}

class _FacePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // map the 54x54 box around the head (34..88, 12..66) into the circle
    final s = size.width / 54;
    canvas.scale(s);
    canvas.translate(-34, -12);
    GrandpaPainter.paintHead(canvas);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// A static (non-animated) Mr. Lam standing on the meadow.
class MrLamFigure extends StatelessWidget {
  final double width;
  const MrLamFigure({super.key, this.width = 110});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: width,
        height: width * 205 / 130,
        child: CustomPaint(painter: GrandpaPainter()),
      );
}
