import 'package:flutter/material.dart';
import '../../utils/nav.dart';
import '../../widgets/mr_lam.dart';
import '../../services/analytics_service.dart';
import '../../utils/progress.dart';
import '../../theme/app_theme.dart';
import '../../widgets/meadow.dart';
class TreeMasterScreen extends StatefulWidget {
  const TreeMasterScreen({super.key});
  @override
  State<TreeMasterScreen> createState() =>
      _TreeMasterScreenState();
}
class _TreeMasterScreenState extends State<TreeMasterScreen> {
  final List<Map<String, dynamic>> _questions = [
    {
      'question': 'What is the topmost node of a tree called?',
      'options': [
        'Leaf',
        'Root',
        'Child',
        'Edge',
      ],
      'answer': 1,
    },
    {
      'question':
          'What is a node with no children called?',
      'options': [
        'Root',
        'Parent',
        'Leaf',
        'Edge',
      ],
      'answer': 2,
    },
    {
      'question':
          'How many children can a node have in a Binary Tree?',
      'options': [
        'At most two',
        'Exactly three',
        'Only one',
        'Unlimited only',
      ],
      'answer': 0,
    },
    {
      'question':
          'What connects two nodes in a tree?',
      'options': [
        'Index',
        'Edge',
        'Array',
        'Stack',
      ],
      'answer': 1,
    },
    {
      'question':
          'Which traversal visits Root, Left, Right?',
      'options': [
        'Inorder',
        'Postorder',
        'Preorder',
        'Level Order',
      ],
      'answer': 2,
    },
    {
      'question':
          'Which traversal follows Left, Root, Right?',
      'options': [
        'Inorder',
        'Preorder',
        'Postorder',
        'Level Order',
      ],
      'answer': 0,
    },
    {
      'question':
          'Which traversal follows Left, Right, Root?',
      'options': [
        'Preorder',
        'Inorder',
        'Postorder',
        'Level Order',
      ],
      'answer': 2,
    },
    {
      'question':
          'In a Binary Search Tree, smaller values are normally placed where?',
      'options': [
        'Right subtree',
        'Left subtree',
        'Root only',
        'Outside the tree',
      ],
      'answer': 1,
    },
    {
      'question':
          'What type of data structure is a tree?',
      'options': [
        'Linear',
        'Non-linear',
        'Sequential only',
        'Circular only',
      ],
      'answer': 1,
    },
    {
      'question':
          'Which node can have children?',
      'options': [
        'Parent node',
        'Leaf only',
        'Edge',
        'Null node',
      ],
      'answer': 0,
    },
  ];
  int _currentQuestion = 0;
  int _correctAnswers = 0;
  int _wrongAnswers = 0;
  int? _selectedAnswer;
  bool _answerSubmitted = false;
  int get _totalQuestions => _questions.length;
  double get _accuracy {
    if (_currentQuestion == 0) {
      return 0;
    }
    return (_correctAnswers / _currentQuestion) * 100;
  }
  void _selectAnswer(int index) {
    if (_answerSubmitted) {
      return;
    }
    setState(() {
      _selectedAnswer = index;
    });
  }
  void _submitAnswer() {
    if (_selectedAnswer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please select an answer first.',
          ),
        ),
      );
      return;
    }
    final correctAnswer =
        _questions[_currentQuestion]['answer'] as int;
    setState(() {
      _answerSubmitted = true;
      if (_selectedAnswer == correctAnswer) {
        _correctAnswers++;
        Analytics.record('tree', true);
      } else {
        _wrongAnswers++;
        Analytics.record('tree', false);
      }
    });
  }
  void _nextQuestion() {
    if (_currentQuestion == _totalQuestions - 1) {
      _finishMaster();
      return;
    }
    setState(() {
      _currentQuestion++;
      _selectedAnswer = null;
      _answerSubmitted = false;
    });
  }
  void _finishMaster() {
    final accuracy =
        (_correctAnswers / _totalQuestions) * 100;
    final xp = _correctAnswers * 10;
    final coins = _correctAnswers * 5;
    Progress.markTreeMasterCompleted();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => TreeMasterResultScreen(
          xp: xp,
          coins: coins,
          accuracy: accuracy,
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    final question = _questions[_currentQuestion];
    final String questionText =
        question['question'] as String;
    final List<String> options =
        List<String>.from(question['options']);
    final int questionNumber =
        _currentQuestion + 1;
    return MeadowScaffold(
      title: 'Trees - Master',
      subtitle: 'master · quiz challenge',
      showStats: true,
      hills: .12,
      seed: 75,
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.stretch,
            children: [
              _progressCard(questionNumber),
              const SizedBox(height: 14),
              _scoreCard(),
              const SizedBox(height: 16),
              _questionCard(
                questionText,
                questionNumber,
              ),
              const SizedBox(height: 16),
              ...List.generate(
                options.length,
                (index) {
                  return Padding(
                    padding:
                        const EdgeInsets.only(
                      bottom: 12,
                    ),
                    child: _option(
                      index,
                      options[index],
                    ),
                  );
                },
              ),
              if (_answerSubmitted) ...[
                const SizedBox(height: 5),
                _feedbackCard(),
              ],
              const SizedBox(height: 18),
              LamPill(
                label: _answerSubmitted
                    ? (_currentQuestion ==
                            _totalQuestions - 1
                        ? 'Finish Master'
                        : 'Next Question')
                    : 'Submit Answer',
                height: 58,
                fontSize: 21,
                onTap: _answerSubmitted
                    ? _nextQuestion
                    : _submitAnswer,
              ),
              const SizedBox(height: 22),
              _tipCard(),
            ],
          ),
        ),
      ),
    );
  }
  Widget _progressCard(int number) {
    final progress =
        number / _totalQuestions;
    return LamCard(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      child: Column(
        children: [
          Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
            children: [
              Text('master challenge', style: LamText.h(21)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: LamColors.ink,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  '$number / $_totalQuestions',
                  style: LamText.h(14, color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          LamProgressBar(value: progress, height: 12),
        ],
      ),
    );
  }
  Widget _scoreCard() {
    return Row(
      children: [
        Expanded(
          child: _scoreBox(
            'Correct',
            '$_correctAnswers',
            Icons.check_circle_rounded,
            LamColors.success,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _scoreBox(
            'Wrong',
            '$_wrongAnswers',
            Icons.cancel_rounded,
            LamColors.coral,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _scoreBox(
            'Accuracy',
            '${_accuracy.toStringAsFixed(0)}%',
            Icons.track_changes_rounded,
            LamColors.teal,
          ),
        ),
      ],
    );
  }
  Widget _scoreBox(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return LamCard(
      radius: 18,
      padding: const EdgeInsets.symmetric(
        vertical: 13,
        horizontal: 5,
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 26,
          ),
          const SizedBox(height: 6),
          Text(value, style: LamText.h(22)),
          const SizedBox(height: 3),
          Text(title.toLowerCase(), style: LamText.small()),
        ],
      ),
    );
  }
  Widget _questionCard(
    String question,
    int number,
  ) {
    return LamCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: LamColors.teal,
                  shape: BoxShape.circle,
                  border: Border.all(color: LamColors.ink, width: 2.2),
                ),
                child: const Icon(
                  Icons.account_tree_rounded,
                  color: LamColors.ink,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Text('question $number', style: LamText.small()),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            question,
            style: LamText.h(22).copyWith(height: 1.25),
          ),
        ],
      ),
    );
  }
  Widget _option(
    int index,
    String option,
  ) {
    final correctAnswer =
        _questions[_currentQuestion]['answer']
            as int;
    final isSelected =
        _selectedAnswer == index;
    final isCorrect =
        index == correctAnswer;
    Color background = Colors.white;
    Color border = const Color(0x261E1B18);
    if (_answerSubmitted) {
      if (isCorrect) {
        background = LamColors.green;
        border = LamColors.ink;
      } else if (isSelected) {
        background = LamColors.coral;
        border = LamColors.ink;
      } else {
        background = LamColors.locked;
      }
    } else if (isSelected) {
      background = LamColors.yellow;
      border = LamColors.ink;
    }
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _selectAnswer(index),
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration:
              const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: background,
            borderRadius:
                BorderRadius.circular(20),
            border: Border.all(
              color: border,
              width: 2.8,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isSelected ? .14 : .05),
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected &&
                          !_answerSubmitted
                      ? Colors.white
                      : const Color(0xFFF3EEE2),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: LamColors.ink, width: 2),
                ),
                child: Text(
                  String.fromCharCode(
                    97 + index,
                  ),
                  style: LamText.h(17),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  option,
                  style: LamText.h(17, weight: FontWeight.w700).copyWith(height: 1.25),
                ),
              ),
              if (_answerSubmitted &&
                  isCorrect)
                const Icon(
                  Icons.check_circle_rounded,
                  color: LamColors.ink,
                ),
              if (_answerSubmitted &&
                  isSelected &&
                  !isCorrect)
                const Icon(
                  Icons.cancel_rounded,
                  color: LamColors.ink,
                ),
            ],
          ),
        ),
      ),
    );
  }
  Widget _feedbackCard() {
    final correctAnswer =
        _questions[_currentQuestion]['answer']
            as int;
    final correct =
        _selectedAnswer == correctAnswer;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: correct ? const Color(0xFFE6F6E3) : const Color(0xFFFFE6E3),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: LamColors.ink, width: 2.5),
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Icon(
            correct
                ? Icons.celebration_rounded
                : Icons.lightbulb_rounded,
            color: correct ? LamColors.successDark : const Color(0xFFB0342B),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              correct
                  ? 'Correct! Great job! 🎉'
                  : 'Not quite. The correct answer is '
                    '${_questions[_currentQuestion]['options'][correctAnswer]}.',
              style: LamText.b(15.5, weight: FontWeight.w800, color: correct ? LamColors.successDark : const Color(0xFFB0342B)),
            ),
          ),
        ],
      ),
    );
  }
  Widget _tipCard() {
    return const LamTip(
      'Tip: Remember the basic Tree structure — '
      'Root at the top, children below it, and '
      'leaf nodes have no children.',
    );
  }
}
// ============================================================
// TREE MASTER RESULT
// ============================================================
class TreeMasterResultScreen extends StatelessWidget {
  final int xp;
  final int coins;
  final double accuracy;
  const TreeMasterResultScreen({
    super.key,
    required this.xp,
    required this.coins,
    required this.accuracy,
  });
  void _backToBuilding(BuildContext context) {
    popToBuilding(context);
  }
  Widget _stat(Widget icon, String value, String label) => Expanded(
        child: LamCard(
          margin: const EdgeInsets.symmetric(horizontal: 5),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          child: Column(children: [
            icon,
            const SizedBox(height: 4),
            FittedBox(child: Text(value, style: LamText.h(24))),
            Text(label, style: LamText.small()),
          ]),
        ),
      );
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LamColors.sky4,
      body: Stack(children: [
        const Positioned.fill(child: MeadowBackground(hills: .3, seed: 82, flowers: 18)),
        SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
                child: Row(children: [
                  LamBackButton(onPressed: () => _backToBuilding(context)),
                  const Spacer(),
                  const StatChips(),
                ]),
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(22),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.emoji_events_rounded,
                            color: LamColors.yellowDeep,
                            size: 96,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Tree Master Complete!',
                            textAlign: TextAlign.center,
                            style: LamText.h(32),
                          ),
                          const SizedBox(height: 20),
                          Row(children: [
                            _stat(const XpCoin(size: 26), '+$xp', 'xp'),
                            _stat(const Icon(Icons.monetization_on_rounded, size: 28, color: LamColors.yellowDeep), '+$coins', 'coins'),
                            _stat(const Icon(Icons.track_changes_rounded, size: 28, color: LamColors.teal), '${accuracy.toStringAsFixed(0)}%', 'accuracy'),
                          ]),
                          const SizedBox(height: 26),
                          LamPill(
                            label: 'Back to Tree Building',
                            height: 58,
                            onTap: () => _backToBuilding(context),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const MrLam('complete'),
      ]),
    );
  }
}
