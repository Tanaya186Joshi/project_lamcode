import 'package:flutter/material.dart';
import '../../utils/progress.dart';
import '../../widgets/meadow.dart';
import 'linked_list_learn_screen.dart';
import 'linked_list_animate_screen.dart';
import 'linked_list_master_screen.dart';

class LinkedListBuildingScreen extends StatefulWidget {
  const LinkedListBuildingScreen({super.key});

  @override
  State<LinkedListBuildingScreen> createState() => _LinkedListBuildingScreenState();
}

class _LinkedListBuildingScreenState extends State<LinkedListBuildingScreen> {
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
      topic: "linked lists",
      subtitle: "level 2 · the list library",
      master: FloorInfo(
        title: "MASTER",
        subtitle: Progress.linkedListAnimateCompleted
            ? "Practice & Challenges"
            : "Complete Animate First 🔒",
        unlocked: Progress.linkedListMasterUnlocked,
        completed: Progress.linkedListMasterCompleted,
        onTap: () => _open(const LinkedListMasterScreen()),
      ),
      animate: FloorInfo(
        title: "ANIMATE",
        subtitle: Progress.linkedListAnimateCompleted
            ? "Completed ✅"
            : Progress.linkedListAnimateUnlocked
                ? "Interactive Visualizations"
                : "Complete Learn First 🔒",
        unlocked: Progress.linkedListAnimateUnlocked,
        completed: Progress.linkedListAnimateCompleted,
        onTap: () => _open(const LinkedListAnimateScreen()),
      ),
      learn: FloorInfo(
        title: "LEARN",
        subtitle: Progress.linkedListLearnCompleted
            ? "Completed ✅"
            : "Theory + Code Explorer",
        unlocked: true,
        completed: Progress.linkedListLearnCompleted,
        onTap: () => _open(const LinkedListLearnScreen()),
      ),
    );
  }
}
