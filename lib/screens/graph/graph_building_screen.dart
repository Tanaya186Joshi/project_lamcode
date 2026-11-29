import 'package:flutter/material.dart';
import '../../widgets/mr_lam.dart';
import '../../utils/progress.dart';
import '../../widgets/meadow.dart';
import 'graph_learn_screen.dart';
import 'graph_animate_screen.dart';
import 'graph_master_screen.dart';

class GraphBuildingScreen extends StatefulWidget {
  const GraphBuildingScreen({super.key});

  @override
  State<GraphBuildingScreen> createState() => _GraphBuildingScreenState();
}

class _GraphBuildingScreenState extends State<GraphBuildingScreen> {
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
      topic: "graphs",
      subtitle: "level 6 · graph lam building",
      master: FloorInfo(
        title: "MASTER",
        subtitle: Progress.graphAnimateCompleted
            ? "Challenge Mode"
            : "Complete Animate First 🔒",
        unlocked: Progress.graphMasterUnlocked,
        completed: Progress.graphMasterCompleted,
        onTap: () => _open(const GraphMasterScreen()),
      ),
      animate: FloorInfo(
        title: "ANIMATE",
        subtitle: Progress.graphLearnCompleted
            ? "Build & Explore Graphs"
            : "Complete Learn First 🔒",
        unlocked: Progress.graphAnimateUnlocked,
        completed: Progress.graphAnimateCompleted,
        onTap: () => _open(const GraphAnimateScreen()),
      ),
      learn: FloorInfo(
        title: "LEARN",
        subtitle: "Theory + Code Explorer",
        unlocked: true,
        completed: Progress.graphLearnCompleted,
        onTap: () => _open(const GraphLearnScreen()),
      ),
      overlays: const [MrLam.pending()],
    );
  }
}
