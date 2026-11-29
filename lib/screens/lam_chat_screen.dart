import 'dart:math';

import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/lam_chat_service.dart';
import '../services/tracking_service.dart';
import '../theme/app_theme.dart';
import '../widgets/lam_puppet.dart';
import '../widgets/meadow.dart';
import '../widgets/mr_lam.dart';

/// "Ask Mr. Lam" – chat with the AI teacher. He explains, hints and reviews,
/// but never hands over complete code (enforced on the server).
class LamChatScreen extends StatefulWidget {
  const LamChatScreen({super.key});

  /// Slides up from the bottom, as if Mr. Lam was thrown down into it.
  static Route<void> route() => PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 380),
        reverseTransitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (_, __, ___) => const LamChatScreen(),
        transitionsBuilder: (_, anim, __, child) => SlideTransition(
          position: Tween(begin: const Offset(0, 1), end: Offset.zero)
              .animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
          child: child,
        ),
      );

  @override
  State<LamChatScreen> createState() => _LamChatScreenState();
}

class _LamChatScreenState extends State<LamChatScreen> with TickerProviderStateMixin {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  late final List<ChatMessage> _messages = LamChatService.historyForCurrentUser();
  bool _thinking = false;

  // Mr. Lam lands in the header on his string
  late final AnimationController _land = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  )..forward();
  late final AnimationController _sway = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..repeat(reverse: true);

  static const _suggestions = [
    'what is a stack, in simple words?',
    'why does my loop never stop?',
    'explain BFS like I am 10',
    'what does a segmentation fault mean?',
  ];

  @override
  void initState() {
    super.initState();
    TrackingService.screen = 'ask mr. lam';
    TrackingService.watchTyping(_input);
    if (_messages.isEmpty) {
      final name = AuthService.currentStudent?.displayName ?? 'my friend';
      _messages.add(ChatMessage(
        true,
        'Hello $name! Ask me anything about data structures, C or your lab work. '
        'I will explain, give hints and check your code – but I will never write the whole '
        'program for you. That is the fun part, and it is yours!',
      ));
    }
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    _land.dispose();
    _sway.dispose();
    super.dispose();
  }

  void _toBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send([String? preset]) async {
    final text = (preset ?? _input.text).trim();
    if (text.isEmpty || _thinking) return;
    _input.clear();
    setState(() {
      _messages.removeWhere((m) => m.failed);
      _messages.add(ChatMessage(false, text));
      _thinking = true;
    });
    _toBottom();
    try {
      final reply = await LamChatService.send(_messages);
      if (!mounted) return;
      setState(() => _messages.add(ChatMessage(true, reply)));
    } on ChatException catch (e) {
      if (!mounted) return;
      setState(() => _messages.add(ChatMessage(true, e.message, failed: true)));
    } finally {
      if (mounted) setState(() => _thinking = false);
      _toBottom();
    }
  }

  void _retry() {
    final lastUser = _messages.lastWhere((m) => !m.fromLam, orElse: () => const ChatMessage(false, ''));
    if (lastUser.text.isEmpty) return;
    setState(() {
      _messages.removeWhere((m) => m.failed);
      _messages.remove(lastUser);
    });
    _send(lastUser.text);
  }

  @override
  Widget build(BuildContext context) {
    final showSuggestions = _messages.length <= 1 && !_thinking;
    return Scaffold(
      backgroundColor: LamColors.sky4,
      body: Stack(
        children: [
          const Positioned.fill(child: MeadowBackground(hills: .07, flowers: 3, seed: 77, farHill: false)),
          Column(
            children: [
              _header(context),
              Expanded(
                child: ListView.builder(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(14, 6, 14, 12),
                  itemCount: _messages.length + (_thinking ? 1 : 0),
                  itemBuilder: (context, i) {
                    if (i == _messages.length) return const _ThinkingBubble();
                    final m = _messages[i];
                    return _Bubble(message: m, onRetry: m.failed ? _retry : null);
                  },
                ),
              ),
              if (showSuggestions)
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    itemCount: _suggestions.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, i) => ActionChip(
                      label: Text(_suggestions[i], style: LamText.h(13.5, weight: FontWeight.w700)),
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: LamColors.ink, width: 2),
                      shape: const StadiumBorder(),
                      onPressed: () => _send(_suggestions[i]),
                    ),
                  ),
                ),
              _composer(context),
            ],
          ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    const puppetW = 64.0;
    const puppetH = puppetW * 205 / 130;
    return SizedBox(
      height: top + 128,
      child: LayoutBuilder(builder: (context, box) {
        final w = box.maxWidth;
        final x = w - puppetW - 18;
        return AnimatedBuilder(
          animation: Listenable.merge([_land, _sway]),
          builder: (context, _) {
            final restTop = top + 22;
            const startTop = -puppetH;
            final t = Curves.elasticOut.transform(_land.value);
            final py = startTop + (restTop - startTop) * t;
            final angle = (Curves.easeInOut.transform(_sway.value) - .5) * .06;
            final anchor = Offset(x + puppetW / 2, -10);
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: LamStringPainter(
                      anchor: anchor,
                      angle: angle,
                      head: Offset(x + puppetW * 61 / 130, py + puppetW * 18 / 130),
                    ),
                  ),
                ),
                Positioned(
                  left: x,
                  top: py,
                  width: puppetW,
                  height: puppetH,
                  child: Transform.rotate(
                    angle: angle,
                    origin: Offset(0, anchor.dy - (py + puppetH / 2)),
                    child: CustomPaint(painter: GrandpaPainter(armLift: .5)),
                  ),
                ),
                Positioned(
                  left: 14,
                  right: puppetW + 30,
                  top: top + 14,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LamBackButton(onPressed: () => Navigator.of(context).maybePop()),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('ask mr. lam', style: LamText.h(26)),
                            const SizedBox(height: 4),
                            Text('explanations & hints · never full code',
                                style: LamText.small(color: LamColors.skyText)),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: .85),
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Row(mainAxisSize: MainAxisSize.min, children: [
                                const Icon(Icons.visibility_outlined, size: 14, color: LamColors.muted),
                                const SizedBox(width: 5),
                                Flexible(
                                  child: Text('your teacher can see the questions you ask',
                                      style: LamText.small().copyWith(fontSize: 11)),
                                ),
                              ]),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      }),
    );
  }

  Widget _composer(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 8, 12, 10),
        padding: const EdgeInsets.fromLTRB(16, 4, 6, 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: LamColors.ink, width: 2.5),
          boxShadow: const [BoxShadow(color: Color(0x292D5578), blurRadius: 16, offset: Offset(0, 6))],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: _input,
                minLines: 1,
                maxLines: 5,
                textInputAction: TextInputAction.newline,
                style: LamText.b(15.5, weight: FontWeight.w700),
                decoration: const InputDecoration(
                  hintText: 'ask a question or paste your code…',
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: LamCircleButton(
                size: 46,
                color: _thinking ? LamColors.locked : LamColors.yellow,
                onTap: _thinking ? null : () => _send(),
                child: const Icon(Icons.arrow_upward_rounded, color: LamColors.ink),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/* ----------------------------- message bubble ---------------------------- */

class _Bubble extends StatelessWidget {
  final ChatMessage message;
  final VoidCallback? onRetry;
  const _Bubble({required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final lam = message.fromLam;
    final maxW = MediaQuery.sizeOf(context).width * .8;
    final bubble = Container(
      constraints: BoxConstraints(maxWidth: maxW),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      decoration: BoxDecoration(
        color: message.failed
            ? const Color(0xFFFFE6E3)
            : lam
                ? Colors.white
                : LamColors.yellow,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(20),
          topRight: const Radius.circular(20),
          bottomLeft: Radius.circular(lam ? 4 : 20),
          bottomRight: Radius.circular(lam ? 20 : 4),
        ),
        border: Border.all(color: LamColors.ink, width: 2.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          ..._formatted(message.text),
          if (onRetry != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: TextButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('try again'),
              ),
            ),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: lam ? MainAxisAlignment.start : MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (lam) ...[const LamFace(size: 34), const SizedBox(width: 6)],
          Flexible(child: bubble),
        ],
      ),
    );
  }

  /// Tiny markdown: ```code blocks```, `inline code`, **bold**, and lines.
  List<Widget> _formatted(String text) {
    final out = <Widget>[];
    final parts = text.split('```');
    for (var i = 0; i < parts.length; i++) {
      var p = parts[i];
      if (i.isOdd) {
        // code block – drop the language tag on the first line
        final nl = p.indexOf('\n');
        if (nl >= 0 && !p.substring(0, nl).contains(' ')) p = p.substring(nl + 1);
        out.add(Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: LamColors.chalk, borderRadius: BorderRadius.circular(12)),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Text(p.trimRight(), style: LamText.code(12.5)),
          ),
        ));
      } else if (p.trim().isNotEmpty) {
        out.add(Text.rich(
          TextSpan(children: _inline(p.trim())),
          style: LamText.b(15, weight: FontWeight.w600, height: 1.4),
        ));
      }
    }
    return out;
  }

  List<InlineSpan> _inline(String text) {
    final spans = <InlineSpan>[];
    final re = RegExp(r'(`[^`]+`|\*\*[^*]+\*\*)');
    var pos = 0;
    for (final m in re.allMatches(text)) {
      if (m.start > pos) spans.add(TextSpan(text: text.substring(pos, m.start)));
      final t = m.group(0)!;
      if (t.startsWith('`')) {
        spans.add(TextSpan(
          text: t.substring(1, t.length - 1),
          style: LamText.code(13.5, color: LamColors.ink).copyWith(backgroundColor: const Color(0xFFF1ECDF)),
        ));
      } else {
        spans.add(TextSpan(text: t.substring(2, t.length - 2), style: const TextStyle(fontWeight: FontWeight.w800)));
      }
      pos = m.end;
    }
    if (pos < text.length) spans.add(TextSpan(text: text.substring(pos)));
    return spans;
  }
}

class _ThinkingBubble extends StatefulWidget {
  const _ThinkingBubble();
  @override
  State<_ThinkingBubble> createState() => _ThinkingBubbleState();
}

class _ThinkingBubbleState extends State<_ThinkingBubble> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        const LamFace(size: 34),
        const SizedBox(width: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: LamColors.ink, width: 2.2),
          ),
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) => Row(mainAxisSize: MainAxisSize.min, children: [
              Text('mr. lam is thinking', style: LamText.h(14, weight: FontWeight.w700)),
              const SizedBox(width: 6),
              for (var i = 0; i < 3; i++)
                Container(
                  width: 6,
                  height: 6,
                  margin: const EdgeInsets.only(left: 3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: LamColors.ink.withValues(
                      alpha: .25 + .75 * max(0.0, sin((_c.value - i * .2) * pi)),
                    ),
                  ),
                ),
            ]),
          ),
        ),
      ]),
    );
  }
}
