import 'package:flutter/material.dart';

class MoodHistoryCard extends StatelessWidget {
  final Color calmPurple;
  final Color accentGreen;

  const MoodHistoryCard({
    super.key,
    required this.calmPurple,
    required this.accentGreen,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _sectionHeader("Mood History", "View Details"),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(7, (index) {
                return Column(
                  children: [
                    Container(
                      height: (index % 2 == 0) ? 60 : 40,
                      width: 10,
                      decoration: BoxDecoration(
                        color: index == 2
                            ? accentGreen.withOpacity(0.7)
                            : calmPurple.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Jan ${8 + index}",
                      style: const TextStyle(fontSize: 11),
                    ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(String title, String actionText) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(fontWeight: FontWeight.w600, color: calmPurple),
        ),
        Text(actionText, style: TextStyle(color: accentGreen, fontSize: 13)),
      ],
    );
  }
}
