import 'package:flutter/material.dart';

class AchievementsCard extends StatelessWidget {
  final Color calmPurple;
  final Color accentGreen;

  const AchievementsCard({
    super.key,
    required this.calmPurple,
    required this.accentGreen,
  });

  @override
  Widget build(BuildContext context) {
    final badges = [
      {"icon": Icons.emoji_events, "title": "Consistency Star"},
      {"icon": Icons.self_improvement, "title": "Mindful Hero"},
      {"icon": Icons.favorite, "title": "Kindness Keeper"},
    ];

    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Badges & Achievements",
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: calmPurple,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 25,
              runSpacing: 20,
              children: badges.map((b) {
                return Container(
                  width: 95,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        calmPurple.withOpacity(0.1),
                        accentGreen.withOpacity(0.1),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: calmPurple.withOpacity(0.1),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: calmPurple.withOpacity(0.15),
                        child: Icon(
                          b["icon"] as IconData,
                          color: accentGreen,
                          size: 30,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        b["title"] as String,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
