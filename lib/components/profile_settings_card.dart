import 'package:flutter/material.dart';

class SettingsCard extends StatelessWidget {
  final Color calmPurple;
  final Color accentGreen;

  const SettingsCard({
    super.key,
    required this.calmPurple,
    required this.accentGreen,
  });

  @override
  Widget build(BuildContext context) {
    final settings = [
      {"title": "Account Settings", "icon": Icons.settings},
      {"title": "Change Password", "icon": Icons.lock},
      {"title": "Privacy Settings", "icon": Icons.privacy_tip},
      {"title": "Languages", "icon": Icons.language},
      {"title": "Support / Help Center", "icon": Icons.support_agent},
      {"title": "Feedback", "icon": Icons.feedback},
    ];

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ...settings.map(
              (Map<String, dynamic> item) => ListTile(
                leading: Icon(item["icon"], color: calmPurple),
                title: Text(
                  item["title"]!,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Colors.grey,
                ),
                onTap: () {},
              ),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text("Logout", style: TextStyle(color: Colors.red)),
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }
}
