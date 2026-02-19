import 'package:flutter/material.dart';
import 'package:mindcare_ai_powered_mental_health_companion/l10n/app_localizations.dart';

class QuickWellnessCards extends StatelessWidget {
  const QuickWellnessCards({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    final wellnessOptions = [
      {
        'icon': Icons.air,
        'label': localizations.breathing,
        'color': const Color(0xFFB2DFDB),
      },
      {
        'icon': Icons.self_improvement,
        'label': localizations.meditation,
        'color': const Color(0xFFBBDEFB),
      },
      {
        'icon': Icons.favorite_border,
        'label': localizations.affirmations,
        'color': const Color(0xFFFFCDD2),
      },
      {
        'icon': Icons.refresh,
        'label': localizations.quickReset,
        'color': const Color(0xFFFFF9C4),
      },
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: wellnessOptions.map((option) {
        return Expanded(
          child: GestureDetector(
            onTap: () {},
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: option['color'] as Color,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    option['icon'] as IconData,
                    size: 28,
                    color: Colors.black54,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    option['label'] as String,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
