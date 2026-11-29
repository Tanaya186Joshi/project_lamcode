import 'package:flutter/material.dart';

import '../services/analytics_service.dart';
import '../theme/app_theme.dart';
import '../widgets/meadow.dart';
import '../widgets/streak_flame.dart';
import 'progress.dart';

/// Display-only rewards derived from data the app already keeps
/// (Progress flags, the answer log and the streak history).
/// Nothing here is stored – it is recomputed every time it is shown.

class LamRank {
  final int level;
  final String name;
  final int xp;
  final int floor;
  final int next;
  const LamRank(this.level, this.name, this.xp, this.floor, this.next);

  double get progress => next == floor ? 1 : (xp - floor) / (next - floor);
  String get nextName => level < _rankNames.length ? _rankNames[level] : 'legend';
}

const _rankNames = [
  'hello worlder',
  'bug spotter',
  'loop learner',
  'pointer pal',
  'stack stacker',
  'code sprout',
  'byte builder',
  'algo ace',
  'data wizard',
  'legend',
];

const int xpPerLevel = 250;

LamRank rankFor(int xp) {
  final level = (xp ~/ xpPerLevel + 1).clamp(1, _rankNames.length).toInt();
  final floor = (level - 1) * xpPerLevel;
  final next = level * xpPerLevel;
  return LamRank(level, _rankNames[level - 1], xp, floor, next);
}

class LamBadge {
  final String name;
  final Color color;
  final bool earned;
  const LamBadge(this.name, this.color, this.earned);
}

List<LamBadge> badges() {
  final log = Analytics.log;
  final right = log.where((e) => e['c'] == true).length;
  return [
    LamBadge('array mover', LamColors.orange, Progress.arrayMasterCompleted),
    LamBadge('list linker', LamColors.green, Progress.linkedListMasterCompleted),
    LamBadge('stack master', LamColors.coral, Progress.stackMasterCompleted),
    LamBadge('queue keeper', LamColors.blue, Progress.queueMasterCompleted),
    LamBadge('tree climber', LamColors.teal, Progress.treeMasterCompleted),
    LamBadge('graph explorer', LamColors.lavender, Progress.graphMasterCompleted),
    LamBadge('first answer', LamColors.yellow, log.isNotEmpty),
    LamBadge('7 day flame', const Color(0xFFFF8A3D), StreakData.current >= 7),
    LamBadge('quiz whiz', LamColors.indigo, log.length >= 10 && right / log.length >= .8),
  ];
}

int masteredTopics() => [
      Progress.arrayMasterCompleted,
      Progress.linkedListMasterCompleted,
      Progress.stackMasterCompleted,
      Progress.queueMasterCompleted,
      Progress.treeMasterCompleted,
      Progress.graphMasterCompleted,
    ].where((b) => b).length;

int currentXp() => xpFromLog(Analytics.log);

class BadgeMedal extends StatelessWidget {
  final LamBadge badge;
  final double size;
  const BadgeMedal(this.badge, {super.key, this.size = 58});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: badge.earned ? badge.color : LamColors.locked,
            border: Border.all(color: badge.earned ? LamColors.ink : const Color(0xFFC9C3B8), width: 2.6),
          ),
          child: Icon(
            badge.earned ? Icons.star_rounded : Icons.lock_rounded,
            size: badge.earned ? size * .55 : size * .36,
            color: badge.earned ? Colors.white : LamColors.lockedText,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          badge.name,
          textAlign: TextAlign.center,
          maxLines: 2,
          style: LamText.h(11.5, color: badge.earned ? LamColors.ink : LamColors.lockedText),
        ),
      ],
    );
  }
}
