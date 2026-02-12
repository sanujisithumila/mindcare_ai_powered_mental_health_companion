import 'package:flutter/material.dart';

class QuestionnaireDialog extends StatefulWidget {
  final VoidCallback onComplete;

  const QuestionnaireDialog({super.key, required this.onComplete});

  @override
  State<QuestionnaireDialog> createState() => _QuestionnaireDialogState();
}

class _QuestionnaireDialogState extends State<QuestionnaireDialog> {
  String _currentCategory = 'stress';
  int _currentQuestionIndex = 0;
  Map<String, List<int>> _answers = {
    'stress': [],
    'anxiety': [],
    'loneliness': [],
  };

  final Map<String, List<Map<String, dynamic>>> _questions = {
    'stress': [
      {
        'question': 'How stressed have you felt today on a scale of 1-5?',
        'type': 'scale',
      },
      {
        'question': 'Have you felt overwhelmed by your responsibilities?',
        'type': 'scale',
      },
      {
        'question': 'Were you able to take breaks when needed?',
        'type': 'scale',
      },
      {
        'question':
            'Did physical tension (headache, tight shoulders) affect you?',
        'type': 'scale',
      },
      {
        'question': 'How well did you manage stressful situations today?',
        'type': 'scale',
      },
    ],
    'anxiety': [
      {
        'question': 'How anxious have you felt today on a scale of 1-5?',
        'type': 'scale',
      },
      {
        'question': 'Did you experience racing thoughts or excessive worry?',
        'type': 'scale',
      },
      {
        'question': 'Were you able to focus on tasks without feeling restless?',
        'type': 'scale',
      },
      {
        'question': 'Did you avoid any situations due to anxiety?',
        'type': 'scale',
      },
      {
        'question': 'How well did you sleep due to anxious thoughts?',
        'type': 'scale',
      },
      {
        'question': 'Did you practice any calming techniques today?',
        'type': 'scale',
      },
    ],
    'loneliness': [
      {
        'question': 'How connected did you feel to others today?',
        'type': 'scale',
      },
      {
        'question': 'Did you have meaningful conversations with someone?',
        'type': 'scale',
      },
      {
        'question': 'Did you feel isolated or left out at any point?',
        'type': 'scale',
      },
      {
        'question': 'Were you able to reach out to someone when needed?',
        'type': 'scale',
      },
      {
        'question': 'Do you feel you have people who understand you?',
        'type': 'scale',
      },
      {
        'question':
            'How satisfied are you with your social interactions today?',
        'type': 'scale',
      },
    ],
  };

  void _answerQuestion(int answer) {
    setState(() {
      _answers[_currentCategory]!.add(answer);
    });
  }

  void _nextQuestion() {
    setState(() {
      if (_currentQuestionIndex < _questions[_currentCategory]!.length - 1) {
        _currentQuestionIndex++;
      } else {
        // Move to next category
        if (_currentCategory == 'stress') {
          _currentCategory = 'anxiety';
          _currentQuestionIndex = 0;
        } else if (_currentCategory == 'anxiety') {
          _currentCategory = 'loneliness';
          _currentQuestionIndex = 0;
        } else {
          // All questions completed
          _showCompletionMessage();
        }
      }
    });
  }

