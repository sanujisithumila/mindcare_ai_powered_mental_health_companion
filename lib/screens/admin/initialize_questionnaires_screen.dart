import 'package:flutter/material.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/questionnaire_set_service.dart';

class InitializeQuestionnairesScreen extends StatefulWidget {
  const InitializeQuestionnairesScreen({super.key});

  @override
  State<InitializeQuestionnairesScreen> createState() =>
      _InitializeQuestionnairesScreenState();
}

class _InitializeQuestionnairesScreenState
    extends State<InitializeQuestionnairesScreen> {
  bool _isLoading = false;
  String _message = '';
  bool _success = false;

  Future<void> _initializeQuestionnaires() async {
    setState(() {
      _isLoading = true;
      _message = 'Initializing questionnaire sets...';
    });

    try {
      await QuestionnaireSetService().initializeDefaultQuestionnaires();
      setState(() {
        _success = true;
        _message =
            '✅ Successfully initialized questionnaire sets!\n\n'
            '• Original Set V1 (18 questions)\n'
            '• Dynamic Set V2 (18 questions)\n\n'
            'Both sets are now active in Firestore.';
      });
    } catch (e) {
      setState(() {
        _success = false;
        _message = '❌ Error: ${e.toString()}';
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Initialize Questionnaires'),
        backgroundColor: const Color(0xFF0E365E),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.psychology, size: 80, color: Color(0xFF0E365E)),
            const SizedBox(height: 24),
            const Text(
              'Questionnaire Setup',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0E365E),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            const Text(
              'This will create the following questionnaire sets in Firestore:\n\n'
              '• Original Set V1 (Stress, Anxiety, Loneliness)\n'
              '• Dynamic Set V2 (Alternate versions)\n\n'
              'Each set contains 18 questions (6 per category)',
              style: TextStyle(fontSize: 15, height: 1.5),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            if (_message.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _success
                      ? Colors.green.withValues(alpha: 0.1)
                      : Colors.orange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _success ? Colors.green : Colors.orange,
                  ),
                ),
                child: Text(
                  _message,
                  style: TextStyle(
                    color: _success
                        ? Colors.green.shade700
                        : Colors.orange.shade700,
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isLoading ? null : _initializeQuestionnaires,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00BFA5),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      'Initialize Questionnaires',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.blue, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Only run this once! It will skip if already initialized.',
                      style: TextStyle(fontSize: 12, color: Colors.blue),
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
}
