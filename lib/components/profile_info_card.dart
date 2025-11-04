import 'package:flutter/material.dart';

class ProfileInfoCard extends StatelessWidget {
  final Color calmPurple;
  final Color accentGreen;

  const ProfileInfoCard({
    super.key,
    required this.calmPurple,
    required this.accentGreen,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shadowColor: Colors.grey.withOpacity(0.3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Profile Info",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: calmPurple,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 15),
            _infoRowWithEdit("Full Name", "Sarah Johnson"),
            const SizedBox(height: 12),
            _infoRowWithEdit("Email Address", "sarah.johnson@email.com"),
            const Divider(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _statBox("12", "Total Sessions"),
                _statBox("7", "Day Streak"),
                _statBox("4.0", "Avg Mood"),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRowWithEdit(String title, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
              const SizedBox(height: 4),
              Text(value, style: const TextStyle(color: Colors.grey)),
            ],
          ),
        ),
        IconButton(
          onPressed: () {},
          icon: Icon(Icons.edit, color: accentGreen, size: 20),
        ),
      ],
    );
  }

  Widget _statBox(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: calmPurple,
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
      ],
    );
  }
}
