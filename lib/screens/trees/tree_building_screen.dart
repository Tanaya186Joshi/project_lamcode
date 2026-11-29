import 'package:flutter/material.dart';
import '../../utils/progress.dart';
import '../../widgets/meadow.dart';
import 'tree_learn_screen.dart';
import 'tree_animate_screen.dart';
import 'tree_master_screen.dart';

class TreeBuildingScreen extends StatefulWidget {
  const TreeBuildingScreen({super.key});

  @override
  State<TreeBuildingScreen> createState() => _TreeBuildingScreenState();
}

class _TreeBuildingScreenState extends State<TreeBuildingScreen> {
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
      topic: "trees",
      subtitle: "level 5 · the tree house",
      master: FloorInfo(
        title: "MASTER",
        subtitle: Progress.treeMasterCompleted
            ? "COMPLETED ✓"
            : Progress.treeMasterUnlocked
                ? "Tree Quiz Challenge"
                : "Complete Animate First 🔒",
        unlocked: Progress.treeMasterUnlocked,
        completed: Progress.treeMasterCompleted,
        onTap: () => _open(const TreeMasterScreen()),
      ),
      animate: FloorInfo(
        title: "ANIMATE",
        subtitle: Progress.treeAnimateCompleted
            ? "COMPLETED ✓"
            : Progress.treeAnimateUnlocked
                ? "Explore Tree Operations"
                : "Complete Learn First 🔒",
        unlocked: Progress.treeAnimateUnlocked,
        completed: Progress.treeAnimateCompleted,
        onTap: () => _open(const TreeAnimateScreen()),
      ),
      learn: FloorInfo(
        title: "LEARN",
        subtitle: Progress.treeLearnCompleted
            ? "COMPLETED ✓"
            : "Theory + Code Explorer",
        unlocked: true,
        completed: Progress.treeLearnCompleted,
        onTap: () => _open(const TreeLearnScreen()),
      ),
    );
  }
}
