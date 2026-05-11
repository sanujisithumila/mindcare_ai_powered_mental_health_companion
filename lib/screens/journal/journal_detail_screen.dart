import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mindcare_ai_powered_mental_health_companion/l10n/app_localizations.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/journal_service.dart';

// ============================================================================
// JournalDetailScreen – View, edit, and reflect on a single journal entry
// ============================================================================
class JournalDetailScreen extends StatefulWidget {
  final JournalModel journal;

  const JournalDetailScreen({super.key, required this.journal});

  @override
  State<JournalDetailScreen> createState() => _JournalDetailScreenState();
}

class _JournalDetailScreenState extends State<JournalDetailScreen> {
  final JournalService _service = JournalService();
  late JournalModel _journal;

  static const Color _teal = Color(0xFF26A69A);
  static const Color _tealDark = Color(0xFF00796B);

  @override
  void initState() {
    super.initState();
    _journal = widget.journal;
  }

  String _t(String en, String si, String ta) {
    final code = Localizations.localeOf(context).languageCode;
    if (code == 'si') return si;
    if (code == 'ta') return ta;
    return en;
  }

  String _moodEmoji(int mood) {
    const emojis = ['', '😢', '😞', '😐', '🙂', '😄'];
    return mood > 0 && mood < emojis.length ? emojis[mood] : '😐';
  }

  String _moodLabel(int mood) {
    const labels = ['', 'Very Low', 'Low', 'Neutral', 'Good', 'Excellent'];
    return mood > 0 && mood < labels.length ? labels[mood] : 'Neutral';
  }

  Color _moodColor(int mood) {
    switch (mood) {
      case 1:
      case 2:
        return Colors.red.shade300;
      case 3:
        return Colors.orange.shade300;
      case 4:
        return Colors.lightGreen.shade400;
      case 5:
        return Colors.green.shade500;
      default:
        return Colors.grey.shade400;
    }
  }

  Future<void> _toggleFavorite() async {
    await _service.toggleFavorite(_journal.id!, !_journal.isFavorite);
    setState(() {
      _journal = _journal.copyWith(isFavorite: !_journal.isFavorite);
    });
  }

  Future<void> _deleteEntry() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(_t('Delete Entry', 'සටහන මකන්න', 'பதிவை நீக்கு')),
        content: Text(
          _t(
            'This entry will be permanently deleted. Continue?',
            'මෙම සටහන ස්ථිරව මැකේ. ඉදිරියට යන්නද?',
            'இந்த பதிவு நிரந்தரமாக நீக்கப்படும். தொடரவா?',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              _t('Delete', 'මකන්න', 'நீக்கு'),
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _service.deleteJournalEntry(_journal.id!);
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final emotion = _journal.emotionProfile;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F9F9),
      body: CustomScrollView(
        slivers: [
          // ---- Hero app bar ----
          SliverAppBar(
            expandedHeight: 160,
            pinned: true,
            backgroundColor: _tealDark,
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                icon: Icon(
                  _journal.isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: _journal.isFavorite
                      ? Colors.pink.shade200
                      : Colors.white,
                ),
                onPressed: _toggleFavorite,
              ),
              PopupMenuButton<String>(
                onSelected: (v) {
                  if (v == 'delete') _deleteEntry();
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_rounded, color: Colors.red, size: 18),
                        SizedBox(width: 8),
                        Text('Delete', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF0E365E), Color(0xFF00BFA5)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 80, 20, 20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            _moodEmoji(_journal.mood),
                            style: const TextStyle(fontSize: 28),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _journal.title.isEmpty
                                  ? _t(
                                      'Untitled Entry',
                                      'ශීර්ෂය නැති සටහන',
                                      'தலைப்பில்லா பதிவு',
                                    )
                                  : _journal.title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        DateFormat(
                          'EEEE, MMMM d, y  •  h:mm a',
                          Localizations.localeOf(context).toLanguageTag(),
                        ).format(_journal.createdAt),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ---- Content ----
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Mood + emotion summary row
                  Row(
                    children: [
                      _summaryChip(
                        icon: Icons.mood_rounded,
                        label:
                            '${_moodEmoji(_journal.mood)} ${_moodLabel(_journal.mood)}',
                        color: _moodColor(_journal.mood),
                      ),
                      if (emotion != null) ...[
                        const SizedBox(width: 8),
                        _summaryChip(
                          icon: Icons.psychology_rounded,
                          label:
                              '${emotion.dominantEmoji} ${emotion.dominantEmotion}',
                          color: Colors.teal,
                        ),
                      ],
                    ],
                  ),

                  // Tags
                  if (_journal.tags.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: _journal.tags
                          .map(
                            (t) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '#$t',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.blue.shade700,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],

                  // AI emotion insight
                  if (emotion != null && emotion.insight.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.teal.shade50, Colors.blue.shade50],
                        ),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Colors.teal.shade100,
                          width: 1.2,
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.auto_awesome,
                            color: _teal,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _t('AI Insight', 'AI අවබෝධය', 'AI பார்வை'),
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                    color: _tealDark,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  emotion.insight,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF37474F),
                                    height: 1.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // Detected keywords
                  if (emotion != null &&
                      emotion.detectedKeywords.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Text(
                      _t(
                        'DETECTED FEELINGS',
                        'හඳුනාගත් හැඟීම්',
                        'கண்டறியப்பட்ட உணர்வுகள்',
                      ),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.grey,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: emotion.detectedKeywords
                          .take(10)
                          .map(
                            (kw) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.orange.shade50,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: Colors.orange.shade200,
                                ),
                              ),
                              child: Text(
                                kw,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.orange.shade800,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],

                  const SizedBox(height: 40),

                  // Talk to chatbot CTA
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Text('🤖', style: TextStyle(fontSize: 16)),
                      label: Text(
                        _t(
                          'Discuss with MindCare AI',
                          'MindCare AI සමඟ සාකච්ඡා කරන්න',
                          'MindCare AI உடன் பேசவும்',
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _tealDark,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () => Navigator.pushNamed(context, '/chatbot'),
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryChip({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
