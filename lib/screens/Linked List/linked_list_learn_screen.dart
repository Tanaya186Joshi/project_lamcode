import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../utils/progress.dart';
import '../../widgets/meadow.dart';
import 'linked_list_animate_screen.dart';

class LinkedListLearnScreen extends StatelessWidget {
  const LinkedListLearnScreen({super.key});

  void _openAnimate(BuildContext context) {
    // Mark Learn as completed and unlock Animate.
    Progress.markLinkedListLearnCompleted();
    // Open Animate directly.
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const LinkedListAnimateScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MeadowScaffold(
      title: "Linked List",
      subtitle: "learn · linked lists",
      showStats: true,
      hills: .2,
      flowers: 8,
      seed: 42,
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                children: [
                  LamCard(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const LamTag('concept', color: LamColors.green),
                        const SizedBox(height: 12),
                        Text("what is a linked list?", style: LamText.h(28)),
                        const SizedBox(height: 10),
                        Text(
                          "A linked list is a linear data structure "
                          "made up of nodes that are connected using "
                          "references.\n\n"
                          "Each node contains two important parts: "
                          "data and a reference to the next node.\n\n"
                          "Unlike an array, linked-list nodes do not "
                          "need to be stored next to each other in memory.",
                          style: LamText.b(15.5),
                        ),
                        const SizedBox(height: 18),
                        Container(
                          padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
                          decoration: BoxDecoration(
                            color: LamColors.paper,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("linked list memory view", style: LamText.small()),
                              const SizedBox(height: 10),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: [
                                    _buildNode("10"),
                                    _buildArrow(),
                                    _buildNode("20"),
                                    _buildArrow(),
                                    _buildNode("30"),
                                    _buildArrow(),
                                    _buildNull(),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                "HEAD → 10 → 20 → 30 → NULL",
                                style: LamText.code(13, color: LamColors.ink),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const LamTip('each node only knows its next neighbour. like students passing notes in class.'),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: LamPill(
                label: "Continue to Animate",
                icon: Icons.arrow_forward_rounded,
                onTap: () {
                  _openAnimate(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNode(String value) {
    return Container(
      width: 64,
      height: 56,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: LamColors.green,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: LamColors.ink, width: 2.8),
      ),
      child: Text(value, style: LamText.h(21)),
    );
  }

  Widget _buildArrow() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 6),
      child: Icon(
        Icons.arrow_forward_rounded,
        size: 26,
        color: LamColors.ink,
      ),
    );
  }

  Widget _buildNull() {
    return Container(
      width: 64,
      height: 56,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: LamColors.locked,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: LamColors.lockedLine, width: 2.8),
      ),
      child: Text("NULL", style: LamText.h(15, color: LamColors.lockedText)),
    );
  }
}
