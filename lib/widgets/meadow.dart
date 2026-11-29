import 'dart:math';

import 'package:flutter/material.dart';

import '../services/analytics_service.dart';
import '../services/tracking_service.dart';
import '../theme/app_theme.dart';
import 'mr_lam.dart';
import 'streak_flame.dart';

// =====================================================================
// MEADOW BACKGROUND – sky, watercolour clouds, rolling hills, trees,
// flowers. [hills] is the fraction of the screen height the hills cover.
// =====================================================================

class MeadowBackground extends StatelessWidget {
  final double hills;
  final bool trees;
  final int flowers;
  final int seed;
  final bool farHill;

  const MeadowBackground({
    super.key,
    this.hills = 0.3,
    this.trees = true,
    this.flowers = 12,
    this.seed = 3,
    this.farHill = true,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        painter: _MeadowPainter(hills, trees, flowers, seed, farHill),
        size: Size.infinite,
      ),
    );
  }
}

class _MeadowPainter extends CustomPainter {
  final double hills;
  final bool trees;
  final int flowers;
  final int seed;
  final bool farHill;

  _MeadowPainter(this.hills, this.trees, this.flowers, this.seed, this.farHill);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, hgt = size.height;
    final rect = Offset.zero & size;

    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [LamColors.sky1, LamColors.sky2, LamColors.sky3, LamColors.sky4],
          stops: [0, .34, .68, 1],
        ).createShader(rect),
    );

    // clouds
    final r = Random(seed);
    final skyH = hgt * (1 - hills);
    final cloudSpots = [
      Offset(w * .78, skyH * .10),
      Offset(w * .2, skyH * .30),
      Offset(w * .86, skyH * .52),
    ];
    for (var i = 0; i < cloudSpots.length; i++) {
      _cloud(canvas, cloudSpots[i], (w / 412) * (.95 - i * .15) * (0.85 + r.nextDouble() * .3), i == 2 ? .85 : 1);
    }

    final h = hgt * hills;
    if (h <= 4) return;
    final top = hgt - h;
    final sx = w / 412;
    final k = (h / 330).clamp(0.45, 1.0).toDouble();
    double y(double v) => top + v * k;

    canvas.save();
    canvas.clipRect(rect);

    if (farHill) {
      final far = Path()
        ..moveTo(0, y(46))
        ..cubicTo(70 * sx, y(8), 150 * sx, y(4), 230 * sx, y(30))
        ..cubicTo(300 * sx, y(50), 360 * sx, y(6), w, y(26))
        ..lineTo(w, hgt)
        ..lineTo(0, hgt)
        ..close();
      canvas.drawPath(far, Paint()..color = LamColors.grassFar);
      final field = Path()
        ..moveTo(250 * sx, y(40))
        ..lineTo(300 * sx, y(18))
        ..lineTo(360 * sx, y(34))
        ..close();
      canvas.drawPath(field, Paint()..color = const Color(0xD9F6E08A));
      if (trees) {
        _tree(canvas, Offset(52 * sx, y(96)), .9 * k, 2);
        _tree(canvas, Offset(92 * sx, y(112)), .7 * k, 0);
      }
    }

    final mid = Path()
      ..moveTo(0, y(108))
      ..cubicTo(90 * sx, y(66), 200 * sx, y(84), 280 * sx, y(100))
      ..cubicTo(340 * sx, y(112), 380 * sx, y(70), w, y(76))
      ..lineTo(w, hgt)
      ..lineTo(0, hgt)
      ..close();
    canvas.drawPath(mid, Paint()..color = LamColors.grassMid);

    final front = Path()
      ..moveTo(0, y(170))
      ..cubicTo(110 * sx, y(128), 260 * sx, y(156), w, y(134))
      ..lineTo(w, hgt)
      ..lineTo(0, hgt)
      ..close();
    canvas.drawPath(
      front,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [LamColors.grassFront, Color(0xFF7DB54A)],
        ).createShader(Rect.fromLTRB(0, y(128), w, hgt)),
    );

    // grass ticks
    final tick = Paint()
      ..color = LamColors.grassDeep.withValues(alpha: .55)
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final grassTop = y(165);
    if (hgt - grassTop > 20) {
      for (var i = 0; i < 40; i++) {
        final x = r.nextDouble() * w;
        final yy = grassTop + r.nextDouble() * (hgt - grassTop);
        canvas.drawLine(Offset(x, yy), Offset(x + 2, yy - 7), tick);
        canvas.drawLine(Offset(x + 4, yy), Offset(x + 3, yy - 6), tick);
        canvas.drawLine(Offset(x + 7, yy), Offset(x + 9, yy - 5), tick);
      }
      const cols = [Color(0xFFF59E5B), Colors.white, Color(0xFFF7C948), Color(0xFFF28C8C)];
      for (var i = 0; i < flowers; i++) {
        final x = 20 + r.nextDouble() * (w - 40);
        final yy = grassTop + 8 + r.nextDouble() * max(1.0, hgt - grassTop - 20);
        _flower(canvas, Offset(x, yy), cols[i % 4], 2.6 + r.nextDouble() * 1.6);
      }
    }
    canvas.restore();
  }

  void _cloud(Canvas c, Offset o, double s, double opacity) {
    c.save();
    c.translate(o.dx, o.dy);
    c.scale(s);
    final shade = Paint()..color = const Color(0xFFCFE7F4).withValues(alpha: opacity);
    final white = Paint()
      ..color = Colors.white.withValues(alpha: opacity)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.1);
    c.drawOval(Rect.fromCenter(center: const Offset(0, 14), width: 156, height: 32), shade);
    c.drawOval(Rect.fromCenter(center: const Offset(-38, 4), width: 68, height: 36), white);
    c.drawOval(Rect.fromCenter(center: const Offset(-6, -8), width: 72, height: 52), white);
    c.drawOval(Rect.fromCenter(center: const Offset(34, 0), width: 68, height: 40), white);
    c.drawOval(Rect.fromCenter(center: const Offset(60, 8), width: 44, height: 24), white);
    c.drawOval(Rect.fromCenter(center: const Offset(-62, 10), width: 40, height: 20), white);
    c.restore();
  }

  @override
  bool shouldRepaint(covariant _MeadowPainter old) =>
      old.hills != hills || old.trees != trees || old.flowers != flowers || old.seed != seed || old.farHill != farHill;
}

