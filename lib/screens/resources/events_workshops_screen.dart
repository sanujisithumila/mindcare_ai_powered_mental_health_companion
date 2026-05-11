import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class EventsWorkshopsScreen extends StatelessWidget {
  const EventsWorkshopsScreen({super.key});

  static final _events = [
    _EventItem(
      title: 'Mindfulness for Busy Days',
      subtitle: 'Online workshop',
      location: 'Colombo + Online',
      startsAt: DateTime.now().add(const Duration(days: 3, hours: 18)),
    ),
    _EventItem(
      title: 'Stress Reset Group Session',
      subtitle: 'In-person event',
      location: 'Kandy Wellness Center',
      startsAt: DateTime.now().add(const Duration(days: 4, hours: 10)),
    ),
    _EventItem(
      title: 'Breathing and Sleep Masterclass',
      subtitle: 'Online workshop',
      location: 'Online',
      startsAt: DateTime.now().add(const Duration(days: 6, hours: 20)),
    ),
  ];

  String _t(BuildContext context, String en, String si, String ta) {
    final code = Localizations.localeOf(context).languageCode;
    if (code == 'si') return si;
    if (code == 'ta') return ta;
    return en;
  }

  String _localizedTitle(BuildContext context, String title) {
    switch (title) {
      case 'Mindfulness for Busy Days':
        return _t(
          context,
          title,
          'කාර්යබහුල දවස් සඳහා සිහිය පුහුණුව',
          'பிஸியான நாட்களுக்கு மனக்குவிப்பு',
        );
      case 'Stress Reset Group Session':
        return _t(
          context,
          title,
          'ආතතිය නිවාරණ කණ්ඩායම් සැසිය',
          'மனஅழுத்தம் குறைக்கும் குழு அமர்வு',
        );
      case 'Breathing and Sleep Masterclass':
        return _t(
          context,
          title,
          'ශ්වසනය සහ නින්ද මාස්ටර් පන්තිය',
          'மூச்சுப்பயிற்சி மற்றும் தூக்க மேம்பாட்டு வகுப்பு',
        );
      default:
        return title;
    }
  }

  String _localizedLocation(BuildContext context, String location) {
    switch (location) {
      case 'Colombo + Online':
        return _t(context, location, 'කොළඹ + ඔන්ලයින්', 'கொழும்பு + ஆன்லைன்');
      case 'Kandy Wellness Center':
        return _t(
          context,
          location,
          'මහනුවර සුභසාධන මධ්‍යස්ථානය',
          'கண்டி நலவாழ்வு மையம்',
        );
      case 'Online':
        return _t(context, location, 'ඔන්ලයින්', 'ஆன்லைன்');
      default:
        return location;
    }
  }

  String _localizedMode(BuildContext context, String subtitle) {
    switch (subtitle) {
      case 'Online workshop':
        return _t(
          context,
          subtitle,
          'ඔන්ලයින් වැඩමුළුව',
          'ஆன்லைன் பணிப்பயிற்சி',
        );
      case 'In-person event':
        return _t(context, subtitle, 'මුහුණට මුහුණ සිදුවීම', 'நேரடி நிகழ்வு');
      default:
        return subtitle;
    }
  }

  Future<void> _addToCalendar(BuildContext context, _EventItem event) async {
    final start = event.startsAt.toUtc();
    final end = start.add(const Duration(hours: 1));
    final fmt = DateFormat("yyyyMMdd'T'HHmmss'Z'");
    final url = Uri.parse(
      'https://calendar.google.com/calendar/render?action=TEMPLATE'
      '&text=${Uri.encodeComponent(event.title)}'
      '&details=${Uri.encodeComponent(event.subtitle)}'
      '&location=${Uri.encodeComponent(event.location)}'
      '&dates=${fmt.format(start)}/${fmt.format(end)}',
    );

    final ok = await launchUrl(url, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _t(
              context,
              'Could not open calendar.',
              'දිනදර්ශනය විවෘත කළ නොහැක.',
              'காலண்டரைத் திறக்க முடியவில்லை.',
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFCF5),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: const Color(0xFF0E365E),
        title: Text(
          _t(
            context,
            'Events & Workshops',
            'සිදුවීම් සහ වැඩමුළු',
            'நிகழ்வுகள் மற்றும் பணிப்பயிற்சிகள்',
          ),
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: _events.length,
        itemBuilder: (context, index) {
          final event = _events[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFD9E6EE)),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0E365E).withValues(alpha: 0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0E365E), Color(0xFF00BFA5)],
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.event_note_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _localizedTitle(context, event.title),
                        style: const TextStyle(
                          color: Color(0xFF0E365E),
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${_localizedMode(context, event.subtitle)} · ${DateFormat('EEE h:mm a').format(event.startsAt)}',
                        style: const TextStyle(
                          color: Color(0xFF607D8B),
                          fontSize: 12.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _localizedLocation(context, event.location),
                        style: const TextStyle(
                          color: Color(0xFF00BFA5),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: OutlinedButton.icon(
                          onPressed: () => _addToCalendar(context, event),
                          icon: const Icon(
                            Icons.calendar_month_rounded,
                            size: 16,
                          ),
                          label: Text(
                            _t(
                              context,
                              'Add to Calendar',
                              'දිනදර්ශනයට එක් කරන්න',
                              'காலண்டரில் சேர்',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _EventItem {
  final String title;
  final String subtitle;
  final String location;
  final DateTime startsAt;

  const _EventItem({
    required this.title,
    required this.subtitle,
    required this.location,
    required this.startsAt,
  });
}
