import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'meadow.dart';

class ResultCard extends StatelessWidget {
  final bool correct;
  final String explanation;
  final VoidCallback onNext;
  final bool isLast;

  const ResultCard({
    super.key,
    required this.correct,
    required this.explanation,
    required this.onNext,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final tint = correct ? const Color(0xFFE6F6E3) : const Color(0xFFFFE6E3);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutBack,
      margin: const EdgeInsets.only(top: 25),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: LamColors.ink, width: 2.5),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: correct ? LamColors.green : LamColors.coral,
              shape: BoxShape.circle,
              border: Border.all(color: LamColors.ink, width: 2.5),
            ),
            child: Icon(
              correct ? Icons.celebration_rounded : Icons.close_rounded,
              color: LamColors.ink,
              size: 34,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            correct ? "Correct! 🎉" : "Oops! ❌",
            style: LamText.h(28, color: correct ? LamColors.successDark : const Color(0xFFB0342B)),
          ),
          const SizedBox(height: 12),
          Text(
            explanation,
            textAlign: TextAlign.center,
            style: LamText.b(15.5),
          ),
          const SizedBox(height: 22),
          LamPill(
            label: isLast ? "Finish Lesson" : "Continue",
            onTap: onNext,
          ),
        ],
      ),
    );
  }
}