void _flower(Canvas c, Offset o, Color col, double r) {
  final p = Paint()..color = col;
  for (var i = 0; i < 5; i++) {
    final a = i * 72 * pi / 180;
    c.drawCircle(o + Offset(cos(a) * r * 1.1, sin(a) * r * 1.1), r, p);
  }
  c.drawCircle(o, r * .75, Paint()..color = const Color(0xFFFFF1B8));
}

void _tree(Canvas c, Offset o, double s, int tone) {
  const crowns = [Color(0xFF9DCB62), Color(0xFF8BC152), Color(0xFFB2D879)];
  const his = [Color(0xFFB9DD86), Color(0xFFA5D06E), Color(0xFFCBE6A0)];
  c.save();
  c.translate(o.dx, o.dy);
  c.scale(s);
  final trunk = Path()
    ..moveTo(-5, 0)
    ..lineTo(-4, -46)
    ..lineTo(4, -46)
    ..lineTo(6, 0)
    ..close();
  c.drawPath(trunk, Paint()..color = const Color(0xFF8A5A3B));
  c.drawOval(Rect.fromCenter(center: const Offset(0, -72), width: 60, height: 72), Paint()..color = crowns[tone]);
  c.drawOval(Rect.fromCenter(center: const Offset(-7, -80), width: 34, height: 40), Paint()..color = his[tone].withValues(alpha: .8));
  final arc = Paint()
    ..color = his[tone]
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.2;
  c.drawPath(Path()..moveTo(-16, -62)..quadraticBezierTo(0, -52, 16, -62), arc);
  c.drawPath(Path()..moveTo(-20, -76)..quadraticBezierTo(0, -64, 20, -76), arc);
  c.restore();
}

/// Paints a single storybook tree – handy for decorating paths.
class MeadowTree extends StatelessWidget {
  final double scale;
  final int tone;
  const MeadowTree({super.key, this.scale = .7, this.tone = 0});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 64 * scale,
        height: 112 * scale,
        child: CustomPaint(painter: _TreePainter(scale, tone)),
      );
}

class _TreePainter extends CustomPainter {
  final double s;
  final int tone;
  _TreePainter(this.s, this.tone);
  @override
  void paint(Canvas canvas, Size size) => _tree(canvas, Offset(size.width / 2, size.height), s, tone);
  @override
  bool shouldRepaint(covariant _TreePainter old) => old.s != s || old.tone != tone;
}

// =====================================================================
// PAGE SCAFFOLD
// =====================================================================

