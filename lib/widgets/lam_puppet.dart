import 'dart:math';

import 'package:flutter/material.dart';

import '../screens/lam_chat_screen.dart';
import '../services/auth_service.dart';
import '../services/tracking_service.dart';
import '../theme/app_theme.dart';
import 'mr_lam.dart';

/// Controls the floating Mr. Lam puppet that hangs over every screen.
class LamPuppet {
  /// Lets the puppet (which lives above the Navigator) open the chat.
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  /// What Mr. Lam is saying right now (null = nothing).
  static final ValueNotifier<String?> speech = ValueNotifier<String?>(null);

  /// True while the chat screen is open (the floating puppet hides – he is
  /// hanging in the chat header instead).
  static final ValueNotifier<bool> chatOpen = ValueNotifier<bool>(false);

  static int _sayId = 0;
  static bool _introduced = false;

  /// Show a speech bubble for a few seconds. Mr. Lam himself stays put.
  static void say(String text, {Duration duration = const Duration(seconds: 8)}) {
    final id = ++_sayId;
    speech.value = text;
    Future.delayed(duration, () {
      if (_sayId == id) speech.value = null;
    });
  }

  static Future<void> openChat() async {
    final nav = navigatorKey.currentState;
    if (nav == null || chatOpen.value) return;
    speech.value = null;
    chatOpen.value = true;
    try {
      await nav.push(LamChatScreen.route());
    } finally {
      chatOpen.value = false;
    }
  }
}

/// Put this around the whole app (MaterialApp.builder). While a student is
/// logged in, Mr. Lam hangs on his single string over every page.
class PuppetHost extends StatelessWidget {
  final Widget child;
  const PuppetHost({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    // counts every tap/click for the teacher dashboard without blocking it
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => TrackingService.tap(),
      child: _stack(),
    );
  }

  Widget _stack() {
    return Stack(
      children: [
        Positioned.fill(child: child),
        Positioned.fill(
          child: ValueListenableBuilder<Student?>(
            valueListenable: AuthService.session,
            builder: (context, student, _) {
              if (student == null || student.isTeacher) return const SizedBox.shrink();
              return ValueListenableBuilder<bool>(
                valueListenable: LamPuppet.chatOpen,
                builder: (context, open, _) => _PuppetLayer(hidden: open),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _PuppetLayer extends StatefulWidget {
  final bool hidden;
  const _PuppetLayer({required this.hidden});

  @override
  State<_PuppetLayer> createState() => _PuppetLayerState();
}

class _PuppetLayerState extends State<_PuppetLayer> with TickerProviderStateMixin {
  static const double puppetW = 74;
  static const double puppetH = puppetW * 205 / 130;

  // first appearance: lowered from the top, the string catches him
  late final AnimationController _drop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );
  late final Animation<double> _dropCurve = CurvedAnimation(parent: _drop, curve: Curves.elasticOut);

  // tap: thrown down the string, then the chat opens
  late final AnimationController _plunge = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 480),
  );
  late final Animation<double> _plungeCurve = CurvedAnimation(parent: _plunge, curve: Curves.easeInCubic);

  // back from the chat: a little jiggle on the string
  late final AnimationController _jiggle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  late final AnimationController _sway = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..repeat(reverse: true);

  double? _x; // left edge; the student can drag him sideways
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _drop.forward();
    if (!LamPuppet._introduced) {
      LamPuppet._introduced = true;
      Future.delayed(const Duration(milliseconds: 1600), () {
        if (mounted && LamPuppet.speech.value == null) {
          LamPuppet.say('psst! tap me whenever you have a question. drag me if I am in the way.');
        }
      });
    }
  }

  @override
  void didUpdateWidget(covariant _PuppetLayer old) {
    super.didUpdateWidget(old);
    if (old.hidden && !widget.hidden) {
      // back from the chat – he is hanging right where he was
      _plunge.value = 0;
      _jiggle.forward(from: 0);
      _busy = false;
    }
  }

  @override
  void dispose() {
    _drop.dispose();
    _plunge.dispose();
    _jiggle.dispose();
    _sway.dispose();
    super.dispose();
  }

  Future<void> _throwDown() async {
    if (_busy) return;
    _busy = true;
    LamPuppet.speech.value = null;
    await _plunge.forward(from: 0);
    if (!mounted) return;
    await LamPuppet.openChat();
    if (mounted) _busy = false;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.hidden) return const SizedBox.shrink();
    final pad = MediaQuery.paddingOf(context);

    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth, h = box.maxHeight;
      final double x = (_x ?? 8.0).clamp(0.0, max(0.0, w - puppetW)).toDouble();
      final restTop = h - pad.bottom - 96 - puppetH;
      const startTop = -puppetH - 30;
      final anchor = Offset(x + puppetW / 2, -12);

      return AnimatedBuilder(
        animation: Listenable.merge([_drop, _plunge, _jiggle, _sway]),
        builder: (context, _) {
          final dropTop = startTop + (restTop - startTop) * _dropCurve.value;
          final top = dropTop + (h + 40 - restTop) * _plungeCurve.value;
          final s = Curves.easeInOut.transform(_sway.value) - .5;
          final jig = sin(_jiggle.value * pi * 6) * (1 - _jiggle.value) * .12;
          final angle = s * .05 + jig;
          final onLeft = x + puppetW / 2 < w / 2;
          final bubbleW = min(w - puppetW - 28, 280.0);

          return Stack(children: [
            // the one string
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: LamStringPainter(
                    anchor: anchor,
                    angle: angle,
                    head: Offset(x + puppetW * 61 / 130, top + puppetW * 18 / 130),
                  ),
                ),
              ),
            ),
            // Mr. Lam
            Positioned(
              left: x,
              top: top,
              width: puppetW,
              height: puppetH,
              child: Transform.rotate(
                angle: angle,
                origin: Offset(0, anchor.dy - (top + puppetH / 2)),
                child: Semantics(
                  button: true,
                  label: 'Ask Mr. Lam',
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _throwDown,
                    onHorizontalDragUpdate: (d) => setState(() => _x = x + d.delta.dx),
                    child: CustomPaint(painter: GrandpaPainter(armLift: .35 + s * .5)),
                  ),
                ),
              ),
            ),
            // speech bubble
            ValueListenableBuilder<String?>(
              valueListenable: LamPuppet.speech,
              builder: (context, text, _) {
                if (text == null || bubbleW < 120 || _plunge.value > 0) return const SizedBox.shrink();
                return Positioned(
                  left: onLeft ? x + puppetW - 2 : null,
                  right: onLeft ? null : w - x - 2,
                  width: bubbleW,
                  bottom: h - (top + puppetH * .38),
                  child: TweenAnimationBuilder<double>(
                    key: ValueKey(text),
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 260),
                    builder: (context, t, child) => Opacity(opacity: t, child: child),
                    child: GestureDetector(
                      onTap: _throwDown,
                      child: _SpeechBubble(text: text, tailLeft: onLeft),
                    ),
                  ),
                );
              },
            ),
          ]);
        },
      );
    });
  }
}