  void _showCompletionMessage() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Check-In Complete"),
          content: Text("You can now journal or start a conversation."),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                widget.onComplete();
              },
              child: Text("Done"),
            ),
          ],
        );
      },
    );
  }

  void _previousQuestion() {
    setState(() {
      if (_currentQuestionIndex > 0) {
        _currentQuestionIndex--;
        _answers[_currentCategory]!.removeLast();
      } else {
        // Move to previous category
        if (_currentCategory == 'anxiety') {
          _currentCategory = 'stress';
          _currentQuestionIndex = _questions['stress']!.length - 1;
          _answers['anxiety']!.clear();
        } else if (_currentCategory == 'loneliness') {
          _currentCategory = 'anxiety';
          _currentQuestionIndex = _questions['anxiety']!.length - 1;
          _answers['loneliness']!.clear();
        }
      }
    });
  }

  int _getTotalAnsweredQuestions() {
    return _answers['stress']!.length +
        _answers['anxiety']!.length +
        _answers['loneliness']!.length;
  }

  Color _getCategoryColor() {
    switch (_currentCategory) {
      case 'stress':
        return const Color(0xFF00BFA5); // Teal
      case 'anxiety':
        return const Color(0xFF80DEEA); // Light cyan
      case 'loneliness':
        return const Color(0xFF00BFA5); // Teal
      default:
        return const Color(0xFF00BFA5);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentQuestions = _questions[_currentCategory]!;
    final currentQuestion = currentQuestions[_currentQuestionIndex];
    final totalQuestions = 17;
    final answeredQuestions = _getTotalAnsweredQuestions();

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Container(
        constraints: const BoxConstraints(
          maxWidth: 600,
          maxHeight: 400, // Adjusted to match the dynamic box size
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
              child: Container(
                height: 6,
                child: LinearProgressIndicator(
                  value: answeredQuestions / totalQuestions,
                  backgroundColor: Colors.grey[200],
                  valueColor: AlwaysStoppedAnimation<Color>(
                    _getCategoryColor(),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE0F7FA),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.assignment_turned_in_outlined,
                              color: Color(0xFF00BFA5),
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            "Daily Check-In",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A1A1A),
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        onPressed: () {
                          Navigator.of(context).maybePop();
                          widget.onComplete();
                        },
                        icon: const Icon(Icons.close),
                        iconSize: 24,
                        color: Colors.grey[600],
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Category tabs with beautiful styling
                  Row(
                    children: [
                      _buildCategoryTab('Stress', 'stress'),
                      const SizedBox(width: 10),
                      _buildCategoryTab('Anxiety', 'anxiety'),
                      const SizedBox(width: 10),
                      _buildCategoryTab('Loneliness', 'loneliness'),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Progress text
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "${_currentCategory.substring(0, 1).toUpperCase()}${_currentCategory.substring(1)} • Q${_currentQuestionIndex + 1} of ${currentQuestions.length}",
                        style: TextStyle(
                          color: Colors.grey[700],
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        "$answeredQuestions/$totalQuestions total",
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // Question
                  Text(
                    currentQuestion['question'],
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1A1A1A),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 36),

                  // Answer options - smaller rounded boxes
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(5, (index) {
                      return GestureDetector(
                        onTap: () {
                          _answerQuestion(index + 1);
                          Future.delayed(const Duration(milliseconds: 200), () {
                            _nextQuestion();
                          });
                        },
                        child: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F8FA),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.grey[300]!,
                              width: 1.5,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              "${index + 1}",
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey[800],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 18),

                  // Labels
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Not at all",
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          "Extremely",
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Navigation buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (answeredQuestions > 0)
                        TextButton.icon(
                          onPressed: _previousQuestion,
                          icon: const Icon(Icons.arrow_back, size: 18),
                          label: const Text("Previous"),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.grey[700],
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                          ),
                        )
                      else
                        const SizedBox(),
                      Row(
                        children: [
                          Text(
                            "Next",
                            style: TextStyle(
                              color: _getCategoryColor(),
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.arrow_forward,
                            size: 18,
                            color: _getCategoryColor(),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryTab(String label, String category) {
    bool isActive = _currentCategory == category;
    bool isCompleted = category == 'stress'
        ? _answers['stress']!.length == 5
        : category == 'anxiety'
        ? _answers['anxiety']!.length == 6
        : _answers['loneliness']!.length == 6;

    Color activeColor = const Color(0xFF00BFA5);
    Color completedColor = const Color(0xFFE0F7FA);
    Color inactiveColor = const Color(0xFFF5F5F5);

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isActive
              ? activeColor
              : isCompleted
              ? completedColor
              : inactiveColor,
          borderRadius: BorderRadius.circular(25),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isCompleted && !isActive)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Icon(Icons.check_circle, size: 16, color: activeColor),
              ),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isActive
                    ? Colors.white
                    : isCompleted
                    ? activeColor
                    : Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
