import 'package:flutter/material.dart';
import 'package:mindcare_ai_powered_mental_health_companion/l10n/app_localizations.dart';

class QuickWellnessCards extends StatelessWidget {
  const QuickWellnessCards({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    final wellnessOptions = [
      _WellnessOption(
        icon: Icons.air_rounded,
        label: localizations.breathing,
        iconColor: const Color(0xFF26A69A), // softTeal
        bgColor: const Color(0xFFE8F5F3),
        route: null,
      ),
      _WellnessOption(
        icon: Icons.self_improvement_rounded,
        label: localizations.meditation,
        iconColor: const Color(0xFF4A90E2), // lightBlue
        bgColor: const Color(0xFFEBF3FD),
        route: null,
      ),
      _WellnessOption(
        icon: Icons.favorite_rounded,
        label: localizations.affirmations,
        iconColor: const Color(0xFFE57373), // calm red-pink
        bgColor: const Color(0xFFFFEEEE),
        route: null,
      ),
      _WellnessOption(
        icon: Icons.refresh_rounded,
        label: localizations.quickReset,
        iconColor: const Color(0xFFF4A261), // amber
        bgColor: const Color(0xFFFFF4EC),
        route: null,
      ),
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: wellnessOptions.map((option) {
        return Expanded(
          child: GestureDetector(
            onTap: option.route != null
                ? () => Navigator.pushNamed(context, option.route!)
                : null,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: option.iconColor.withValues(alpha: 0.10),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: option.bgColor,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(option.icon, size: 26, color: option.iconColor),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    option.label,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: option.iconColor,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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

class _WellnessOption {
  final IconData icon;
  final String label;
  final Color iconColor;
  final Color bgColor;
  final String? route;

  const _WellnessOption({
    required this.icon,
    required this.label,
    required this.iconColor,
    required this.bgColor,
    this.route,
  });
}
