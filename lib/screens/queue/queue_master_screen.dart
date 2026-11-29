import 'package:flutter/material.dart';
import '../../utils/nav.dart';
import '../../services/analytics_service.dart';
import '../../widgets/lesson_complete.dart';
import '../../utils/progress.dart';
import '../../theme/app_theme.dart';
import '../../widgets/meadow.dart';
class QueueMasterScreen extends StatefulWidget {
  const QueueMasterScreen({super.key});
  @override
  State<QueueMasterScreen> createState() =>
      _QueueMasterScreenState();
}
class _QueueMasterScreenState extends State<QueueMasterScreen> {
  // ==========================================================
  // QUEUE MASTER QUESTIONS
  // ==========================================================
  final List<Map<String, dynamic>> _questions = [
    {
      'question': 'What principle does a Queue follow?',
      'options': [
        'LIFO',
        'FIFO',
        'Random order',
        'FILO only',
      ],
      'answer': 1,
    },
    {
      'question':
          'Which element is removed first from a Queue?',
      'options': [
        'The rear element',
        'The middle element',
        'The front element',
        'The last inserted element',
      ],
      'answer': 2,
    },
    {
      'question':
          'Which operation is used to add an element to a Queue?',
      'options': [
        'Dequeue',
        'Peek',
        'Enqueue',
        'Delete',
      ],
      'answer': 2,
    },
    {
      'question':
          'Which operation removes an element from the Queue?',
      'options': [
        'Enqueue',
        'Dequeue',
        'Peek',
        'Show',
      ],
      'answer': 1,
    },
    {
      'question':
          'Where is a new element normally inserted in a Queue?',
      'options': [
        'At the FRONT',
        'At the REAR',
        'At the middle',
        'At any position',
      ],
      'answer': 1,
    },
    {
      'question':
          'Where is an element normally removed from a Queue?',
      'options': [
        'At the REAR',
        'At the middle',
        'At the FRONT',
        'At any position',
      ],
      'answer': 2,
    },
    {
      'question':
          'What happens when Dequeue is performed on an empty Queue?',
      'options': [
        'Overflow',
        'Underflow',
        'The Queue is automatically created',
        'A new element is added',
      ],
      'answer': 1,
    },
    {
      'question':
          'What happens when Enqueue is performed on a full Queue?',
      'options': [
        'Underflow',
        'Overflow',
        'The Queue becomes empty',
        'Dequeue occurs automatically',
      ],
      'answer': 1,
    },
    {
      'question':
          'Suppose we enqueue 10, then 20, then 30. Which element is at the FRONT?',
      'options': [
        '10',
        '20',
        '30',
        'None',
      ],
      'answer': 0,
    },
    {
      'question':
          'If a Queue contains 10, 20, 30 and we perform DEQUEUE, what remains at the FRONT?',
      'options': [
        '10',
        '20',
        '30',
        'The Queue becomes empty',
      ],
      'answer': 1,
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
  // ==========================================================
  // ANSWER SELECTION
  // ==========================================================
  void _selectAnswer(int index) {
    if (_answerSubmitted) {
      return;
    }
    setState(() {
      _selectedAnswer = index;
    });
  }
  // ==========================================================
  // SUBMIT ANSWER
  // ==========================================================
  void _submitAnswer() {
    if (_selectedAnswer == null) {
      _showMessage(
        'Please select an answer first.',
      );
      return;
    }
    final correctAnswer =
        _questions[_currentQuestion]['answer'] as int;
    setState(() {
      _answerSubmitted = true;
      if (_selectedAnswer == correctAnswer) {
        _correctAnswers++;
        Analytics.record('queue', true);
      } else {
        _wrongAnswers++;
        Analytics.record('queue', false);
      }
    });
  }
  // ==========================================================
  // NEXT QUESTION
  // ==========================================================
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
  // ==========================================================
  // FINISH MASTER
  // ==========================================================
  void _finishMaster() {
    Progress.markQueueMasterCompleted();
    final finalAccuracy =
        (_correctAnswers / _totalQuestions) * 100;
    final int xp = _correctAnswers * 10;
    final int coins = _correctAnswers * 5;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => LessonComplete(
          xp: xp,
          coins: coins,
          accuracy: finalAccuracy,
          onContinue: () {
            popToBuilding(context);
          },
        ),
      ),
    );
  }
  // ==========================================================
  // MESSAGE
  // ==========================================================
  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
  // ==========================================================
  // OPTION COLORS
  // ==========================================================
  Color _optionColor(int index) {
    if (!_answerSubmitted) {
      if (_selectedAnswer == index) {
        return LamColors.yellow;
      }
      return Colors.white;
    }
    final correctAnswer =
        _questions[_currentQuestion]['answer'] as int;
    if (index == correctAnswer) {
      return LamColors.green;
    }
    if (index == _selectedAnswer &&
        _selectedAnswer != correctAnswer) {
      return LamColors.coral;
    }
    return LamColors.locked;
  }
  Color _optionBorderColor(int index) {
    if (!_answerSubmitted) {
      if (_selectedAnswer == index) {
        return LamColors.ink;
      }
      return const Color(0x261E1B18);
    }
    final correctAnswer =
        _questions[_currentQuestion]['answer'] as int;
    if (index == correctAnswer) {
      return LamColors.ink;
    }
    if (index == _selectedAnswer &&
        _selectedAnswer != correctAnswer) {
      return LamColors.ink;
    }
    return const Color(0x141E1B18);
  }
  IconData? _optionIcon(int index) {
    if (!_answerSubmitted) {
      return null;
    }
    final correctAnswer =
        _questions[_currentQuestion]['answer'] as int;
    if (index == correctAnswer) {
      return Icons.check_circle_rounded;
    }
    if (index == _selectedAnswer &&
        _selectedAnswer != correctAnswer) {
      return Icons.cancel_rounded;
    }
    return null;
  }
  String _feedbackText() {
    final correctAnswer =
        _questions[_currentQuestion]['answer'] as int;
    if (_selectedAnswer == correctAnswer) {
      return 'Correct! Great job! 🎉';
    }
    return 'Not quite. The correct answer is '
        '${_questions[_currentQuestion]['options'][correctAnswer]}.';
  }
  @override
  Widget build(BuildContext context) {
    final question = _questions[_currentQuestion];
    final String questionText =
        question['question'] as String;
    final List<String> options =
        List<String>.from(question['options']);
    final int progressNumber = _currentQuestion + 1;
    return MeadowScaffold(
      title: 'Queue - Master',
      subtitle: 'master · quiz challenge',
      showStats: true,
      hills: .12,
      seed: 74,
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildProgressCard(progressNumber),
              const SizedBox(height: 14),
              _buildScoreCard(),
              const SizedBox(height: 16),
              _buildQuestionCard(
                questionText,
                progressNumber,
              ),
              const SizedBox(height: 16),
              ...List.generate(
                options.length,
                (index) => Padding(
                  padding: const EdgeInsets.only(
                    bottom: 12,
                  ),
                  child: _buildOption(
                    index,
                    options[index],
                  ),
                ),
              ),
              if (_answerSubmitted) ...[
                const SizedBox(height: 5),
                _buildFeedbackCard(),
              ],
              const SizedBox(height: 18),
              _buildActionButton(),
              const SizedBox(height: 22),
              _buildTipCard(),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildProgressCard(int progressNumber) {
    final progress =
        progressNumber / _totalQuestions;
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
                  '$progressNumber / $_totalQuestions',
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
  Widget _buildScoreCard() {
    return Row(
      children: [
        Expanded(
          child: _scoreBox(
            title: 'Correct',
            value: '$_correctAnswers',
            icon: Icons.check_circle_rounded,
            iconColor: LamColors.success,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _scoreBox(
            title: 'Wrong',
            value: '$_wrongAnswers',
            icon: Icons.cancel_rounded,
            iconColor: LamColors.coral,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _scoreBox(
            title: 'Accuracy',
            value: '${_accuracy.toStringAsFixed(0)}%',
            icon: Icons.track_changes_rounded,
            iconColor: LamColors.blue,
          ),
        ),
      ],
    );
  }
  Widget _scoreBox({
    required String title,
    required String value,
    required IconData icon,
    required Color iconColor,
  }) {
    return LamCard(
      radius: 18,
      padding: const EdgeInsets.symmetric(
        vertical: 13,
        horizontal: 8,
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: iconColor,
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
  Widget _buildQuestionCard(
    String questionText,
    int progressNumber,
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
                  color: LamColors.blue,
                  shape: BoxShape.circle,
                  border: Border.all(color: LamColors.ink, width: 2.2),
                ),
                child: const Icon(
                  Icons.queue,
                  color: LamColors.ink,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Text('question $progressNumber', style: LamText.small()),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            questionText,
            style: LamText.h(22).copyWith(height: 1.25),
          ),
        ],
      ),
    );
  }
  Widget _buildOption(
    int index,
    String option,
  ) {
    final selected =
        _selectedAnswer == index;
    final borderColor =
        _optionBorderColor(index);
    final backgroundColor =
        _optionColor(index);
    final icon =
        _optionIcon(index);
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
            color: backgroundColor,
            borderRadius:
                BorderRadius.circular(20),
            border: Border.all(
              color: borderColor,
              width: 2.8,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: selected ? .14 : .05),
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
                  color: selected && !_answerSubmitted
                      ? Colors.white
                      : const Color(0xFFF3EEE2),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: LamColors.ink, width: 2),
                ),
                child: Text(
                  String.fromCharCode(97 + index),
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
              if (icon != null)
                Icon(
                  icon,
                  color: LamColors.ink,
                ),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildFeedbackCard() {
    final correctAnswer =
        _questions[_currentQuestion]['answer']
            as int;
    final isCorrect =
        _selectedAnswer == correctAnswer;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isCorrect ? const Color(0xFFE6F6E3) : const Color(0xFFFFE6E3),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: LamColors.ink, width: 2.5),
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Icon(
            isCorrect
                ? Icons.celebration_rounded
                : Icons.lightbulb_rounded,
            color: isCorrect ? LamColors.successDark : const Color(0xFFB0342B),
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _feedbackText(),
              style: LamText.b(15.5, weight: FontWeight.w800, color: isCorrect ? LamColors.successDark : const Color(0xFFB0342B)),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildActionButton() {
    return LamPill(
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
    );
  }
  Widget _buildTipCard() {
    return LamTip('Tip: Remember the Queue rule — '
                'FIFO means First In, First Out. '
                'Enqueue adds an element at the REAR '
                'and Dequeue removes an element from the FRONT.');
  }
}