/// Meadow backdrop + transparent Scaffold + storybook top bar with a back
/// button. Use it instead of `Scaffold` on every screen.
class MeadowScaffold extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget body;
  final List<Widget> actions;
  final bool showStats;
  final double hills;
  final bool trees;
  final int flowers;
  final int seed;
  final bool farHill;
  final VoidCallback? onBack;
  final WidgetBuilder? backFallback;
  final bool showBack;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final FloatingActionButtonLocation? floatingActionButtonLocation;
  final bool? resizeToAvoidBottomInset;

  const MeadowScaffold({
    super.key,
    required this.title,
    required this.body,
    this.subtitle,
    this.actions = const [],
    this.showStats = false,
    this.hills = 0.18,
    this.trees = false,
    this.flowers = 6,
    this.seed = 3,
    this.farHill = false,
    this.onBack,
    this.backFallback,
    this.showBack = true,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.floatingActionButtonLocation,
    this.resizeToAvoidBottomInset,
  });

  @override
  Widget build(BuildContext context) {
    TrackingService.screen = title.toLowerCase(); // for app-time per screen
    return Stack(
      children: [
        Positioned.fill(
          child: MeadowBackground(hills: hills, trees: trees, flowers: flowers, seed: seed, farHill: farHill),
        ),
        Scaffold(
          backgroundColor: Colors.transparent,
          appBar: LamTopBar(
            title: title,
            subtitle: subtitle,
            actions: [...actions, if (showStats) const StatChips()],
            onBack: onBack,
            backFallback: backFallback,
            showBack: showBack,
          ),
          body: body,
          bottomNavigationBar: bottomNavigationBar,
          floatingActionButton: floatingActionButton,
          floatingActionButtonLocation: floatingActionButtonLocation,
          resizeToAvoidBottomInset: resizeToAvoidBottomInset,
        ),
      ],
    );
  }
}

/// The storybook top bar: round back button, lowercase title, chips.
class LamTopBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final VoidCallback? onBack;
  final WidgetBuilder? backFallback;
  final bool showBack;

  const LamTopBar({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.onBack,
    this.backFallback,
    this.showBack = true,
  });

  @override
  Size get preferredSize => const Size.fromHeight(76);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
        child: Row(
          children: [
            if (showBack) ...[
              LamBackButton(onPressed: onBack, fallback: backFallback),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title.toLowerCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: LamText.h(24),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: LamText.small(color: LamColors.skyText),
                    ),
                  ],
                ],
              ),
            ),
            for (final a in actions) ...[const SizedBox(width: 6), a],
          ],
        ),
      ),
    );
  }
}

/// Round white back button with an ink outline. Pops when it can; when the
/// screen is the root of the stack (it was opened with pushReplacement) it
/// replaces itself with [fallback] so every page always has a way back.
class LamBackButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final WidgetBuilder? fallback;
  const LamBackButton({super.key, this.onPressed, this.fallback});

  void _go(BuildContext context) {
    if (onPressed != null) {
      onPressed!();
      return;
    }
    final nav = Navigator.of(context);
    if (nav.canPop()) {
      nav.maybePop();
    } else if (fallback != null) {
      nav.pushReplacement(MaterialPageRoute(builder: fallback!));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Back',
      child: LamCircleButton(
        onTap: () => _go(context),
        child: const Icon(Icons.arrow_back_ios_new_rounded, size: 19, color: LamColors.ink),
      ),
    );
  }
}

class LamCircleButton extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double size;
  final Color color;
  const LamCircleButton({super.key, required this.child, this.onTap, this.size = 44, this.color = Colors.white});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      shape: const CircleBorder(side: BorderSide(color: LamColors.ink, width: 2.5)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(width: size, height: size, child: Center(child: child)),
      ),
    );
  }
}

// =====================================================================
// BUTTONS, CARDS, CHIPS
// =====================================================================

