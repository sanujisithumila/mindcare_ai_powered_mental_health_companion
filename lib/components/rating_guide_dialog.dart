import 'package:flutter/material.dart';
import 'package:mindcare_ai_powered_mental_health_companion/l10n/app_localizations.dart';

class RatingGuideDialog extends StatelessWidget {
  const RatingGuideDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        constraints: const BoxConstraints(maxHeight: 600),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      localizations.ratingGuide,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0E365E),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.grey),
                      onPressed: () => Navigator.pop(context),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                _buildSectionHeader(localizations.moodRatingScale),
                const SizedBox(height: 12),
                _buildMoodRatingItem(
                  '1',
                  '😢',
                  localizations.veryLow,
                  localizations.veryLowDesc,
                ),
                _buildMoodRatingItem(
                  '2',
                  '😞',
                  localizations.low,
                  localizations.lowDesc,
                ),
                _buildMoodRatingItem(
                  '3',
                  '😐',
                  localizations.neutral,
                  localizations.neutralDesc,
                ),
                _buildMoodRatingItem(
                  '4',
                  '🙂',
                  localizations.good,
                  localizations.goodDesc,
                ),
                _buildMoodRatingItem(
                  '5',
                  '😄',
                  localizations.excellent,
                  localizations.excellentDesc,
                ),

                const SizedBox(height: 24),
                const Divider(thickness: 1),
                const SizedBox(height: 16),

                _buildSectionHeader(localizations.dailyCheckInScale),
                const SizedBox(height: 12),

                _buildQuestionnaireSection(localizations.forStressQuestions, [
                  localizations.notStressedAtAll,
                  localizations.slightlyStressed,
                  localizations.moderatelyStressed,
                  localizations.veryStressed,
                  localizations.extremelyStressed,
                ]),

                const SizedBox(height: 16),

                _buildQuestionnaireSection(localizations.forAnxietyQuestions, [
                  localizations.notAnxiousAtAll,
                  localizations.slightlyAnxious,
                  localizations.moderatelyAnxious,
                  localizations.veryAnxious,
                  localizations.extremelyAnxious,
                ]),

                const SizedBox(height: 16),

                _buildQuestionnaireSection(
                  localizations.forLonelinessQuestions,
                  [
                    localizations.neverFeelLonely,
                    localizations.rarelyFeelLonely,
                    localizations.sometimesFeelLonely,
                    localizations.oftenFeelLonely,
                    localizations.alwaysFeelLonely,
                  ],
                ),

                const SizedBox(height: 24),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F9F8),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.lightbulb_outline,
                            color: Color(0xFF00BFA5),
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            localizations.quickTips,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Color(0xFF0E365E),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildTip(localizations.beHonestWithResponses),
                      _buildTip(localizations.noRightOrWrong),
                      _buildTip(localizations.thinkAboutToday),
                      _buildTip(localizations.helpPersonalizeSupport),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00BFA5),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      localizations.gotIt,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Color(0xFF0E365E),
      ),
    );
  }

  Widget _buildMoodRatingItem(
    String number,
    String emoji,
    String label,
    String description,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: const Color(0xFFF0F9F8),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFF00BFA5)),
            ),
            child: Center(
              child: Text(
                number,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF00BFA5),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
                Text(
                  description,
                  style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionnaireSection(String title, List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
            color: Color(0xFF0E365E),
          ),
        ),
        const SizedBox(height: 8),
        ...items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(left: 16, bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '• ',
                  style: TextStyle(fontSize: 16, color: Color(0xFF00BFA5)),
                ),
                Expanded(
                  child: Text(
                    item,
                    style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTip(String tip) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle, size: 16, color: Color(0xFF00BFA5)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              tip,
              style: TextStyle(fontSize: 13, color: Colors.grey[700]),
            ),
          ),
        ],
      ),
    );
  }
}
