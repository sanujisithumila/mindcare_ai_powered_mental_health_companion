import 'package:flutter/material.dart';

class PasswordStrengthIndicator extends StatelessWidget {
  final String password;

  const PasswordStrengthIndicator({super.key, required this.password});

  @override
  Widget build(BuildContext context) {
    if (password.isEmpty) return const SizedBox.shrink();

    final hasMinLength = password.length >= 6;
    final hasMaxLength = password.length <= 20;
    final hasUppercase = password.contains(RegExp(r'[A-Z]'));
    final hasNumber = password.contains(RegExp(r'[0-9]'));

    final requirements = [
      _PasswordRequirement(text: 'At least 6 characters', isMet: hasMinLength),
      _PasswordRequirement(text: 'At most 20 characters', isMet: hasMaxLength),
      _PasswordRequirement(text: 'One uppercase letter', isMet: hasUppercase),
      _PasswordRequirement(text: 'One number', isMet: hasNumber),
    ];

    final metRequirements = requirements.where((r) => r.isMet).length;
    final strength = metRequirements / requirements.length;

    Color strengthColor;
    String strengthText;

    if (strength <= 0.25) {
      strengthColor = Colors.red;
      strengthText = 'Weak';
    } else if (strength <= 0.5) {
      strengthColor = Colors.orange;
      strengthText = 'Fair';
    } else if (strength <= 0.75) {
      strengthColor = Colors.yellow.shade700;
      strengthText = 'Good';
    } else {
      strengthColor = const Color(0xFF00BFA5);
      strengthText = 'Strong';
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Password Strength: ',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade700,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                strengthText,
                style: TextStyle(
                  fontSize: 13,
                  color: strengthColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: strength,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(strengthColor),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 12),
          ...requirements.map(
            (req) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Icon(
                    req.isMet
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    size: 16,
                    color: req.isMet
                        ? const Color(0xFF00BFA5)
                        : Colors.grey.shade400,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    req.text,
                    style: TextStyle(
                      fontSize: 12,
                      color: req.isMet
                          ? Colors.grey.shade700
                          : Colors.grey.shade500,
                      decoration: req.isMet ? TextDecoration.lineThrough : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PasswordRequirement {
  final String text;
  final bool isMet;

  _PasswordRequirement({required this.text, required this.isMet});
}
