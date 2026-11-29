import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'meadow.dart';

class ProgressHeader extends StatelessWidget {
  final int hearts;
  final int xp;
  final int coins;
  final double progress;

  const ProgressHeader({
    super.key,
    required this.hearts,
    required this.xp,
    required this.coins,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            LamChip(
              leading: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < 3; i++)
                    Icon(
                      Icons.favorite_rounded,
                      size: 18,
                      color: i < hearts ? const Color(0xFFFF7B7B) : const Color(0xFFD9D4CC),
                    ),
                ],
              ),
              label: "$hearts",
            ),
            const Spacer(),
            LamChip(leading: const XpCoin(), label: "$xp XP"),
            const SizedBox(width: 6),
            LamChip(
              leading: const Icon(Icons.monetization_on_rounded, size: 19, color: LamColors.yellowDeep),
              label: "$coins",
            ),
          ],
        ),
        const SizedBox(height: 14),
        LamProgressBar(
          value: progress,
          height: 14,
          track: Colors.white.withValues(alpha: .75),
        ),
      ],
    );
  }
}