/// The signature sunny-yellow pill button.
class LamPill extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final Color color;
  final double height;
  final double fontSize;
  final IconData? icon;
  final bool outlined;
  final Widget? child;

  const LamPill({
    super.key,
    required this.label,
    this.onTap,
    this.color = LamColors.yellow,
    this.height = 56,
    this.fontSize = 20,
    this.icon,
    this.outlined = false,
    this.child,
  });

  const LamPill.white({
    super.key,
    required this.label,
    this.onTap,
    this.height = 56,
    this.fontSize = 19,
    this.icon,
    this.outlined = false,
    this.child,
  }) : color = Colors.white;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final bg = enabled ? color : LamColors.locked;
    return Container(
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(height),
        boxShadow: enabled
            ? const [BoxShadow(color: Color(0x292D5A78), blurRadius: 12, offset: Offset(0, 5))]
            : null,
      ),
      child: Material(
        color: bg,
        shape: StadiumBorder(
          side: outlined ? const BorderSide(color: LamColors.ink, width: 3) : BorderSide.none,
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Center(
              child: child ??
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (icon != null) ...[
                          Icon(icon, size: fontSize + 2, color: enabled ? LamColors.ink : LamColors.lockedText),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          label.toLowerCase(),
                          style: LamText.h(fontSize, color: enabled ? LamColors.ink : LamColors.lockedText),
                        ),
                      ],
                    ),
                  ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Cream storybook card.
class LamCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final Color color;
  final double radius;
  final bool highlight;
  final bool outlined;
  final VoidCallback? onTap;

  const LamCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.margin,
    this.color = LamColors.cream,
    this.radius = 22,
    this.highlight = false,
    this.outlined = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final body = Padding(padding: padding, child: child);
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: outlined ? Border.all(color: LamColors.ink, width: 2.5) : null,
        boxShadow: [
          if (highlight) const BoxShadow(color: LamColors.yellow, spreadRadius: 4),
          const BoxShadow(color: Color(0x292D5578), blurRadius: 22, offset: Offset(0, 8)),
        ],
      ),
      child: onTap == null
          ? body
          : Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(radius),
                onTap: onTap,
                child: body,
              ),
            ),
    );
  }
}

/// Small rounded tag, e.g. "arrays", "concept".
class LamTag extends StatelessWidget {
  final String label;
  final Color color;
  const LamTag(this.label, {super.key, this.color = LamColors.orange});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(99)),
        child: Text(label.toLowerCase(), style: LamText.b(11.5, weight: FontWeight.w800, height: 1.2)),
      );
}

/// White translucent chip used in top bars ("🔥 7", "XP 1,240").
class LamChip extends StatelessWidget {
  final Widget leading;
  final String label;
  final VoidCallback? onTap;
  const LamChip({super.key, required this.leading, required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(7, 5, 10, 5),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .9),
          borderRadius: BorderRadius.circular(99),
          boxShadow: const [BoxShadow(color: Color(0x1F285078), blurRadius: 8, offset: Offset(0, 3))],
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          leading,
          const SizedBox(width: 5),
          Text(label, style: LamText.h(15)),
        ]),
      ),
    );
  }
}

class XpCoin extends StatelessWidget {
  final double size;
  const XpCoin({super.key, this.size = 18});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: LamColors.yellow,
          shape: BoxShape.circle,
          border: Border.all(color: LamColors.ink, width: size / 10),
        ),
        child: Text('XP', style: LamText.h(size * .42)),
      );
}

class FlameIcon extends StatelessWidget {
  final double size;
  const FlameIcon({super.key, this.size = 18});
  @override
  Widget build(BuildContext context) =>
      Icon(Icons.local_fire_department_rounded, size: size + 2, color: const Color(0xFFFF8A3D));
}

/// XP shown in the UI: 10 per correct quiz answer, 2 per attempt
/// (computed from the existing answer log – no new storage).
int xpFromLog(List<Map<String, dynamic>> log) =>
    log.fold<int>(0, (s, e) => s + (e['c'] == true ? 10 : 2));

String formatThousands(int n) {
  final s = n.toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return b.toString();
}

/// Streak + XP chips for top bars.
class StatChips extends StatelessWidget {
  const StatChips({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: Analytics.load(),
      builder: (context, _) {
        final xp = xpFromLog(Analytics.log);
        return Row(mainAxisSize: MainAxisSize.min, children: [
          LamChip(leading: const FlameIcon(), label: '${StreakData.current}'),
          const SizedBox(width: 6),
          LamChip(leading: const XpCoin(), label: formatThousands(xp)),
        ]);
      },
    );
  }
}

class LamProgressBar extends StatelessWidget {
  final double value;
  final double height;
  final Color color;
  final Color track;
  const LamProgressBar({
    super.key,
    required this.value,
    this.height = 10,
    this.color = LamColors.yellowDeep,
    this.track = const Color(0x1A1E1B18),
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value.clamp(0.0, 1.0).toDouble()),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        builder: (context, v, _) => LinearProgressIndicator(
          value: v,
          minHeight: height,
          color: color,
          backgroundColor: track,
        ),
      ),
    );
  }
}