class _SpeechBubble extends StatelessWidget {
  final String text;
  final bool tailLeft;
  const _SpeechBubble({required this.text, required this.tailLeft});

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: CustomPaint(
        painter: _TailPainter(tailLeft),
        child: Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: LamColors.ink, width: 3),
            boxShadow: const [BoxShadow(color: Color(0x26000000), blurRadius: 14, offset: Offset(0, 6))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('mr. lam · tap to chat', style: LamText.small(color: LamColors.skyText)),
              const SizedBox(height: 4),
              TweenAnimationBuilder<int>(
                tween: IntTween(begin: 0, end: text.length),
                duration: Duration(milliseconds: text.length * 26),
                builder: (context, n, _) => Text.rich(
                  TextSpan(
                    style: LamText.h(15, weight: FontWeight.w700).copyWith(height: 1.25),
                    children: [
                      TextSpan(text: text.substring(0, n)),
                      TextSpan(text: text.substring(n), style: const TextStyle(color: Colors.transparent)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TailPainter extends CustomPainter {
  final bool left;
  _TailPainter(this.left);

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height - 18.5;
    final a = left ? 18.0 : size.width - 40;
    final tip = left ? 2.0 : size.width - 2;
    final path = Path()
      ..moveTo(a, y)
      ..lineTo(tip, size.height)
      ..lineTo(a + 22, y);
    canvas.drawPath(Path.from(path)..close(), Paint()..color = Colors.white);
    canvas.drawPath(
      path,
      Paint()
        ..color = LamColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _TailPainter old) => old.left != left;
}

/// Mr. Lam's single marionette string, from above the screen to his head.
class LamStringPainter extends CustomPainter {
  final Offset anchor;
  final double angle;
  final Offset head;
  const LamStringPainter({required this.anchor, required this.angle, required this.head});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(anchor.dx, anchor.dy);
    canvas.rotate(angle);
    canvas.translate(-anchor.dx, -anchor.dy);
    canvas.drawLine(
      anchor,
      head,
      Paint()
        ..color = LamColors.ink.withValues(alpha: .8)
        ..strokeWidth = 1.6,
    );
    canvas.drawCircle(head, 2.6, Paint()..color = LamColors.ink);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant LamStringPainter old) =>
      old.anchor != anchor || old.angle != angle || old.head != head;
}

