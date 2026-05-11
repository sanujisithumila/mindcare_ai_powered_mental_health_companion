import 'package:flutter/material.dart';
import 'package:mindcare_ai_powered_mental_health_companion/l10n/app_localizations.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/questionnaire_service.dart';
import 'package:mindcare_ai_powered_mental_health_companion/components/shared/rating_guide_dialog.dart';

class QuestionnaireDialog extends StatefulWidget {
  final VoidCallback onComplete;
  final VoidCallback? onClose;

  const QuestionnaireDialog({
    super.key,
    required this.onComplete,
    this.onClose,
  });

  @override
  State<QuestionnaireDialog> createState() => _QuestionnaireDialogState();
}

class _QuestionnaireDialogState extends State<QuestionnaireDialog> {
  int _categoryIndex = 0;
  int _questionIndex = 0;
  bool _isSubmitting = false;

  final Map<int, List<int?>> _responses = {
    0: List.filled(6, null),
    1: List.filled(6, null),
    2: List.filled(6, null),
  };

  int? get _currentResponse => _responses[_categoryIndex]![_questionIndex];
  int get _totalAnswered => _responses.values.fold(
    0,
    (sum, list) => sum + list.where((r) => r != null).length,
  );
  bool get _isLastQuestion => _categoryIndex == 2 && _questionIndex == 5;

  List<String> _getCategories(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return [
      localizations.categoryStress,
      localizations.categoryAnxiety,
      localizations.categoryLoneliness,
    ];
  }

  List<List<String>> _getQuestions(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return [
      [
        localizations.stressQ1,
        localizations.stressQ2,
        localizations.stressQ3,
        localizations.stressQ4,
        localizations.stressQ5,
        localizations.stressQ6,
      ],
      [
        localizations.anxietyQ1,
        localizations.anxietyQ2,
        localizations.anxietyQ3,
        localizations.anxietyQ4,
        localizations.anxietyQ5,
        localizations.anxietyQ6,
      ],
      [
        localizations.lonelinessQ1,
        localizations.lonelinessQ2,
        localizations.lonelinessQ3,
        localizations.lonelinessQ4,
        localizations.lonelinessQ5,
        localizations.lonelinessQ6,
      ],
    ];
  }

  void _goNext() {
    final localizations = AppLocalizations.of(context)!;

    if (_currentResponse == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(localizations.pleaseAnswer),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_isLastQuestion) {
      _submit();
    } else if (_questionIndex < 5) {
      setState(() => _questionIndex++);
    } else {
      setState(() {
        _categoryIndex++;
        _questionIndex = 0;
      });
    }
  }

  void _goPrevious() {
    if (_questionIndex > 0) {
      setState(() => _questionIndex--);
    } else if (_categoryIndex > 0) {
      setState(() {
        _categoryIndex--;
        _questionIndex = 5;
      });
    }
  }

  Future<void> _submit() async {
    setState(() => _isSubmitting = true);

    try {
      await QuestionnaireService().saveResponse(
        stressResponses: _responses[0]!.cast<int>(),
        anxietyResponses: _responses[1]!.cast<int>(),
        lonelinessResponses: _responses[2]!.cast<int>(),
      );

      if (!mounted) return;

      final localizations = AppLocalizations.of(context)!;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Color(0xFFE0F7FA),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check,
                  color: Color(0xFF00BFA5),
                  size: 40,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                localizations.checkInComplete,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                localizations.canNowJournal,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey, fontSize: 14),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    widget.onComplete();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00BFA5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    localizations.done,
                    style: const TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final categories = _getCategories(context);
    final questions = _getQuestions(context);

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.checklist,
                    color: Color(0xFF00BFA5),
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    localizations.dailyCheckIn,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.grey),
                onPressed: widget.onClose ?? widget.onComplete,
              ),
            ],
          ),
          const Divider(height: 1),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => showDialog(
                context: context,
                builder: (_) => const RatingGuideDialog(),
              ),
              icon: const Icon(Icons.help_outline, size: 15),
              label: Text(
                localizations.ratingGuide,
                style: const TextStyle(fontSize: 12),
              ),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF00BFA5),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ),
          const SizedBox(height: 16),
          _buildCategoryTabs(categories),
          const SizedBox(height: 16),
          _buildProgress(localizations, categories),
          const SizedBox(height: 20),
          Text(
            questions[_categoryIndex][_questionIndex],
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          _buildRatingButtons(),
          const SizedBox(height: 24),
          _buildNavigation(localizations),
        ],
      ),
    );
  }

  Widget _buildCategoryTabs(List<String> categories) {
    return Row(
      children: List.generate(3, (i) {
        final isActive = i == _categoryIndex;
        final isDone = i < _categoryIndex;
        return Expanded(
          child: Container(
            margin: EdgeInsets.only(right: i < 2 ? 8 : 0),
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: isActive
                  ? const Color(0xFF00BFA5)
                  : isDone
                  ? const Color(0xFFE0F7FA)
                  : Colors.grey[200],
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  categories[i],
                  style: TextStyle(
                    color: isActive
                        ? Colors.white
                        : isDone
                        ? const Color(0xFF00BFA5)
                        : Colors.grey[600],
                    fontSize: 13,
                    fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                if (isDone) ...[
                  const SizedBox(width: 4),
                  const Icon(Icons.check, color: Color(0xFF00BFA5), size: 16),
                ],
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildProgress(
    AppLocalizations localizations,
    List<String> categories,
  ) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${categories[_categoryIndex]} • Q${_questionIndex + 1} ${localizations.ofLabel} 6',
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
            Text(
              '$_totalAnswered/18 ${localizations.totalAnswered}',
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: _totalAnswered / 18,
          backgroundColor: Colors.grey[200],
          valueColor: const AlwaysStoppedAnimation(Color(0xFF00BFA5)),
          minHeight: 6,
          borderRadius: BorderRadius.circular(3),
        ),
      ],
    );
  }

  Widget _buildRatingButtons() {
    final localizations = AppLocalizations.of(context)!;

    return Column(
      children: [
        Row(
          children: List.generate(5, (i) {
            final rating = i + 1;
            final isSelected = _currentResponse == rating;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(
                  () => _responses[_categoryIndex]![_questionIndex] = rating,
                ),
                child: Container(
                  margin: EdgeInsets.only(right: i < 4 ? 8 : 0),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF00BFA5)
                        : Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF00BFA5)
                          : Colors.grey[300]!,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Text(
                    '$rating',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Colors.white : Colors.grey[700],
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              localizations.notAtAll,
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
            Text(
              localizations.extremely,
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildNavigation(AppLocalizations localizations) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (_categoryIndex > 0 || _questionIndex > 0) ...[
          TextButton.icon(
            onPressed: _goPrevious,
            icon: const Icon(Icons.chevron_left, size: 20),
            label: Text(localizations.previous),
            style: TextButton.styleFrom(foregroundColor: Colors.grey[600]),
          ),
          const SizedBox(width: 12),
        ],
        ElevatedButton(
          onPressed: _isSubmitting ? null : _goNext,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF00BFA5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
          child: _isSubmitting
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _isLastQuestion
                          ? localizations.submit
                          : localizations.next,
                      style: const TextStyle(color: Colors.white),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.chevron_right, size: 20),
                  ],
                ),
        ),
      ],
    );
  }
}
