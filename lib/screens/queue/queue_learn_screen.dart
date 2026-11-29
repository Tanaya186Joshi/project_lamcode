import 'package:flutter/material.dart';
import '../../utils/nav.dart';
import '../../utils/progress.dart';
import '../../theme/app_theme.dart';
import '../../widgets/meadow.dart';
class QueueLearnScreen extends StatefulWidget {
  const QueueLearnScreen({super.key});
  @override
  State<QueueLearnScreen> createState() => _QueueLearnScreenState();
}
class _QueueLearnScreenState extends State<QueueLearnScreen> {
  int currentPage = 0;
  final PageController pageController = PageController();
  void nextPage() {
    if (currentPage < 3) {
      setState(() {
        currentPage++;
      });
      pageController.animateToPage(
        currentPage,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      // Mark Queue Learn as completed
      Progress.markQueueLearnCompleted();
      // Return to Queue LAM Building
      popToBuilding(context);
    }
  }
  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return MeadowScaffold(
      title: "Learn - Queue",
      subtitle: 'learn · queues',
      showStats: true,
      hills: .12,
      seed: 45,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildIntroductionPage(),
                  _buildWorkingPage(),
                  _buildCodePage(),
                  _buildRecapPage(),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                4,
                (index) {
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(
                      horizontal: 4,
                    ),
                    width: currentPage == index ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: currentPage == index
                          ? LamColors.blue
                          : LamColors.locked,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                12,
                0,
                12,
                12,
              ),
              child: SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton(
                  onPressed: nextPage,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: LamColors.blue,
                    foregroundColor: LamColors.ink,
                    shape: const StadiumBorder(),
                  ),
                  child: Text(
                    currentPage == 3
                        ? "CONTINUE →"
                        : "NEXT →",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800, fontFamily: LamText.display,),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  // ========================================================
  // PAGE 1
  // ========================================================
  Widget _buildIntroductionPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "What is a Queue?",
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800, fontFamily: LamText.display,),
          ),
          const SizedBox(height: 8),
          const Text(
            "Let's understand the basic idea first.",
            style: TextStyle(
              fontSize: 16,
              color: LamColors.muted,
            ),
          ),
          const SizedBox(height: 20),
          _infoCard(
            child: const Text(
              "A queue is a linear data structure that "
              "follows the FIFO principle.\n\n"
              "FIFO means First In, First Out. This means "
              "the element added first is the first element "
              "to be removed.",
              style: TextStyle(
                fontSize: 18,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            "Why is a Queue Used?",
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w800, fontFamily: LamText.display,),
          ),
          const SizedBox(height: 12),
          _bulletCard(
            "To process data in a First In, First Out order.",
          ),
          _bulletCard(
            "To add elements at the REAR and remove elements from the FRONT.",
          ),
          _bulletCard(
            "To manage data that needs to be processed in order.",
          ),
          const SizedBox(height: 24),
          const Text(
            "Real-World Examples",
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w800, fontFamily: LamText.display,),
          ),
          const SizedBox(height: 12),
          _exampleCard(
            icon: Icons.people,
            title: "Waiting Line",
            description:
                "The person who arrives first is served first.",
          ),
          _exampleCard(
            icon: Icons.print,
            title: "Printer Queue",
            description:
                "Print jobs are normally processed in the order they arrive.",
          ),
          _exampleCard(
            icon: Icons.local_shipping,
            title: "Service Requests",
            description:
                "Requests can be processed one by one in the order they were received.",
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
  // ========================================================
  // PAGE 2
  // ========================================================
  Widget _buildWorkingPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "How Does a Queue Work?",
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800, fontFamily: LamText.display,),
          ),
          const SizedBox(height: 8),
          const Text(
            "Elements enter from the REAR and leave from the FRONT.",
            style: TextStyle(
              fontSize: 16,
              color: LamColors.muted,
            ),
          ),
          const SizedBox(height: 20),
          _buildQueueVisualization(),
          const SizedBox(height: 28),
          _operationCard(
            title: "1. ENQUEUE",
            description:
                "Adds a new element to the REAR of the queue.",
            icon: Icons.add,
          ),
          _operationCard(
            title: "2. DEQUEUE",
            description:
                "Removes the element from the FRONT of the queue.",
            icon: Icons.remove,
          ),
          _operationCard(
            title: "3. PEEK / FRONT",
            description:
                "Looks at the FRONT element without removing it.",
            icon: Icons.visibility,
          ),
          _operationCard(
            title: "4. isEmpty",
            description:
                "Checks whether the queue contains any elements.",
            icon: Icons.check_circle_outline,
          ),
          const SizedBox(height: 20),
          _infoCard(
            color: const Color(0xfffff3e0),
            child: const Text(
              "Remember:\n\n"
              "REAR → Elements are added here.\n"
              "FRONT → Elements are removed from here.\n\n"
              "This is FIFO in action!",
              style: TextStyle(
                fontSize: 17,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
  // ========================================================
  // PAGE 3
  // ========================================================
  Widget _buildCodePage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Queue in Java",
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800, fontFamily: LamText.display,),
          ),
          const SizedBox(height: 8),
          const Text(
            "Let's understand the code step by step.",
            style: TextStyle(
              fontSize: 16,
              color: LamColors.muted,
            ),
          ),
          const SizedBox(height: 20),
          _codeCard(
            code: "Queue<Integer> queue = new LinkedList<>();",
          ),
          _stepCard(
            number: "1",
            title: "Create the Queue",
            description:
                "We create an empty Queue that can store "
                "integer values.",
          ),
          _codeCard(
            code: "queue.add(10);\n"
                "queue.add(20);\n"
                "queue.add(30);",
          ),
          _stepCard(
            number: "2",
            title: "Enqueue Elements",
            description:
                "10 is added first, then 20, and finally 30.\n\n"
                "Because 10 arrived first, it becomes the FRONT.",
          ),
          _buildSmallCodeQueue(),
          _codeCard(
            code: "queue.poll();",
          ),
          _stepCard(
            number: "3",
            title: "Dequeue an Element",
            description:
                "The DEQUEUE operation removes 10 because "
                "it is currently at the FRONT.",
          ),
          _infoCard(
            color: const Color(0xffe8f5e9),
            child: const Text(
              "After DEQUEUE:\n\n"
              "FRONT → 20\n"
              "30 remains at the REAR.\n\n"
              "This is FIFO in action!",
              style: TextStyle(
                fontSize: 18,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
  // ========================================================
  // PAGE 4
  // ========================================================
  Widget _buildRecapPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Queue - Quick Recap",
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800, fontFamily: LamText.display,),
          ),
          const SizedBox(height: 20),
          _infoCard(
            child: const Text(
              "A Queue follows the FIFO principle:\n\n"
              "First In → First Out",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                height: 1.5, fontFamily: LamText.display,),
            ),
          ),
          const SizedBox(height: 28),
          _recapRow(
            title: "ENQUEUE",
            description:
                "Adds an element to the REAR.",
          ),
          _recapRow(
            title: "DEQUEUE",
            description:
                "Removes the FRONT element.",
          ),
          _recapRow(
            title: "PEEK / FRONT",
            description:
                "Views the FRONT element.",
          ),
          _recapRow(
            title: "isEmpty",
            description:
                "Checks whether the queue is empty.",
          ),
          const SizedBox(height: 25),
          _infoCard(
            color: const Color(0xfffff3e0),
            child: const Text(
              "You have completed the basic Queue lesson!\n\n"
              "Next, we can explore Queue animations "
              "and operations.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
  // ========================================================
  // QUEUE VISUALIZATION
  // ========================================================
  Widget _buildQueueVisualization() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: 24,
        horizontal: 20,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5FD),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: LamColors.ink,
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          const Text(
            "FRONT",
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800, fontFamily: LamText.display,),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _queueCell("10"),
              _queueCell("20"),
              _queueCell("30"),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            "REAR",
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800, fontFamily: LamText.display,),
          ),
          const SizedBox(height: 18),
          const Text(
            "DEQUEUE ← FRONT                     REAR → ENQUEUE",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800, fontFamily: LamText.display,),
          ),
        ],
      ),
    );
  }
  Widget _buildSmallCodeQueue() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 20),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5FD),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const Text(
            "FRONT",
            style: TextStyle(
              fontWeight: FontWeight.w800, fontFamily: LamText.display,),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _queueCell("10"),
              _queueCell("20"),
              _queueCell("30"),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            "REAR",
            style: TextStyle(
              fontWeight: FontWeight.w800, fontFamily: LamText.display,),
          ),
        ],
      ),
    );
  }
  // ========================================================
  // COMMON WIDGETS
  // ========================================================
  Widget _infoCard({
    required Widget child,
    Color color = const Color(0xffffffff),
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
  Widget _bulletCard(String text) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle,
            color: LamColors.ink,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 16,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _exampleCard({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: const Color(0xFFD6EDFB),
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
                    fontSize: 17,
                    fontWeight: FontWeight.w800, fontFamily: LamText.display,),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  Widget _operationCard({
    required String title,
    required String description,
    required IconData icon,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: LamColors.blue,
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
                const SizedBox(height: 5),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  Widget _codeCard({
    required String code,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: LamColors.chalk,
        borderRadius: BorderRadius.circular(18),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Text(
          code,
          style: const TextStyle(
            color: LamColors.chalkText,
            fontFamily: LamText.mono,
            fontSize: 16,
            height: 1.5,
          ),
        ),
      ),
    );
  }
  Widget _stepCard({
    required String number,
    required String title,
    required String description,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: LamColors.blue,
            child: Text(
              number,
              style: const TextStyle(
                color: LamColors.ink,
                fontWeight: FontWeight.w800, fontFamily: LamText.display,),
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
                const SizedBox(height: 6),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  Widget _recapRow({
    required String title,
    required String description,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: LamColors.ink, fontFamily: LamText.display,),
          ),
          const SizedBox(height: 5),
          Text(
            description,
            style: const TextStyle(
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
  static Widget _queueCell(String value) {
    return Container(
      width: 82,
      height: 58,
      margin: const EdgeInsets.symmetric(horizontal: 3),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: LamColors.blue,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        value,
        style: const TextStyle(
          color: LamColors.ink,
          fontSize: 21,
          fontWeight: FontWeight.w800, fontFamily: LamText.display,),
      ),
    );
  }
}