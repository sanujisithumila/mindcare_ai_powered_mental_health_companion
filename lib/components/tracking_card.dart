import 'package:flutter/material.dart';

class TrackingCard extends StatelessWidget {
  const TrackingCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE0F2F1),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "YOUR TRACKING",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF004D40),
                ),
              ),
              TextButton.icon(
                onPressed: () {},
                icon: const Icon(
                  Icons.settings,
                  size: 18,
                  color: Color(0xFF004D40),
                ),
                label: const Text(
                  "Customize",
                  style: TextStyle(fontSize: 14, color: Color(0xFF004D40)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            "No widgets active. Add some.",
            style: TextStyle(fontSize: 14, color: Color(0xFF757575)),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () {
              // Add functionality for adding widgets
            },
            child: const Text(
              "Add some",
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF00796B),
                fontWeight: FontWeight.bold,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
