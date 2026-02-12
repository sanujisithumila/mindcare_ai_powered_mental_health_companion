import 'package:flutter/material.dart';
import 'action_cards.dart';
import 'weekly_trend_graph.dart';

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
  bool _isMoodConfirmed = false;

  final List<String> emojis = ['😢', '😞', '😐', '🙂', '😄'];
  final List<String> labels = [
    'Very Low',
    'Low',
    'Neutral',
    'Good',
    'Excellent',
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Rate your overall mood today",
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A1C1E),
              ),
            ),
            const SizedBox(height: 4),

            _isMoodConfirmed
                ? Text(
                    "Today: ${emojis[_selectedEmojiIndex!]} ${labels[_selectedEmojiIndex!]}",
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF009688),
                    ),
                  )
                : const Text(
                    "Tap an emoji to set your mood",
                    style: TextStyle(fontSize: 15, color: Colors.blueGrey),
                  ),

            const SizedBox(height: 5),
            _buildEmojiRow(),
            const SizedBox(height: 25),

            if (!_isMoodConfirmed && _showConfirmation)
              _buildConfirmationBanner(),
            if (_isMoodConfirmed) _buildNextCheckInBanner(),

            /// ✅ SLIDER SECTION VANISHES AFTER CONFIRM
            if (!_isMoodConfirmed) ...[
              const SizedBox(height: 25),
              _buildSliderLabels(),
              _buildSlider(),
              _buildScaleNumbers(),
            ],

            const SizedBox(height: 20),
            _buildWeeklyTrendToggle(),
            if (_showWeeklyTrend) const WeeklyTrendGraph(),
          ],
        ),
      ),
    );
  }

  Widget _buildNextCheckInBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F9F8),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.assignment_turned_in, color: Color(0xFF009688)),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              "Next: Daily Check-In\nComplete it to chat with MindCare",
              style: TextStyle(fontSize: 14, color: Color(0xFF00796B)),
            ),
          ),
          GestureDetector(
            onTap: () {
              // Navigate directly to the Quick Daily Check-In section in ActionCards
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => ActionCards(
                    onStartQuestionnaire: () {
                      // Trigger the Quick Daily Check-In logic
                      setState(() {
                        // Logic to ensure the Quick Daily Check-In section is shown
                      });
                    },
                  ),
                ),
              );
            },
            child: const CircleAvatar(
              radius: 16,
              backgroundColor: Color(0xFF009688),
              child: Icon(Icons.arrow_forward, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmojiRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(5, (index) {
        bool isSelected = _selectedEmojiIndex == index;

        return GestureDetector(
          onTap: _isMoodConfirmed
              ? null
              : () => setState(() {
                  _selectedEmojiIndex = index;
                  _moodRating = (index + 1).toDouble();
                  _showConfirmation = true;
                }),
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                padding: EdgeInsets.fromLTRB(index == 0 ? 4 : 8, 8, 8, 8),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected
                      ? const Color(0x1A009688)
                      : Colors.transparent,
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF009688)
                        : Colors.transparent,
                    width: 1.5,
                  ),
                ),
                child: Opacity(
                  opacity: _isMoodConfirmed ? (isSelected ? 1.0 : 0.25) : 1.0,
                  child: Text(
                    emojis[index],
                    style: const TextStyle(fontSize: 30),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                labels[index],
                style: TextStyle(
                  fontSize: index <= 1 ? 12 : 13,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? const Color(0xFF009688) : Colors.blueGrey,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildConfirmationBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F9F8),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          RichText(
            text: TextSpan(
              children: [
                const TextSpan(
                  text: "Confirm: ",
                  style: TextStyle(
                    color: Color(0xFF00796B),
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                  ),
                ),
                TextSpan(
                  text:
                      "${emojis[_selectedEmojiIndex!]} ${labels[_selectedEmojiIndex!]}?",
                  style: const TextStyle(
                    color: Color(0xFF00796B),
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () => setState(() => _showConfirmation = false),
            child: const Icon(Icons.close, size: 18, color: Colors.blueGrey),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => setState(() {
              _showConfirmation = false;
              _isMoodConfirmed = true;
            }),
            child: const CircleAvatar(
              radius: 12,
              backgroundColor: Color(0xFF009688),
              child: Icon(Icons.check, size: 14, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliderLabels() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text("Low", style: TextStyle(color: Colors.grey, fontSize: 12)),
          Text("Medium", style: TextStyle(color: Colors.grey, fontSize: 12)),
          Text("High", style: TextStyle(color: Colors.grey, fontSize: 12)),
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
        children: List.generate(5, (i) {
          bool isCurrent = _moodRating.toInt() == (i + 1);
          return Text(
            "${i + 1}",
            style: TextStyle(
              fontSize: 14,
              fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
              color: isCurrent ? Colors.black87 : Colors.grey,
            ),
          );
        }),
      ),
    );
  }

  Widget _buildWeeklyTrendToggle() {
    return Center(
      child: GestureDetector(
        onTap: () => setState(() => _showWeeklyTrend = !_showWeeklyTrend),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.bar_chart, color: Color(0xFF009688), size: 18),
            const SizedBox(width: 4),
            const Text(
              "View Weekly Mood Trend",
              style: TextStyle(
                color: Color(0xFF009688),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            Icon(
              _showWeeklyTrend
                  ? Icons.keyboard_arrow_up
                  : Icons.keyboard_arrow_down,
              color: const Color(0xFF009688),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
