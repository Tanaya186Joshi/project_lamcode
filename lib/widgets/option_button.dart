import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class OptionButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  final bool selected;
  final bool correct;
  final bool answered;

  const OptionButton({
    super.key,
    required this.text,
    required this.onTap,
    required this.selected,
    required this.correct,
    required this.answered,
  });

  @override
  Widget build(BuildContext context) {
    Color bg = Colors.white;
    Color border = const Color(0x261E1B18);
    IconData? mark;
    if (answered) {
      if (correct) {
        bg = LamColors.green;
        border = LamColors.ink;
        mark = Icons.check_rounded;
      } else if (selected) {
        bg = LamColors.coral;
        border = LamColors.ink;
        mark = Icons.close_rounded;
      } else {
        bg = LamColors.locked;
      }
    } else if (selected) {
      bg = LamColors.yellow;
      border = LamColors.ink;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: border, width: 2.8),
          boxShadow: const [BoxShadow(color: Color(0x14000000), offset: Offset(0, 4))],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: answered ? null : onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      text,
                      style: LamText.h(18, color: answered && !correct && !selected ? LamColors.lockedText : LamColors.ink),
                    ),
                  ),
                  if (mark != null) Icon(mark, color: LamColors.ink),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