// =====================================================================
// SPEECH: comic bubble + "tip strip" with Mr. Lam's face
// =====================================================================

class LamBubble extends StatelessWidget {
  final String text;
  final double fontSize;
  final bool tailLeft;
  const LamBubble(this.text, {super.key, this.fontSize = 15, this.tailLeft = true});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _BubblePainter(tailLeft),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 26),
        child: Text(text, textAlign: TextAlign.center, style: LamText.h(fontSize, weight: FontWeight.w700).copyWith(height: 1.2)),
      ),
    );
  }
}

class _BubblePainter extends CustomPainter {
  final bool tailLeft;
  _BubblePainter(this.tailLeft);

  @override
  void paint(Canvas canvas, Size size) {
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height - 14),
      Radius.elliptical(size.width * .46, (size.height - 14) * .5),
    );
    final tx = tailLeft ? size.width * .28 : size.width * .66;
    final tail = Path()
      ..moveTo(tx, size.height - 18)
      ..lineTo(tx + (tailLeft ? 2 : 16), size.height)
      ..lineTo(tx + 18, size.height - 18)
      ..close();
    final path = Path.combine(PathOperation.union, Path()..addRRect(body), tail);
    canvas.drawPath(path, Paint()..color = Colors.white);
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
  bool shouldRepaint(covariant _BubblePainter old) => old.tailLeft != tailLeft;
}

/// Mr. Lam's face next to an outlined comment box.
class LamTip extends StatelessWidget {
  final String text;
  const LamTip(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const LamFace(size: 46),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: LamColors.ink, width: 2.5),
            ),
            child: Text(text, style: LamText.h(13.5, weight: FontWeight.w700).copyWith(height: 1.25)),
          ),
        ),
      ],
    );
  }
}

// =====================================================================
// AVATAR ("me")
// =====================================================================

class LamAvatar extends StatelessWidget {
  final double size;
  const LamAvatar({super.key, this.size = 60});

  @override
  Widget build(BuildContext context) =>
      SizedBox(width: size, height: size, child: CustomPaint(painter: _AvatarPainter()));
}

