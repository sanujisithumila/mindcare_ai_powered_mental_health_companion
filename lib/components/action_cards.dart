import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mindcare_ai_powered_mental_health_companion/l10n/app_localizations.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/questionnaire_service.dart';
import 'questionnaire_dialog.dart';
import 'personalized_insight_card.dart';

class ActionCards extends StatefulWidget {
  final VoidCallback onStartQuestionnaire;

  const ActionCards({super.key, required this.onStartQuestionnaire});

  @override
  State<ActionCards> createState() => _ActionCardsState();
}

class _ActionCardsState extends State<ActionCards> {
  bool _isQuestionnaire = false;
  bool _isCompleted = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkStatus();
  }

  Future<void> _checkStatus() async {
    if (FirebaseAuth.instance.currentUser == null) {
      setState(() => _isLoading = false);
      return;
    }

    final completed = await QuestionnaireService().hasCompletedToday();
    if (mounted) {
      setState(() {
        _isCompleted = completed;
        _isLoading = false;
      });
    }
  }

  void _toggleQuestionnaire({bool show = true}) {
    setState(() => _isQuestionnaire = show);
  }

  void _onComplete() {
    setState(() {
      _isQuestionnaire = false;
      _isCompleted = true;
    });
  }

  void _onClose() {
    setState(() {
      _isQuestionnaire = false;
    });
  }

  void _onReview() {
    setState(() {
      _isQuestionnaire = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PersonalizedInsightCard(),
          const SizedBox(height: 16),

          _buildTalkToMindCareCard(localizations),
          const SizedBox(height: 20),

          _isQuestionnaire
              ? _buildCard(
                  child: QuestionnaireDialog(
                    onComplete: _onComplete,
                    onClose: _onClose,
                  ),
                )
              : _buildCard(child: _buildCheckInContent()),
        ],
      ),
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            height: 5,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF00BFA5),
                  Color(0xFF4DD0E1),
                  Color(0xFFFFA726),
                  Color(0xFFFFB74D),
                ],
              ),
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
          ),
          child,
        ],
      ),
    );
  }

  Widget _buildCheckInContent() {
    final localizations = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0F7FA),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.checklist,
                  color: Color(0xFF00BFA5),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                localizations.quickDailyCheckIn,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            localizations.todaysFocus,
            style: const TextStyle(fontSize: 13, color: Color(0xFF757575)),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: _buildStatusText()),
              _buildActionButton(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusText() {
    final localizations = AppLocalizations.of(context)!;

    if (_isLoading) {
      return Row(
        children: [
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Color(0xFF00BFA5),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            localizations.checking,
            style: const TextStyle(fontSize: 12, color: Color(0xFF757575)),
          ),
        ],
      );
    }

    if (_isCompleted) {
      return Row(
        children: [
          const Icon(Icons.check_circle, color: Color(0xFF00BFA5), size: 18),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              localizations.completedTodayCheckIn,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF00BFA5),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      );
    }

    return Row(
      children: [
        const Icon(Icons.access_time, size: 16, color: Color(0xFF757575)),
        const SizedBox(width: 4),
        Text(
          "17 ${localizations.questions}",
          style: const TextStyle(fontSize: 12, color: Color(0xFF757575)),
        ),
      ],
    );
  }

  Widget _buildActionButton() {
    final localizations = AppLocalizations.of(context)!;

    return ElevatedButton(
      onPressed: _isLoading
          ? null
          : _isCompleted
          ? _onReview
          : () => _toggleQuestionnaire(),
      style: ElevatedButton.styleFrom(
        backgroundColor: _isLoading
            ? Colors.grey[300]
            : const Color(0xFF00BFA5),
        foregroundColor: _isLoading ? Colors.grey[600] : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 0,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(_isCompleted ? localizations.review : localizations.start),
          const SizedBox(width: 5),
          const Icon(Icons.chevron_right, size: 18),
        ],
      ),
    );
  }

  Widget _buildTalkToMindCareCard(AppLocalizations localizations) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(context, '/chatbot');
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF00897B), Color(0xFF00695C)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF00897B).withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.chat_bubble_outline,
                color: Colors.white,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    localizations.talkToMindCare,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    localizations.aiCompanionReady,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward,
              color: Colors.white.withOpacity(0.9),
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}
