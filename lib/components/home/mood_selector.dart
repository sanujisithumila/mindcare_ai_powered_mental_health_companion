import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mindcare_ai_powered_mental_health_companion/l10n/app_localizations.dart';
import 'package:mindcare_ai_powered_mental_health_companion/providers/mood_provider.dart';
import '../tracking/weekly_trend_graph.dart';

class MoodSelector extends StatefulWidget {
  const MoodSelector({super.key});

  @override
  State<MoodSelector> createState() => _MoodSelectorState();
}

class _MoodSelectorState extends State<MoodSelector> {
  double _moodRating = 3.0;
  int? _selectedEmojiIndex = 2;
  bool _showConfirmation = false;
  bool _showWeeklyTrend = false;

  final List<String> emojis = ['😢', '😞', '😐', '🙂', '😄'];

  List<String> _getLabels(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return [
      localizations.veryLow,
      localizations.low,
      localizations.neutral,
      localizations.good,
      localizations.excellent,
    ];
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MoodProvider>().loadTodayMood();
    });
  }

  Future<void> _confirmMood() async {
    if (_selectedEmojiIndex == null) return;
    final labels = _getLabels(context);

    try {
      await context.read<MoodProvider>().saveMood(
        moodRating: _selectedEmojiIndex! + 1,
        moodLabel: labels[_selectedEmojiIndex!],
      );

      if (!mounted) return;
      setState(() => _showConfirmation = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.moodSaved),
          backgroundColor: const Color(0xFF009688),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${AppLocalizations.of(context)!.moodSaveError}: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final labels = _getLabels(context);

    return Consumer<MoodProvider>(
      builder: (context, moodProvider, child) {
        final todayMood = moodProvider.todayMood;
        final isMoodConfirmed = moodProvider.hasMoodToday;

        if (todayMood != null && _selectedEmojiIndex != todayMood.rating - 1) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() {
                _selectedEmojiIndex = todayMood.rating - 1;
                _moodRating = todayMood.rating.toDouble();
              });
            }
          });
        }

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          decoration: BoxDecoration(
            color: const Color(0xFFF0FDFC),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: const Color(0xFF00BFA5).withValues(alpha: 0.30),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF00BFA5).withValues(alpha: 0.08),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                localizations.rateYourMoodToday,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1C1E),
                ),
              ),
              const SizedBox(height: 4),
              isMoodConfirmed && _selectedEmojiIndex != null
                  ? Text(
                      '${localizations.today}: ${emojis[_selectedEmojiIndex!]} ${labels[_selectedEmojiIndex!]}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF009688),
                      ),
                    )
                  : Text(
                      localizations.tapEmojiToSetMood,
                      style: const TextStyle(
                        fontSize: 15,
                        color: Colors.blueGrey,
                      ),
                    ),
              const SizedBox(height: 20),
              _buildEmojiRow(isMoodConfirmed, labels),
              const SizedBox(height: 25),
              if (!isMoodConfirmed && _showConfirmation)
                _buildConfirmationBanner(moodProvider.isLoading, labels),
              if (isMoodConfirmed) _buildNextCheckInBanner(),
              if (!isMoodConfirmed) ...[
                const SizedBox(height: 25),
                _buildSliderLabels(),
                _buildSlider(),
                _buildScaleNumbers(),
              ],
              if (isMoodConfirmed) ...[
                const SizedBox(height: 16),
                _buildViewTrendButton(),
                if (_showWeeklyTrend) ...[
                  const SizedBox(height: 16),
                  const WeeklyTrendGraph(),
                ],
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmojiRow(bool isMoodConfirmed, List<String> labels) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(5, (index) {
        final isSelected = _selectedEmojiIndex == index;
        return Expanded(
          child: GestureDetector(
            onTap: isMoodConfirmed
                ? null
                : () => setState(() {
                    _selectedEmojiIndex = index;
                    _moodRating = (index + 1).toDouble();
                    _showConfirmation = true;
                  }),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Column(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0x1A009688)
                          : Colors.transparent,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF009688)
                            : Colors.transparent,
                        width: 1.5,
                      ),
                    ),
                    child: Center(
                      child: Opacity(
                        opacity: isMoodConfirmed
                            ? (isSelected ? 1.0 : 0.25)
                            : 1.0,
                        child: Text(
                          emojis[index],
                          style: const TextStyle(fontSize: 28),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    labels[index],
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: isSelected
                          ? const Color(0xFF009688)
                          : Colors.blueGrey,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildConfirmationBanner(bool isLoading, List<String> labels) {
    final localizations = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F9F8),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: '${localizations.confirm}: ',
                    style: const TextStyle(
                      color: Color(0xFF00796B),
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                    ),
                  ),
                  TextSpan(
                    text:
                        '${emojis[_selectedEmojiIndex!]} ${labels[_selectedEmojiIndex!]}?',
                    style: const TextStyle(
                      color: Color(0xFF00796B),
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isLoading)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else ...[
            GestureDetector(
              onTap: () => setState(() => _showConfirmation = false),
              child: const Icon(Icons.close, size: 18, color: Colors.blueGrey),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _confirmMood,
              child: const CircleAvatar(
                radius: 12,
                backgroundColor: Color(0xFF009688),
                child: Icon(Icons.check, size: 14, color: Colors.white),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNextCheckInBanner() {
    final localizations = AppLocalizations.of(context)!;
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/write_journal'),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF4A90E2), Color(0xFF26A69A)],
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.menu_book_rounded,
                color: Color(0xFF26A69A),
                size: 24,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    localizations.nextCheckIn,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    localizations.completeToChatMindCare,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.95),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward,
              color: Colors.white.withValues(alpha: 0.9),
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSliderLabels() {
    final localizations = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            localizations.low,
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
          Text(
            localizations.medium,
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
          Text(
            localizations.high,
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildSlider() {
    return Slider(
      value: _moodRating,
      min: 1,
      max: 5,
      divisions: 4,
      activeColor: const Color(0xFF00BFA5),
      inactiveColor: const Color(0xFF0E365E),
      onChanged: (val) => setState(() {
        _moodRating = val;
        _selectedEmojiIndex = val.toInt() - 1;
        _showConfirmation = true;
      }),
    );
  }

  Widget _buildScaleNumbers() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(
          5,
          (index) => Text(
            '${index + 1}',
            style: TextStyle(
              fontSize: 12,
              fontWeight: _selectedEmojiIndex == index
                  ? FontWeight.bold
                  : FontWeight.normal,
              color: _selectedEmojiIndex == index
                  ? const Color(0xFF009688)
                  : Colors.grey,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildViewTrendButton() {
    final localizations = AppLocalizations.of(context)!;
    return GestureDetector(
      onTap: () => setState(() => _showWeeklyTrend = !_showWeeklyTrend),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.show_chart, color: Color(0xFF00BFA5), size: 18),
          const SizedBox(width: 6),
          Text(
            _showWeeklyTrend
                ? localizations.hideWeeklyTrend
                : localizations.viewWeeklyTrend,
            style: const TextStyle(
              color: Color(0xFF00BFA5),
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          const SizedBox(width: 4),
          Icon(
            _showWeeklyTrend
                ? Icons.keyboard_arrow_up
                : Icons.keyboard_arrow_down,
            color: const Color(0xFF00BFA5),
            size: 18,
          ),
        ],
      ),
    );
  }
}
