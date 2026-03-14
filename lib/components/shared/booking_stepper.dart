// Shared booking progress stepper: used by TherapistDetailScreen,
// PaymentScreen and BookingConfirmationScreen.

import 'package:flutter/material.dart';

class BookingStepper extends StatelessWidget {
  /// 1 = Select Slot, 2 = Payment, 3 = Confirmed
  final int currentStep;

  const BookingStepper({super.key, required this.currentStep});

  static const Color _navy = Color(0xFF0E365E);
  static const Color _teal = Color(0xFF00BFA5);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
      child: Row(
        children: [
          _stepNode(1, 'Select Slot'),
          _stepLine(currentStep > 1),
          _stepNode(2, 'Payment'),
          _stepLine(currentStep > 2),
          _stepNode(3, 'Confirmed'),
        ],
      ),
    );
  }

  Widget _stepNode(int step, String label) {
    final done = currentStep > step;
    final active = currentStep == step;
    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done
                ? _teal
                : active
                ? _navy
                : Colors.grey.shade200,
          ),
          child: Center(
            child: done
                ? const Icon(Icons.check_rounded, color: Colors.white, size: 16)
                : Text(
                    '$step',
                    style: TextStyle(
                      color: active ? Colors.white : Colors.grey,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: active ? _navy : Colors.grey,
            fontWeight: active ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _stepLine(bool filled) {
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(bottom: 18, left: 4, right: 4),
        color: filled ? _teal : Colors.grey.shade200,
      ),
    );
  }
}
