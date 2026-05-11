import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mindcare_ai_powered_mental_health_companion/l10n/app_localizations.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/journal_service.dart';
import 'journal_detail_screen.dart';
import 'write_journal_screen.dart';

// ============================================================================
// JournalListScreen – Browse, search, and filter all past journal entries
// ============================================================================
class JournalListScreen extends StatefulWidget {
  const JournalListScreen({super.key});

  @override
  State<JournalListScreen> createState() => _JournalListScreenState();
}

class _JournalListScreenState extends State<JournalListScreen>
    with SingleTickerProviderStateMixin {
  final JournalService _service = JournalService();
  final TextEditingController _searchCtrl = TextEditingController();

  List<JournalModel> _allJournals = [];
  List<JournalModel> _filtered = [];
  bool _isLoading = true;
  bool _showSearch = false;

  late TabController _tabController;

  // Filter state
  int? _selectedMood; // 1-5 or null for all
  String _searchQuery = '';

  static const Color _teal = Color(0xFF26A69A);
  static const Color _tealDark = Color(0xFF00796B);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() => _applyFilters());
    _loadJournals();
    _searchCtrl.addListener(() {
      _searchQuery = _searchCtrl.text;
      _applyFilters();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadJournals() async {
    setState(() => _isLoading = true);
    try {
      final journals = await _service.getAllJournals();
      _allJournals = journals;
      _applyFilters();
    } catch (e) {
      debugPrint('Journal load error: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _applyFilters() {
    List<JournalModel> result = [..._allJournals];

    // Tab: 0=All, 1=Favorites, 2=Recent (last 7 days)
    if (_tabController.index == 1) {
      result = result.where((j) => j.isFavorite).toList();
    } else if (_tabController.index == 2) {
      final cutoff = DateTime.now().subtract(const Duration(days: 7));
      result = result.where((j) => j.createdAt.isAfter(cutoff)).toList();
    }

    // Mood filter
    if (_selectedMood != null) {
      result = result.where((j) => j.mood == _selectedMood).toList();
    }

    // Search
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      result = result
          .where(
            (j) =>
                j.title.toLowerCase().contains(q) ||
                j.tags.any((t) => t.toLowerCase().contains(q)),
          )
          .toList();
    }

    if (mounted) setState(() => _filtered = result);
  }

  String _moodEmoji(int mood) {
    const emojis = ['', '😢', '😞', '😐', '🙂', '😄'];
    return mood > 0 && mood < emojis.length ? emojis[mood] : '😐';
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

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F9F9),
      appBar: AppBar(
        backgroundColor: _tealDark,
        foregroundColor: Colors.white,
        elevation: 0,
        title: _showSearch
            ? TextField(
                controller: _searchCtrl,
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: l.searchEntriesHint,
                  hintStyle: TextStyle(color: Colors.white60),
                  border: InputBorder.none,
                ),
              )
            : Text(
                l.myJournalTitle,
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
        actions: [
          IconButton(
            icon: Icon(_showSearch ? Icons.close : Icons.search_rounded),
            onPressed: () {
              setState(() {
                _showSearch = !_showSearch;
                if (!_showSearch) {
                  _searchCtrl.clear();
                  _searchQuery = '';
                  _applyFilters();
                }
              });
            },
          ),
          PopupMenuButton<int?>(
            icon: Stack(
              children: [
                const Icon(Icons.tune_rounded),
                if (_selectedMood != null)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.orange,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            tooltip: l.filterByMood,
            onSelected: (val) {
              setState(() => _selectedMood = val);
              _applyFilters();
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: null, child: Text(l.allMoodsLabel)),
              for (int i = 5; i >= 1; i--)
                PopupMenuItem(
                  value: i,
                  child: Text('${_moodEmoji(i)} ${l.moodLabel} $i'),
                ),
            ],
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          tabs: [
            Tab(text: l.all),
            Tab(text: l.favouritesLabel),
            Tab(text: l.thisWeek),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: _teal))
          : _filtered.isEmpty
          ? _buildEmpty()
          : RefreshIndicator(
              onRefresh: _loadJournals,
              color: _teal,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _filtered.length,
                itemBuilder: (ctx, i) => _buildJournalCard(_filtered[i]),
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: _tealDark,
        icon: const Icon(Icons.edit_rounded, color: Colors.white),
        label: Text(
          l.newEntryLabel,
          style: const TextStyle(color: Colors.white),
        ),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const WriteJournalScreen()),
          );
          _loadJournals();
        },
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.auto_stories_rounded,
            size: 72,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context)!.noEntriesFound,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context)!.startWritingJourneyPrompt,
            style: TextStyle(color: Colors.grey.shade400, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildJournalCard(JournalModel journal) {
    final emotion = journal.emotionProfile;
    return GestureDetector(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => JournalDetailScreen(journal: journal),
          ),
        );
        _loadJournals();
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Colour top bar
            Container(
              height: 4,
              decoration: BoxDecoration(
                color: _moodColor(journal.mood),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(18),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _moodEmoji(journal.mood),
                        style: const TextStyle(fontSize: 22),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              journal.title.isEmpty
                                  ? AppLocalizations.of(context)!.untitledEntry
                                  : journal.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              DateFormat(
                                'EEE, MMM d  •  h:mm a',
                                Localizations.localeOf(context).toLanguageTag(),
                              ).format(journal.createdAt),
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          journal.isFavorite
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: journal.isFavorite
                              ? Colors.pink
                              : Colors.grey.shade400,
                          size: 20,
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () async {
                          await _service.toggleFavorite(
                            journal.id!,
                            !journal.isFavorite,
                          );
                          _loadJournals();
                        },
                      ),
                    ],
                  ),
                  if (emotion != null || journal.tags.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        if (emotion != null)
                          _chip(
                            '${emotion.dominantEmoji} ${emotion.dominantEmotion}',
                            Colors.teal.shade50,
                            Colors.teal.shade700,
                          ),

                        for (final tag in journal.tags.take(3))
                          _chip(
                            '#$tag',
                            Colors.blue.shade50,
                            Colors.blue.shade700,
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: fg),
      ),
    );
  }
}
