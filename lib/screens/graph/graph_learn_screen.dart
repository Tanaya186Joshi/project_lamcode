import 'package:flutter/material.dart';
import '../../utils/nav.dart';
import '../../utils/progress.dart';
import '../../theme/app_theme.dart';
import '../../widgets/meadow.dart';
class GraphLearnScreen extends StatefulWidget {
  const GraphLearnScreen({super.key});
  @override
  State<GraphLearnScreen> createState() => _GraphLearnScreenState();
}
class _GraphLearnScreenState extends State<GraphLearnScreen> {
  final PageController _pageController = PageController();
  int currentPage = 0;
  final List<_LearnPage> pages = const [
    _LearnPage(
      icon: Icons.hub,
      title: 'What is a Graph?',
      description:
          'A Graph is a non-linear data structure made up of vertices '
          'and edges. Graphs are used to represent relationships '
          'between different objects.',
      points: [
        'Vertices are also called nodes.',
        'Edges represent connections between vertices.',
        'A graph can represent real-world relationships.',
      ],
    ),
    _LearnPage(
      icon: Icons.account_tree,
      title: 'Important Graph Terms',
      description:
          'Understanding the basic terminology of graphs is important '
          'before learning graph algorithms.',
      points: [
        'Vertex: A node in a graph.',
        'Edge: A connection between two vertices.',
        'Degree: Number of edges connected to a vertex.',
        'Path: A sequence of connected vertices.',
        'Cycle: A path that starts and ends at the same vertex.',
      ],
    ),
    _LearnPage(
      icon: Icons.route,
      title: 'Types & Traversal',
      description:
          'Graphs can be classified in different ways and can be '
          'traversed using standard algorithms.',
      points: [
        'Directed Graph: Edges have a direction.',
        'Undirected Graph: Edges have no direction.',
        'Weighted Graph: Edges contain a weight or cost.',
        'BFS explores a graph level by level.',
        'DFS explores as deeply as possible before backtracking.',
      ],
    ),
  ];
  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final last = currentPage == pages.length - 1;
    return MeadowScaffold(
      title: 'Graphs - Learn',
      subtitle: 'learn · step ${currentPage + 1} of ${pages.length}',
      showStats: true,
      hills: .14,
      seed: 43,
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            // PAGE INDICATOR
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Row(
                children: List.generate(
                  pages.length,
                  (index) => Expanded(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      height: 8,
                      decoration: BoxDecoration(
                        color: index <= currentPage
                            ? LamColors.yellowDeep
                            : Colors.white.withValues(alpha: .7),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // LEARN PAGES
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: pages.length,
                onPageChanged: (index) {
                  setState(() {
                    currentPage = index;
                  });
                },
                itemBuilder: (context, index) {
                  return _buildLearnPage(pages[index]);
                },
              ),
            ),
            // NAVIGATION
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Row(
                children: [
                  if (currentPage > 0)
                    Expanded(
                      child: LamPill.white(
                        label: 'PREVIOUS',
                        icon: Icons.arrow_back_rounded,
                        onTap: () {
                          _pageController.previousPage(
                            duration:
                                const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        },
                      ),
                    ),
                  if (currentPage > 0)
                    const SizedBox(width: 10),
                  Expanded(
                    child: LamPill(
                      label: last ? 'COMPLETE LEARN' : 'NEXT',
                      icon: last
                          ? Icons.check_circle_rounded
                          : Icons.arrow_forward_rounded,
                      onTap: last
                          ? _completeLearn
                          : () {
                              _pageController.nextPage(
                                duration: const Duration(
                                  milliseconds: 300,
                                ),
                                curve: Curves.easeInOut,
                              );
                            },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildLearnPage(_LearnPage page) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
      child: Column(
        children: [
          LamCard(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                Container(
                  width: 78,
                  height: 78,
                  decoration: BoxDecoration(
                    color: LamColors.lavender,
                    shape: BoxShape.circle,
                    border: Border.all(color: LamColors.ink, width: 2.8),
                  ),
                  child: Icon(
                    page.icon,
                    size: 42,
                    color: LamColors.ink,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  page.title.toLowerCase(),
                  textAlign: TextAlign.center,
                  style: LamText.h(27),
                ),
                const SizedBox(height: 10),
                Text(
                  page.description,
                  textAlign: TextAlign.center,
                  style: LamText.b(15.5, color: LamColors.muted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ...page.points.map(
            (point) => LamCard(
              margin: const EdgeInsets.only(bottom: 10),
              radius: 18,
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: LamColors.green,
                      shape: BoxShape.circle,
                      border: Border.all(color: LamColors.ink, width: 2),
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      size: 18,
                      color: LamColors.ink,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      point,
                      style: LamText.b(15, weight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  void _completeLearn() {
    Progress.markGraphLearnCompleted();
    popToBuilding(context);
  }
}
// ==========================================================
// LEARN PAGE MODEL
// ==========================================================
class _LearnPage {
  final IconData icon;
  final String title;
  final String description;
  final List<String> points;
  const _LearnPage({
    required this.icon,
    required this.title,
    required this.description,
    required this.points,
  });
}
