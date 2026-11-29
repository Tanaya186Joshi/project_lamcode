import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/meadow.dart';
import 'code_explorer_screen.dart';
class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return MeadowScaffold(
      title: "Array Creation",
      subtitle: "learn · arrays",
      showStats: true,
      hills: .2,
      flowers: 8,
      seed: 41,
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                children: [
                  // THEORY CARD
                  LamCard(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const LamTag('concept'),
                        const SizedBox(height: 12),
                        Text("what is an array?", style: LamText.h(30)),
                        const SizedBox(height: 10),
                        Text(
                          "An array is a data structure that stores "
                          "multiple values of the same type in a "
                          "continuous block of memory.\n\n"
                          "Each element in an array has a position "
                          "called an index.\n\n"
                          "In Java, indexing starts from 0.",
                          style: LamText.b(15.5),
                        ),
                        const SizedBox(height: 18),
                        // ARRAY MEMORY VIEW
                        Container(
                          padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
                          decoration: BoxDecoration(
                            color: LamColors.paper,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("array memory view", style: LamText.small()),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                children: [
                                  arrayCell("10", 0),
                                  arrayCell("20", 1),
                                  arrayCell("30", 2),
                                  arrayCell("40", 3),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const LamTip('remember: arrays start at zero. so does my patience on monday mornings.'),
                ],
              ),
            ),
            // NEXT BUTTON
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: LamPill(
                label: "code explorer",
                icon: Icons.arrow_forward_rounded,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const CodeExplorerScreen(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget arrayCell(String value, int index) {
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: index == 0 ? LamColors.yellow : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: LamColors.ink, width: 2.8),
          ),
          child: Text(value, style: LamText.h(22)),
        ),
        const SizedBox(height: 6),
        Text("[$index]", style: LamText.code(12, color: LamColors.muted)),
      ],
    );
  }
}