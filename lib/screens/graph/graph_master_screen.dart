import 'package:flutter/material.dart';
import '../../utils/nav.dart';
import '../../widgets/mr_lam.dart';
import '../../services/analytics_service.dart';
import '../../utils/progress.dart';
import '../../theme/app_theme.dart';
import '../../widgets/meadow.dart';
class GraphMasterScreen extends StatefulWidget {
  const GraphMasterScreen({super.key});
  @override
  State<GraphMasterScreen> createState() =>
      _GraphMasterScreenState();
}
class _GraphMasterScreenState extends State<GraphMasterScreen> {
  int currentQuestion = 0;
  int score = 0;
  bool answered = false;
  int? selectedAnswer;
  final List<_GraphQuestion> questions = const [
    _GraphQuestion(
      question: 'What are the basic components of a graph?',
      options: [
        'Stacks and Queues',
        'Vertices and Edges',
        'Arrays and Indexes',
        'Nodes and Pointers only',
      ],
      answer: 1,
      explanation:
          'A graph consists of vertices (nodes) and edges (connections).',
    ),
    _GraphQuestion(
      question:
          'What is a vertex in a graph?',
      options: [
        'A connection between two nodes',
        'A node in the graph',
        'A graph algorithm',
        'A graph traversal',
      ],
      answer: 1,
      explanation:
          'A vertex represents an individual node in a graph.',
    ),
    _GraphQuestion(
      question:
          'Which graph has edges with a direction?',
      options: [
        'Undirected Graph',
        'Directed Graph',
        'Binary Graph',
        'Linear Graph',
      ],
      answer: 1,
      explanation:
          'A directed graph contains edges that have a specific direction.',
    ),
    _GraphQuestion(
      question:
          'Which traversal explores a graph level by level?',
      options: [
        'DFS',
        'BFS',
        'Binary Search',
        'Insertion Sort',
      ],
      answer: 1,
      explanation:
          'Breadth First Search (BFS) explores vertices level by level.',
    ),
    _GraphQuestion(
      question:
          'Which traversal goes as deep as possible before backtracking?',
      options: [
        'BFS',
        'DFS',
        'Linear Search',
        'Binary Search',
      ],
      answer: 1,
      explanation:
          'Depth First Search (DFS) explores deeply before backtracking.',
    ),
    _GraphQuestion(
      question:
          'What is a cycle in a graph?',
      options: [
        'A graph with no edges',
        'A path that returns to its starting vertex',
        'A graph with one vertex',
        'A disconnected graph',
      ],
      answer: 1,
      explanation:
          'A cycle is a path that starts and eventually returns to the same vertex.',
    ),
  ];
  @override
  Widget build(BuildContext context) {
    // (the question is only looked up while there is one left, so the
    // result view no longer reads past the end of the list)
    return MeadowScaffold(
      title: 'Graphs - Master',
      subtitle: 'master · quiz challenge',
      showStats: true,
      hills: .12,
      seed: 76,
      body: SafeArea(
        top: false,
        child: currentQuestion >= questions.length
            ? _buildResult()
            : _buildQuestion(questions[currentQuestion]),
      ),
    );
  }
  // ==========================================================
  // QUESTION
  // ==========================================================
  Widget _buildQuestion(_GraphQuestion question) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Question ${currentQuestion + 1}/${questions.length}',
                style: LamText.h(16, color: LamColors.skyText),
              ),
              LamChip(
                leading: const Icon(Icons.star_rounded, size: 18, color: LamColors.yellowDeep),
                label: 'Score: $score',
              ),
            ],
          ),
          const SizedBox(height: 10),
          LamProgressBar(
            value: (currentQuestion + 1) / questions.length,
            height: 12,
            track: Colors.white.withValues(alpha: .75),
          ),
          const SizedBox(height: 18),
          LamCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: LamColors.lavender,
                    shape: BoxShape.circle,
                    border: Border.all(color: LamColors.ink, width: 2.5),
                  ),
                  child: const Icon(
                    Icons.hub_rounded,
                    color: LamColors.ink,
                    size: 30,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  question.question,
                  textAlign: TextAlign.center,
                  style: LamText.h(21).copyWith(height: 1.25),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: question.options.length,
              itemBuilder: (context, index) {
                return _optionButton(
                  question,
                  index,
                );
              },
            ),
          ),
          if (answered)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: LamPill(
                label: currentQuestion == questions.length - 1
                    ? 'FINISH'
                    : 'NEXT QUESTION',
                height: 56,
                onTap: _nextQuestion,
              ),
            ),
        ],
      ),
    );
  }
  // ==========================================================
  // OPTION BUTTON
  // ==========================================================
  Widget _optionButton(
    _GraphQuestion question,
    int index,
  ) {
    final bool isSelected = selectedAnswer == index;
    final bool isCorrect = question.answer == index;
    Color backgroundColor = Colors.white;
    Color borderColor = const Color(0x261E1B18);
    if (answered && isCorrect) {
      backgroundColor = LamColors.green;
      borderColor = LamColors.ink;
    } else if (answered && isSelected && !isCorrect) {
      backgroundColor = LamColors.coral;
      borderColor = LamColors.ink;
    } else if (answered) {
      backgroundColor = LamColors.locked;
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: answered
              ? null
              : () {
                  _selectAnswer(index);
                },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: borderColor,
                width: 2.8,
              ),
              boxShadow: const [BoxShadow(color: Color(0x0D000000), offset: Offset(0, 4))],
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: answered && isCorrect
                        ? Colors.white
                        : const Color(0xFFF3EEE2),
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(color: LamColors.ink, width: 2),
                  ),
                  child: Text(
                    String.fromCharCode(97 + index),
                    style: LamText.h(16),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    question.options[index],
                    style: LamText.h(16.5, weight: FontWeight.w700).copyWith(height: 1.25),
                  ),
                ),
                if (answered && (isCorrect || isSelected))
                  Icon(
                    isCorrect ? Icons.check_circle_rounded : Icons.cancel_rounded,
                    color: LamColors.ink,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  // ==========================================================
  // SELECT ANSWER
  // ==========================================================
  void _selectAnswer(int index) {
    final question = questions[currentQuestion];
    Analytics.record('graph', index == question.answer);
    setState(() {
      selectedAnswer = index;
      answered = true;
      if (index == question.answer) {
        score++;
      }
    });
  }
  // ==========================================================
  // NEXT QUESTION
  // ==========================================================
  void _nextQuestion() {
    setState(() {
      currentQuestion++;
      selectedAnswer = null;
      answered = false;
    });
  }
  // ==========================================================
  // RESULT
  // ==========================================================
  Widget _buildResult() {
    final double percentage =
        (score / questions.length) * 100;
    final bool passed = percentage >= 60;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: LamCard(
          padding: const EdgeInsets.all(26),
          child: Column(
            children: [
              Icon(
                passed
                    ? Icons.emoji_events_rounded
                    : Icons.refresh_rounded,
                size: 84,
                color: passed
                    ? LamColors.yellowDeep
                    : LamColors.lockedText,
              ),
              const SizedBox(height: 14),
              Text(
                passed
                    ? 'Graph Master Completed!'
                    : 'Keep Practicing!',
                textAlign: TextAlign.center,
                style: LamText.h(28),
              ),
              const SizedBox(height: 14),
              Text(
                '$score / ${questions.length}',
                style: LamText.h(46),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: passed ? LamColors.green : LamColors.locked,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  '${percentage.toStringAsFixed(0)}%',
                  style: LamText.h(18),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                passed
                    ? 'Excellent! You have mastered the basics of Graphs.'
                    : 'Review the Learn and Animate modules and try again.',
                textAlign: TextAlign.center,
                style: LamText.b(15.5, color: LamColors.muted),
              ),
              const SizedBox(height: 22),
              LamPill(
                label: passed
                    ? 'COMPLETE MASTER'
                    : 'TRY AGAIN',
                icon: passed
                    ? Icons.check_circle_rounded
                    : Icons.refresh_rounded,
                height: 56,
                onTap: passed
                    ? _completeMaster
                    : _restart,
              ),
            ],
          ),
        ),
      ),
    );
  }
  // ==========================================================
  // RESTART
  // ==========================================================
  void _restart() {
    setState(() {
      currentQuestion = 0;
      score = 0;
      selectedAnswer = null;
      answered = false;
    });
  }
  // ==========================================================
  // COMPLETE MASTER
  // ==========================================================
  void _completeMaster() {
    Progress.markGraphMasterCompleted();
    MrLam.queued = 'complete';
    popToBuilding(context);
  }
}
// ==========================================================
// QUESTION MODEL
// ==========================================================
class _GraphQuestion {
  final String question;
  final List<String> options;
  final int answer;
  final String explanation;
  const _GraphQuestion({
    required this.question,
    required this.options,
    required this.answer,
    required this.explanation,
  });
}
