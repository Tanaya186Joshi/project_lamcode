import 'package:flutter/material.dart';
import '../../utils/nav.dart';
import '../../utils/progress.dart';
import '../../theme/app_theme.dart';
import '../../widgets/meadow.dart';
class TreeLearnScreen extends StatefulWidget {
  const TreeLearnScreen({super.key});
  @override
  State<TreeLearnScreen> createState() => _TreeLearnScreenState();
}
class _TreeLearnScreenState extends State<TreeLearnScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  static const int _totalPages = 3;
  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
  void _nextPage() {
    if (_currentPage < _totalPages - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
  }
  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
  }
  void _completeLearn() {
    Progress.markTreeLearnCompleted();
    popToBuilding(context);
  }
  @override
  Widget build(BuildContext context) {
    return MeadowScaffold(
      title: 'Trees - Learn',
      subtitle: 'learn · trees',
      showStats: true,
      hills: .12,
      seed: 46,
      body: SafeArea(
        child: Column(
          children: [
            _buildProgressHeader(),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                children: const [
                  _FundamentalsPage(),
                  _TypesPage(),
                  _TraversalPage(),
                ],
              ),
            ),
            _buildNavigationButtons(),
          ],
        ),
      ),
    );
  }
  Widget _buildProgressHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'TREE DATA STRUCTURE',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: LamColors.ink, fontFamily: LamText.display,),
              ),
              Text(
                'Page ${_currentPage + 1} of $_totalPages',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: LamColors.muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: (_currentPage + 1) / _totalPages,
              minHeight: 8,
              backgroundColor: const Color(0xFFFFE7D0),
              valueColor: const AlwaysStoppedAnimation<Color>(
                LamColors.orange,
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildNavigationButtons() {
    final bool isFirstPage = _currentPage == 0;
    final bool isLastPage = _currentPage == _totalPages - 1;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
      child: Row(
        children: [
          if (!isFirstPage)
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _previousPage,
                icon: const Icon(Icons.arrow_back),
                label: const Text('Back'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  backgroundColor: Colors.white,
                  foregroundColor: LamColors.ink,
                  side: const BorderSide(color: LamColors.ink, width: 2.5),
                  shape: const StadiumBorder(),
                ),
              ),
            )
          else
            const Spacer(),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: ElevatedButton.icon(
              onPressed: isLastPage ? _completeLearn : _nextPage,
              icon: Icon(
                isLastPage
                    ? Icons.check_circle
                    : Icons.arrow_forward,
              ),
              label: Text(
                isLastPage ? 'Complete Learn' : 'Next',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: LamColors.orange,
                foregroundColor: LamColors.ink,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: const StadiumBorder(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
// ============================================================
// PAGE 1 - TREE FUNDAMENTALS
// ============================================================
class _FundamentalsPage extends StatelessWidget {
  const _FundamentalsPage();
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _pageTitle(
            icon: Icons.account_tree,
            title: 'Tree Fundamentals',
            subtitle: 'Understand the basic building blocks of a tree.',
          ),
          const SizedBox(height: 18),
          _infoCard(
            icon: Icons.lightbulb,
            title: 'What is a Tree?',
            content:
                'A Tree is a non-linear data structure made up of nodes '
                'connected by edges. It represents hierarchical '
                'relationships between elements.',
          ),
          const SizedBox(height: 15),
          _treeDiagram(),
          const SizedBox(height: 15),
          _infoCard(
            icon: Icons.star,
            title: 'Why are Trees Useful?',
            content:
                'Trees are useful when data has a hierarchical relationship. '
                'They are commonly used in file systems, databases, '
                'searching algorithms, compilers and many other applications.',
          ),
          const SizedBox(height: 15),
          _termsCard(),
        ],
      ),
    );
  }
  Widget _treeDiagram() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            const Text(
              'Example Tree',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800, fontFamily: LamText.display,),
            ),
            const SizedBox(height: 18),
            _treeNode('A', LamColors.orange),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 2,
                  height: 30,
                  color: LamColors.lockedLine,
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _smallTreeBranch(),
                const SizedBox(width: 45),
                _smallTreeBranch(),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _treeNode('B', LamColors.blue),
                const SizedBox(width: 60),
                _treeNode('C', LamColors.green),
              ],
            ),
            const SizedBox(height: 15),
            const Text(
              'A is the Root.\nB and C are Children of A.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _smallTreeBranch() {
    return Container(
      width: 55,
      height: 2,
      color: LamColors.lockedLine,
    );
  }
  Widget _termsCard() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.menu_book,
                  color: LamColors.ink,
                ),
                SizedBox(width: 10),
                Text(
                  'Important Terms',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800, fontFamily: LamText.display,),
                ),
              ],
            ),
            const SizedBox(height: 15),
            _term('Root', 'The topmost node of a tree.'),
            _term(
              'Parent',
              'A node that has one or more children.',
            ),
            _term(
              'Child',
              'A node directly connected below another node.',
            ),
            _term(
              'Leaf',
              'A node that has no children.',
            ),
            _term(
              'Edge',
              'A connection between two nodes.',
            ),
          ],
        ),
      ),
    );
  }
  Widget _term(String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(
            color: LamColors.ink,
            fontSize: 15,
            height: 1.4,
          ),
          children: [
            TextSpan(
              text: '$title: ',
              style: const TextStyle(
                fontWeight: FontWeight.w800, fontFamily: LamText.display,),
            ),
            TextSpan(text: description),
          ],
        ),
      ),
    );
  }
}
// ============================================================
// PAGE 2 - TYPES OF TREES
// ============================================================
class _TypesPage extends StatelessWidget {
  const _TypesPage();
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _pageTitle(
            icon: Icons.account_tree_outlined,
            title: 'Types of Trees',
            subtitle: 'Learn how different tree structures are organized.',
          ),
          const SizedBox(height: 18),
          _treeTypeCard(
            icon: Icons.account_tree,
            title: 'General Tree',
            description:
                'A node can have any number of children.',
            example: 'Root → multiple children',
          ),
          _treeTypeCard(
            icon: Icons.device_hub,
            title: 'Binary Tree',
            description:
                'Each node can have at most two children: '
                'a left child and a right child.',
            example: 'Left Child + Right Child',
          ),
          _binaryVisual(),
          _treeTypeCard(
            icon: Icons.search,
            title: 'Binary Search Tree',
            description:
                'A Binary Search Tree keeps smaller values on the '
                'left and larger values on the right.',
            example: 'Left < Root < Right',
          ),
          _treeTypeCard(
            icon: Icons.balance,
            title: 'Balanced Tree',
            description:
                'A balanced tree keeps its height relatively small '
                'so searching and other operations can be efficient.',
            example: 'Height remains controlled',
          ),
          _rememberCard(
            'Remember: Binary trees have at most 2 children per node.',
          ),
        ],
      ),
    );
  }
  Widget _binaryVisual() {
    return Card(
      margin: const EdgeInsets.only(bottom: 15),
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            const Text(
              'Binary Tree Example',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800, fontFamily: LamText.display,),
            ),
            const SizedBox(height: 18),
            _circleNode('10', LamColors.orange),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 70,
                  height: 2,
                  color: LamColors.lockedLine,
                ),
                const SizedBox(width: 55),
                Container(
                  width: 70,
                  height: 2,
                  color: LamColors.lockedLine,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _circleNode('5', LamColors.blue),
                const SizedBox(width: 85),
                _circleNode('15', LamColors.green),
              ],
            ),
          ],
        ),
      ),
    );
  }
  Widget _circleNode(String value, Color color) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: const [
          BoxShadow(
            blurRadius: 4,
            offset: Offset(0, 2),
            color: Colors.black26,
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        value,
        style: const TextStyle(
          color: LamColors.ink,
          fontWeight: FontWeight.w800,
          fontSize: 17, fontFamily: LamText.display,),
      ),
    );
  }
}
// ============================================================
// PAGE 3 - TREE TRAVERSALS
// ============================================================
class _TraversalPage extends StatelessWidget {
  const _TraversalPage();
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _pageTitle(
            icon: Icons.swap_vert,
            title: 'Tree Traversal',
            subtitle: 'Learn how we visit every node in a tree.',
          ),
          const SizedBox(height: 18),
          _infoCard(
            icon: Icons.directions_walk,
            title: 'What is Traversal?',
            content:
                'Tree traversal means visiting every node of a tree '
                'in a specific order.',
          ),
          const SizedBox(height: 15),
          _traversalTree(),
          const SizedBox(height: 18),
          _traversalCard(
            number: '1',
            title: 'Preorder',
            order: 'Root → Left → Right',
            example: '1 → 2 → 4 → 5 → 3',
            icon: Icons.looks_one,
          ),
          _traversalCard(
            number: '2',
            title: 'Inorder',
            order: 'Left → Root → Right',
            example: '4 → 2 → 5 → 1 → 3',
            icon: Icons.looks_two,
          ),
          _traversalCard(
            number: '3',
            title: 'Postorder',
            order: 'Left → Right → Root',
            example: '4 → 5 → 2 → 3 → 1',
            icon: Icons.looks_3,
          ),
          _traversalCard(
            number: '4',
            title: 'Level Order',
            order: 'Visit level by level',
            example: '1 → 2 → 3 → 4 → 5',
            icon: Icons.looks_4,
          ),
          const SizedBox(height: 5),
          _rememberCard(
            'Great! You have learned the fundamentals, types and traversal of Trees.',
          ),
          const SizedBox(height: 10),
          Card(
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Padding(
              padding: EdgeInsets.all(18),
              child: Row(
                children: [
                  Icon(
                    Icons.emoji_events,
                    color: LamColors.ink,
                    size: 35,
                  ),
                  SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      'Complete this lesson to unlock the Tree Animate module!',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        height: 1.4, fontFamily: LamText.display,),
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
  Widget _traversalTree() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            const Text(
              'Example Tree',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800, fontFamily: LamText.display,),
            ),
            const SizedBox(height: 18),
            _circleNode('1', LamColors.orange),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 70,
                  height: 2,
                  color: LamColors.lockedLine,
                ),
                const SizedBox(width: 45),
                Container(
                  width: 70,
                  height: 2,
                  color: LamColors.lockedLine,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _circleNode('2', LamColors.blue),
                const SizedBox(width: 75),
                _circleNode('3', LamColors.green),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 35,
                  height: 2,
                  color: LamColors.lockedLine,
                ),
                const SizedBox(width: 25),
                Container(
                  width: 35,
                  height: 2,
                  color: LamColors.lockedLine,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _circleNode('4', LamColors.orange),
                const SizedBox(width: 35),
                _circleNode('5', LamColors.lavender),
              ],
            ),
          ],
        ),
      ),
    );
  }
  Widget _circleNode(String value, Color color) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: const [
          BoxShadow(
            blurRadius: 4,
            offset: Offset(0, 2),
            color: Colors.black26,
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        value,
        style: const TextStyle(
          color: LamColors.ink,
          fontWeight: FontWeight.w800,
          fontSize: 16, fontFamily: LamText.display,),
      ),
    );
  }
}
// ============================================================
// SHARED WIDGETS
// ============================================================
Widget _pageTitle({
  required IconData icon,
  required String title,
  required String subtitle,
}) {
  return Card(
    elevation: 4,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(22),
    ),
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            width: 65,
            height: 65,
            decoration: BoxDecoration(
              color: const Color(0xFFFFE7D0),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: LamColors.ink,
              size: 36,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800, fontFamily: LamText.display,),
                ),
                const SizedBox(height: 5),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 14,
                    color: LamColors.muted,
                    height: 1.3,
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
Widget _infoCard({
  required IconData icon,
  required String title,
  required String content,
}) {
  return Card(
    elevation: 3,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
    ),
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFE7D0),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: LamColors.ink,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800, fontFamily: LamText.display,),
                ),
                const SizedBox(height: 8),
                Text(
                  content,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.5,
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
Widget _treeNode(String value, Color color) {
  return Container(
    width: 58,
    height: 58,
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      boxShadow: const [
        BoxShadow(
          blurRadius: 5,
          offset: Offset(0, 2),
          color: Colors.black26,
        ),
      ],
    ),
    alignment: Alignment.center,
    child: Text(
      value,
      style: const TextStyle(
        color: LamColors.ink,
        fontWeight: FontWeight.w800,
        fontSize: 18, fontFamily: LamText.display,),
    ),
  );
}
Widget _treeTypeCard({
  required IconData icon,
  required String title,
  required String description,
  required String example,
}) {
  return Card(
    margin: const EdgeInsets.only(bottom: 15),
    elevation: 3,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
    ),
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: const Color(0xFFFFE7D0),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: LamColors.ink,
              size: 25,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800, fontFamily: LamText.display,),
                ),
                const SizedBox(height: 7),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 14.5,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 7),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF1E4),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    example,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: LamColors.ink,
                    ),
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
Widget _traversalCard({
  required String number,
  required String title,
  required String order,
  required String example,
  required IconData icon,
}) {
  return Card(
    margin: const EdgeInsets.only(bottom: 13),
    elevation: 3,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
    ),
    child: Padding(
      padding: const EdgeInsets.all(17),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: LamColors.orange,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: LamColors.ink,
              size: 27,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$number. $title',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800, fontFamily: LamText.display,),
                ),
                const SizedBox(height: 5),
                Text(
                  order,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: LamColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Example: $example',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: LamColors.muted,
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
Widget _rememberCard(String text) {
  return Card(
    elevation: 3,
    color: const Color(0xFFFFF1E4),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: BorderSide(
        color: LamColors.ink,
      ),
    ),
    child: Padding(
      padding: const EdgeInsets.all(17),
      child: Row(
        children: [
          const Icon(
            Icons.lightbulb,
            color: LamColors.ink,
            size: 30,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}