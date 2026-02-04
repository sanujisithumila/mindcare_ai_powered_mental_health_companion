import 'package:flutter/material.dart';

class QuestionCard extends StatelessWidget {
  final String question;
  final double? minValue;
  final double? maxValue;
  final bool isNumeric;
  final Function(dynamic) onChanged;

  const QuestionCard({
    super.key,
    required this.question,
    this.minValue,
    this.maxValue,
    this.isNumeric = false,
    required this.onChanged,
    required void Function() showRatingInfo,
    required Color cardColor,
    required Color borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              question,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            isNumeric
                ? TextFormField(
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: 'Enter hours (0–12)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                      ),
                    ),
                    onChanged: (val) {
                      final num? value = num.tryParse(val);
                      if (value != null) onChanged(value);
                    },
                  )
                : Slider(
                    value: (minValue ?? 1).toDouble(),
                    min: minValue ?? 1,
                    max: maxValue ?? 5,
                    divisions: ((maxValue ?? 5) - (minValue ?? 1)).toInt(),
                    label: ((minValue ?? 1)).toString(),
                    activeColor: Colors.teal,
                    onChanged: (val) => onChanged(val),
                  ),
          ],
        ),
      ),
    );
  }
}