class _AvatarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 60);
    canvas.drawCircle(const Offset(30, 30), 28, Paint()..color = Colors.white);
    canvas.drawCircle(
      const Offset(30, 30),
      28,
      Paint()
        ..color = const Color(0xFFE9B8B8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: const Offset(30, 30), radius: 25)));
    canvas.drawRect(const Rect.fromLTWH(0, 0, 60, 60), Paint()..color = const Color(0xFFFDF3E1));
    canvas.drawPath(
      Path()
        ..moveTo(12, 60)
        ..quadraticBezierTo(14, 42, 30, 42)
        ..quadraticBezierTo(46, 42, 48, 60)
        ..close(),
      Paint()..color = const Color(0xFFF7B733),
    );
    const hair = Color(0xFF5B3A29);
    canvas.drawPath(
      Path()
        ..moveTo(14, 34)
        ..quadraticBezierTo(12, 12, 30, 12)
        ..quadraticBezierTo(48, 12, 46, 34)
        ..quadraticBezierTo(48, 46, 40, 46)
        ..lineTo(20, 46)
        ..quadraticBezierTo(12, 46, 14, 34)
        ..close(),
      Paint()..color = hair,
    );
    canvas.drawRect(const Rect.fromLTWH(26, 34, 8, 9), Paint()..color = const Color(0xFFE9A985));
    canvas.drawOval(Rect.fromCenter(center: const Offset(30, 27), width: 21, height: 24), Paint()..color = const Color(0xFFF2BC96));
    canvas.drawPath(
      Path()
        ..moveTo(19, 24)
        ..quadraticBezierTo(24, 13, 38, 18)
        ..quadraticBezierTo(41, 21, 41, 25)
        ..quadraticBezierTo(32, 18, 19, 24)
        ..close(),
      Paint()..color = hair,
    );
    final eye = Paint()..color = const Color(0xFF2B2B2B);
    canvas.drawCircle(const Offset(26, 28), 1.4, eye);
    canvas.drawCircle(const Offset(34, 28), 1.4, eye);
    canvas.drawPath(
      Path()
        ..moveTo(27, 33)
        ..quadraticBezierTo(30, 35, 33, 33),
      Paint()
        ..color = const Color(0xFFB5583F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// =====================================================================
// HUB ICONS – pastel line art (streak calendar, stats bars, XP coin)
// =====================================================================

enum HubIcon { streak, stats, xp }

class HubIconArt extends StatelessWidget {
  final HubIcon kind;
  final double width;
  const HubIconArt(this.kind, {super.key, this.width = 86});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: width,
        height: width * 80 / 86,
        child: CustomPaint(painter: _HubIconPainter(kind)),
      );
}

class _HubIconPainter extends CustomPainter {
  final HubIcon kind;
  _HubIconPainter(this.kind);

  Paint _stroke(Color c, double w) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  Path _star(Offset c, double r) {
    final p = Path();
    for (var i = 0; i < 10; i++) {
      final rad = i.isEven ? r : r * .45;
      final a = -pi / 2 + i * pi / 5;
      final pt = c + Offset(cos(a) * rad, sin(a) * rad);
      if (i == 0) {
        p.moveTo(pt.dx, pt.dy);
      } else {
        p.lineTo(pt.dx, pt.dy);
      }
    }
    return p..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 86);
    switch (kind) {
      case HubIcon.streak:
        const purple = Color(0xFF6C5BB5);
        final cal = RRect.fromRectAndRadius(const Rect.fromLTWH(18, 10, 58, 56), const Radius.circular(7));
        canvas.drawRRect(cal, Paint()..color = Colors.white);
        canvas.drawRRect(cal, _stroke(purple, 2.6));
        final band = RRect.fromRectAndRadius(const Rect.fromLTWH(18, 10, 58, 14), const Radius.circular(7));
        canvas.drawRRect(band, Paint()..color = const Color(0xFFC9B8F5));
        canvas.drawRRect(band, _stroke(purple, 2.6));
        canvas.drawLine(const Offset(32, 4), const Offset(32, 16), _stroke(purple, 3));
        canvas.drawLine(const Offset(62, 4), const Offset(62, 16), _stroke(purple, 3));
        for (var r = 0; r < 3; r++) {
          for (var c = 0; c < 3; c++) {
            canvas.drawRRect(
              RRect.fromRectAndRadius(Rect.fromLTWH(37.0 + c * 12, 30.0 + r * 11, 8, 7), const Radius.circular(1.5)),
              Paint()..color = (r + c) % 3 == 0 ? const Color(0xFF7E6CCB) : const Color(0xFFB7A6EE),
            );
          }
        }
        final flame = Path()
          ..moveTo(18, 74)
          ..cubicTo(6, 70, 4, 58, 10, 50)
          ..cubicTo(12, 56, 15, 56, 16, 54)
          ..cubicTo(14, 46, 20, 38, 26, 36)
          ..cubicTo(25, 44, 32, 48, 34, 56)
          ..cubicTo(36, 66, 28, 74, 18, 74)
          ..close();
        canvas.drawPath(flame, Paint()..color = const Color(0xFFFF8A3D));
        canvas.drawPath(flame, _stroke(const Color(0xFFC4531B), 2));
        canvas.drawPath(
          Path()
            ..moveTo(19, 72)
            ..cubicTo(13, 70, 12, 63, 16, 59)
            ..cubicTo(18, 63, 21, 62, 22, 58)
            ..cubicTo(26, 62, 28, 70, 19, 72)
            ..close(),
          Paint()..color = LamColors.yellow,
        );
        canvas.drawPath(_star(const Offset(72, 70), 6), Paint()..color = LamColors.yellow);
        break;
      case HubIcon.stats:
        const line = Color(0xFF4A4A68);
        const bars = [
          [Color(0xFFF7C948), 52.0, 18.0],
          [Color(0xFF8FD694), 40.0, 32.0],
          [Color(0xFF7EC8F2), 30.0, 46.0],
          [Color(0xFFF7A6C1), 20.0, 60.0],
          [Color(0xFFB9A2F0), 34.0, 72.0],
        ];
        for (final b in bars) {
          final h = b[1] as double, x = b[2] as double;
          final rr = RRect.fromRectAndRadius(Rect.fromLTWH(x - 6, 72 - h, 12, h), const Radius.circular(2));
          canvas.drawRRect(rr, Paint()..color = b[0] as Color);
          canvas.drawRRect(rr, _stroke(line, 2));
        }
        canvas.drawLine(const Offset(6, 72), const Offset(82, 72), _stroke(line, 2.6));
        canvas.drawPath(
          Path()
            ..moveTo(48, 14)
            ..cubicTo(45, 10, 39, 13, 42, 18)
            ..lineTo(48, 24)
            ..lineTo(54, 18)
            ..cubicTo(57, 13, 51, 10, 48, 14)
            ..close(),
          Paint()..color = const Color(0xFFFF7B9C),
        );
        canvas.drawPath(_star(const Offset(11.5, 27.5), 5), Paint()..color = line);
        canvas.drawPath(_star(const Offset(77, 13), 4), Paint()..color = line);
        break;
      case HubIcon.xp:
        canvas.drawCircle(const Offset(42, 44), 30, Paint()..color = Colors.white);
        canvas.drawCircle(const Offset(42, 44), 30, _stroke(LamColors.ink, 3));
        canvas.drawCircle(const Offset(42, 44), 23, _stroke(LamColors.ink, 2.2));
        final tp = TextPainter(
          text: TextSpan(text: 'XP', style: LamText.h(25)),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(42 - tp.width / 2, 44 - tp.height / 2 + 1));
        final st = _star(const Offset(68, 16), 14);
        canvas.drawPath(st, Paint()..color = LamColors.yellow);
        canvas.drawPath(st, _stroke(const Color(0xFFE2A800), 1.5));
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _HubIconPainter old) => old.kind != kind;
}

// =====================================================================
// STATUS NODE – the round "done / now / locked" stepping stone
// =====================================================================

enum NodeState { done, now, open, locked }

class LamNode extends StatelessWidget {
  final NodeState state;
  final String label;
  final Color color;
  final double size;
  final VoidCallback? onTap;

  const LamNode({
    super.key,
    required this.state,
    required this.label,
    this.color = LamColors.orange,
    this.size = 56,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final locked = state == NodeState.locked;
    final bg = switch (state) {
      NodeState.done => color,
      NodeState.now => LamColors.yellow,
      NodeState.open => color,
      NodeState.locked => LamColors.locked,
    };
    final Widget inner = switch (state) {
      NodeState.done => Icon(Icons.check_rounded, size: size * .52, color: LamColors.ink),
      NodeState.locked => Icon(Icons.lock_rounded, size: size * .4, color: LamColors.lockedText),
      _ => Text(label, style: LamText.h(size * .44)),
    };
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: bg,
          border: Border.all(color: locked ? LamColors.lockedLine : LamColors.ink, width: 3),
          boxShadow: state == NodeState.now
              ? const [
                  BoxShadow(color: Color(0xBFFFFFFF), spreadRadius: 7),
                  BoxShadow(color: Color(0x2E000000), blurRadius: 14, offset: Offset(0, 8)),
                ]
              : const [BoxShadow(color: Color(0x1F000000), offset: Offset(0, 5))],
        ),
        child: inner,
      ),
    );
  }
}

