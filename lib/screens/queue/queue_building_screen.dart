import 'package:flutter/material.dart';
import '../../utils/progress.dart';
import '../../widgets/meadow.dart';
import 'queue_learn_screen.dart';
import 'queue_animate_screen.dart';
import 'queue_master_screen.dart';

class QueueBuildingScreen extends StatefulWidget {
  const QueueBuildingScreen({super.key});

  @override
  State<QueueBuildingScreen> createState() => _QueueBuildingScreenState();
}

class _QueueBuildingScreenState extends State<QueueBuildingScreen> {
  void _open(Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => page),
    ).then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return TopicBuildingView(
      topic: "queues",
      subtitle: "level 4 · the queue station",
      master: FloorInfo(
        title: "MASTER",
        subtitle: Progress.queueMasterCompleted
            ? "COMPLETED ✓"
            : Progress.queueMasterUnlocked
                ? "Queue Quiz Challenge"
                : "Complete Animate First 🔒",
        unlocked: Progress.queueMasterUnlocked,
        completed: Progress.queueMasterCompleted,
        onTap: () => _open(const QueueMasterScreen()),
      ),
      animate: FloorInfo(
        title: "ANIMATE",
        subtitle: Progress.queueAnimateCompleted
            ? "COMPLETED ✓"
            : Progress.queueAnimateUnlocked
                ? "Enqueue, Dequeue & Front"
                : "Complete Learn First 🔒",
        unlocked: Progress.queueAnimateUnlocked,
        completed: Progress.queueAnimateCompleted,
        onTap: () => _open(const QueueAnimateScreen()),
      ),
      learn: FloorInfo(
        title: "LEARN",
        subtitle: Progress.queueLearnCompleted
            ? "COMPLETED ✓"
            : "Theory + Code Explorer",
        unlocked: true,
        completed: Progress.queueLearnCompleted,
        onTap: () => _open(const QueueLearnScreen()),
      ),
    );
  }
}
