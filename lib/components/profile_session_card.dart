import 'package:flutter/material.dart';

class SessionsCard extends StatelessWidget {
  final Color calmPurple;
  final Color accentGreen;
  final Color primaryBlue;

  const SessionsCard({
    super.key,
    required this.calmPurple,
    required this.accentGreen,
    required this.primaryBlue,
  });

  @override
  Widget build(BuildContext context) {
    final sessions = [
      {
        "name": "Dr. Emily Rodriguez",
        "type": "Individual Therapy",
        "date": "Jan 18 at 2:00 PM",
        "status": "Upcoming",
      },
      {
        "name": "Dr. Michael Chen",
        "type": "Stress Management",
        "date": "Jan 15 at 10:00 AM",
        "status": "Completed",
      },
      {
        "name": "Dr. Sarah Johnson",
        "type": "Anxiety Support",
        "date": "Jan 22 at 3:00 PM",
        "status": "Upcoming",
      },
    ];

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _sectionHeader("Booked Sessions", "Book New"),
            const SizedBox(height: 10),
            Column(
              children: sessions.map((session) {
                final isUpcoming = session["status"] == "Upcoming";
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        session["name"]!,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: primaryBlue,
                        ),
                      ),
                      Text(
                        session["type"]!,
                        style: const TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            session["date"]!,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.grey,
                            ),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isUpcoming
                                  ? accentGreen
                                  : Colors.grey.shade400,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () {},
                            child: Text(
                              isUpcoming ? "Join Meet" : "Completed",
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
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