// =====================================================================
// TOPIC BUILDING – the 3-floor storybook schoolhouse (learn/animate/master)
// =====================================================================

class FloorInfo {
  final String title;
  final String subtitle;
  final bool unlocked;
  final bool completed;
  final VoidCallback? onTap;
  const FloorInfo({
    required this.title,
    required this.subtitle,
    required this.unlocked,
    this.completed = false,
    this.onTap,
  });
}

class TopicBuildingView extends StatelessWidget {
  final String topic;
  final String subtitle;
  final FloorInfo master;
  final FloorInfo animate;
  final FloorInfo learn;
  final List<Widget> overlays;

  const TopicBuildingView({
    super.key,
    required this.topic,
    required this.subtitle,
    required this.master,
    required this.animate,
    required this.learn,
    this.overlays = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        MeadowScaffold(
          title: topic,
          subtitle: subtitle,
          showStats: true,
          hills: .3,
          flowers: 14,
          seed: 21,
          body: LayoutBuilder(
            builder: (context, c) {
              final w = min(c.maxWidth, 420.0);
              return SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 24),
                child: Center(
                  child: SizedBox(
                    width: w,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      child: Column(
                        children: [
                          SizedBox(height: 70, width: double.infinity, child: CustomPaint(painter: _RoofPainter())),
                          Container(
                            margin: const EdgeInsets.symmetric(horizontal: 14),
                            padding: const EdgeInsets.fromLTRB(12, 14, 12, 0),
                            decoration: const BoxDecoration(
                              color: Color(0xFFFFF4D8),
                              border: Border(
                                left: BorderSide(color: LamColors.ink, width: 3),
                                right: BorderSide(color: LamColors.ink, width: 3),
                              ),
                            ),
                            child: Column(
                              children: [
                                _FloorCard(floor: 3, info: master),
                                const SizedBox(height: 14),
                                _FloorCard(floor: 2, info: animate),
                                const SizedBox(height: 14),
                                _FloorCard(floor: 1, info: learn),
                                const SizedBox(height: 14),
                                Container(
                                  width: 48,
                                  height: 54,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFA8693E),
                                    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                                    border: Border(
                                      top: BorderSide(color: LamColors.ink, width: 3),
                                      left: BorderSide(color: LamColors.ink, width: 3),
                                      right: BorderSide(color: LamColors.ink, width: 3),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        ...overlays,
      ],
    );
  }
}

class _RoofPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final roof = Path()
      ..moveTo(4, h - 2)
      ..lineTo(w / 2, 4)
      ..lineTo(w - 4, h - 2)
      ..close();
    canvas.drawPath(roof, Paint()..color = const Color(0xFFE36F5A));
    canvas.drawPath(
      roof,
      Paint()
        ..color = LamColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(
      Path()
        ..moveTo(w * .14, h - 12)
        ..lineTo(w / 2, 12)
        ..lineTo(w * .86, h - 12),
      Paint()
        ..color = const Color(0xFFF29A84)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    final c = Offset(w / 2, h * .62);
    canvas.drawCircle(c, 15, Paint()..color = const Color(0xFFFFF7DD));
    final ink = Paint()
      ..color = LamColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(c, 15, ink);
    canvas.drawLine(c, c + const Offset(0, -9), ink);
    canvas.drawLine(c, c + const Offset(6, 4), ink);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _FloorCard extends StatelessWidget {
  final int floor;
  final FloorInfo info;
  const _FloorCard({required this.floor, required this.info});

  @override
  Widget build(BuildContext context) {
    final locked = !info.unlocked;
    final done = info.completed;
    final now = !locked && !done;
    return LamCard(
      color: locked ? const Color(0xFFEFEBE2) : LamColors.cream,
      highlight: now,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      onTap: locked ? null : info.onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('floor $floor', style: LamText.small()),
              const Spacer(),
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done ? LamColors.success : (now ? LamColors.yellow : const Color(0xFFD9D3C8)),
                  border: Border.all(color: locked ? LamColors.lockedLine : LamColors.ink, width: 2.5),
                ),
                child: Icon(
                  done ? Icons.check_rounded : (now ? Icons.play_arrow_rounded : Icons.lock_rounded),
                  size: 17,
                  color: locked ? LamColors.lockedText : LamColors.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(info.title.toLowerCase(), style: LamText.h(30, color: locked ? LamColors.lockedText : LamColors.ink)),
          const SizedBox(height: 6),
          Text(
            info.subtitle,
            style: LamText.b(13.5,
                weight: FontWeight.w800,
                color: done ? LamColors.successDark : (locked ? LamColors.lockedText : LamColors.ink)),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// CHALKBOARD – wooden-framed code panel
// =====================================================================

class Chalkboard extends StatelessWidget {
  final Widget child;
  final String? fileName;
  final EdgeInsetsGeometry padding;
  /// [expand]: fill the height it is given (e.g. an editor inside Expanded).
  final bool expand;
  const Chalkboard({super.key, required this.child, this.fileName, this.padding = const EdgeInsets.fromLTRB(14, 10, 14, 14), this.expand = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: LamColors.wood,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [BoxShadow(color: Color(0x2E000000), blurRadius: 22, offset: Offset(0, 10))],
      ),
      child: Container(
        decoration: BoxDecoration(color: LamColors.chalk, borderRadius: BorderRadius.circular(14)),
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (fileName != null) ...[
              Row(children: [
                for (final c in const [LamColors.coral, LamColors.yellow, LamColors.green])
                  Container(
                    width: 10,
                    height: 10,
                    margin: const EdgeInsets.only(right: 6),
                    decoration: BoxDecoration(color: c, shape: BoxShape.circle),
                  ),
                const SizedBox(width: 4),
                Flexible(child: Text(fileName!, style: LamText.code(12.5), overflow: TextOverflow.ellipsis)),
              ]),
              const SizedBox(height: 8),
            ],
            if (expand) Expanded(child: child) else child,
          ],
        ),
      ),
    );
  }
}
