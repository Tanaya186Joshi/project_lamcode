import 'package:flutter/material.dart';
import '../../utils/progress.dart';
import '../../widgets/meadow.dart';
import 'stack_learn_screen.dart';
import 'stack_animate_screen.dart';
import 'stack_master_screen.dart';

class StackBuildingScreen extends StatefulWidget {
  const StackBuildingScreen({super.key});

  @override
  State<StackBuildingScreen> createState() => _StackBuildingScreenState();
}

class _StackBuildingScreenState extends State<StackBuildingScreen> {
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
      topic: "stacks",
      subtitle: "level 3 · the stack tower",
      master: FloorInfo(
        title: "MASTER",
        subtitle: Progress.stackMasterCompleted
            ? "COMPLETED ✓"
            : Progress.stackMasterUnlocked
                ? "Stack Quiz Challenge"
                : "Complete Animate First 🔒",
        unlocked: Progress.stackMasterUnlocked,
        completed: Progress.stackMasterCompleted,
        onTap: () => _open(const StackMasterScreen()),
      ),
      animate: FloorInfo(
        title: "ANIMATE",
        subtitle: Progress.stackAnimateCompleted
            ? "COMPLETED ✓"
            : Progress.stackAnimateUnlocked
                ? "Push, Pop & Peek"
                : "Complete Learn First 🔒",
        unlocked: Progress.stackAnimateUnlocked,
        completed: Progress.stackAnimateCompleted,
        onTap: () => _open(const StackAnimateScreen()),
      ),
      learn: FloorInfo(
        title: "LEARN",
        subtitle: Progress.stackLearnCompleted
            ? "COMPLETED ✓"
            : "Theory + Code Explorer",
        unlocked: true,
        completed: Progress.stackLearnCompleted,
        onTap: () => _open(const StackLearnScreen()),
      ),
    );
  }
}
