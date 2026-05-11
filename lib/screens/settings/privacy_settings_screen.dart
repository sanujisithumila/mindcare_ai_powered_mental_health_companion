import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mindcare_ai_powered_mental_health_companion/l10n/app_localizations.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class PrivacySettingsScreen extends StatefulWidget {
  const PrivacySettingsScreen({super.key});

  @override
  State<PrivacySettingsScreen> createState() => _PrivacySettingsScreenState();
}

class _PrivacySettingsScreenState extends State<PrivacySettingsScreen> {
  static const _navy = Color(0xFF0E365E);
  static const _teal = Color(0xFF26A69A);
  static const _amber = Color(0xFFF4A261);
  static const _bg = Color(0xFFF8FAFF);

  bool _analyticsEnabled = true;
  bool _crashReports = true;
  bool _personalisedAi = true;
  bool _dataSharing = false;
  bool _loading = true;
  bool _exporting = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  String _t(BuildContext context, String en, String si, String ta) {
    final code = Localizations.localeOf(context).languageCode;
    if (code == 'si') return si;
    if (code == 'ta') return ta;
    return en;
  }

  Future<void> _loadSettings() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      setState(() => _loading = false);
      return;
    }
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();
      final p = doc.data()?['privacySettings'] as Map<String, dynamic>? ?? {};
      if (mounted) {
        setState(() {
          _analyticsEnabled = p['analyticsEnabled'] as bool? ?? true;
          _crashReports = p['crashReports'] as bool? ?? true;
          _personalisedAi = p['personalisedAi'] as bool? ?? true;
          _dataSharing = p['dataSharing'] as bool? ?? false;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _saveSettings() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'privacySettings': {
          'analyticsEnabled': _analyticsEnabled,
          'crashReports': _crashReports,
          'personalisedAi': _personalisedAi,
          'dataSharing': _dataSharing,
        },
      }, SetOptions(merge: true));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _t(
              context,
              'Privacy settings saved',
              'පෞද්ගලිකත්ව සැකසුම් සුරකිණි',
              'தனியுரிமை அமைப்புகள் சேமிக்கப்பட்டது',
            ),
          ),
          backgroundColor: _teal,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (_) {}
  }

  void _setAndPersist(VoidCallback mutate) {
    setState(mutate);
  }

  Future<void> _downloadMyData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    setState(() => _exporting = true);
    try {
      final db = FirebaseFirestore.instance;
      final uid = user.uid;

      final userDoc = await db.collection('users').doc(uid).get();
      final bookingsFuture = db
          .collection('bookings')
          .where('userId', isEqualTo: uid)
          .get();
      final notesFuture = db
          .collection('session_notes')
          .where('userId', isEqualTo: uid)
          .get();
      final feedbackFuture = db
          .collection('feedback')
          .where('userId', isEqualTo: uid)
          .get();

      final bookings = await bookingsFuture;
      final notes = await notesFuture;
      final feedback = await feedbackFuture;

      int tsValue(Map<String, dynamic> data) {
        final v = data['createdAt'] ?? data['updatedAt'] ?? data['timestamp'];
        if (v is Timestamp) return v.millisecondsSinceEpoch;
        if (v is DateTime) return v.millisecondsSinceEpoch;
        return 0;
      }

      final bookingsDocs = [...bookings.docs]
        ..sort((a, b) => tsValue(b.data()).compareTo(tsValue(a.data())));
      final notesDocs = [...notes.docs]
        ..sort((a, b) => tsValue(b.data()).compareTo(tsValue(a.data())));
      final feedbackDocs = [...feedback.docs]
        ..sort((a, b) => tsValue(b.data()).compareTo(tsValue(a.data())));

      String fmtDate(dynamic value) {
        if (value is Timestamp) {
          return DateFormat('yyyy-MM-dd HH:mm').format(value.toDate());
        }
        if (value is DateTime) {
          return DateFormat('yyyy-MM-dd HH:mm').format(value);
        }
        return '-';
      }

      String fmtBool(dynamic value) {
        if (value is bool) return value ? 'Enabled' : 'Disabled';
        return '-';
      }

      String fmtMoney(dynamic value) {
        if (value is num) return 'LKR ${value.toStringAsFixed(0)}';
        return '-';
      }

      String clean(dynamic value) {
        if (value == null) return '-';
        final text = value.toString().trim();
        return text.isEmpty ? '-' : text;
      }

      String humanStatus(dynamic value) {
        final s = value?.toString().trim().toLowerCase() ?? '';
        if (s == 'confirmed') return 'Confirmed';
        if (s == 'completed') return 'Completed';
        if (s == 'cancelled') return 'Cancelled';
        if (s.isEmpty) return '-';
        return s[0].toUpperCase() + s.substring(1);
      }

      Directory dir;
      final downloads = await getDownloadsDirectory();
      if (downloads != null) {
        dir = downloads;
      } else if (Platform.isAndroid) {
        dir = Directory('/storage/emulated/0/Download');
      } else {
        dir = await getApplicationDocumentsDirectory();
      }
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      final filename =
          'mindcare_data_export_${DateFormat('yyyyMMdd_HHmm').format(DateTime.now())}.pdf';
      final file = File('${dir.path}/$filename');

      final doc = pw.Document();
      final userData = userDoc.data() ?? {};
      final privacy =
          (userData['privacySettings'] as Map<String, dynamic>?) ??
          <String, dynamic>{};

      final userName = clean(userData['fullName'] ?? userData['name']);
      final phone = clean(userData['phone']);
      final joinedOn = fmtDate(userData['createdAt']);

      doc.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          build: (pdfContext) => [
            pw.Text(
              'MindCare Data Export',
              style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 8),
            pw.Text('Exported At: ${DateTime.now().toIso8601String()}'),
            pw.SizedBox(height: 14),
            pw.Text(
              'User Profile',
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
            pw.Text('UID: $uid'),
            pw.Text('Name: $userName'),
            pw.Text('Email: ${user.email ?? '-'}'),
            pw.Text('Phone: $phone'),
            pw.Text('Joined On: $joinedOn'),
            pw.SizedBox(height: 12),
            pw.Text(
              'Privacy Settings',
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
            pw.Text('Analytics: ${fmtBool(privacy['analyticsEnabled'])}'),
            pw.Text('Crash Reports: ${fmtBool(privacy['crashReports'])}'),
            pw.Text('Personalised AI: ${fmtBool(privacy['personalisedAi'])}'),
            pw.Text(
              'Data Sharing with Counsellors: ${fmtBool(privacy['dataSharing'])}',
            ),
            pw.SizedBox(height: 12),
            pw.Text(
              'Bookings (${bookingsDocs.length})',
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
            if (bookingsDocs.isEmpty)
              pw.Text('- No bookings found.')
            else
              ...bookingsDocs.map((d) {
                final b = d.data();
                final counselor = clean(
                  b['counselorName'] ?? b['counsellorName'],
                );
                final specialization = clean(
                  b['counselorSpecialisation'] ?? b['counselorSpecialization'],
                );
                final sessionDate = fmtDate(b['sessionDate']);
                final sessionTime = clean(b['sessionTime']);
                final status = humanStatus(b['status']);
                final fee = fmtMoney(b['sessionFee'] ?? b['amount']);
                final payment = clean(
                  b['paymentStatus'] ??
                      b['paymentMethod'] ??
                      b['paymentIntentId'],
                );

                return pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 8),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('- Counselor: $counselor'),
                      pw.Text('  Specialization: $specialization'),
                      pw.Text('  Session: $sessionDate at $sessionTime'),
                      pw.Text('  Status: $status'),
                      pw.Text('  Fee: $fee'),
                      pw.Text('  Payment: $payment'),
                    ],
                  ),
                );
              }),
            pw.SizedBox(height: 10),
            pw.Text(
              'Session Notes (${notesDocs.length})',
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
            if (notesDocs.isEmpty)
              pw.Text('- No session notes found.')
            else
              ...notesDocs.map((d) {
                final n = d.data();
                final counselor = clean(
                  n['counselorName'] ?? n['counsellorName'],
                );
                final note = clean(n['note'] ?? n['text']);
                final created = fmtDate(n['createdAt'] ?? n['updatedAt']);
                return pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 8),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('- Counselor: $counselor'),
                      pw.Text('  Note: $note'),
                      pw.Text('  Added On: $created'),
                    ],
                  ),
                );
              }),
            pw.SizedBox(height: 10),
            pw.Text(
              'Feedback (${feedbackDocs.length})',
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
            if (feedbackDocs.isEmpty)
              pw.Text('- No feedback found.')
            else
              ...feedbackDocs.map((d) {
                final f = d.data();
                final rating = clean(f['rating']);
                final category = clean(f['category']);
                final message = clean(f['message']);
                final created = fmtDate(f['createdAt']);
                return pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 8),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('- Category: $category'),
                      pw.Text('  Rating: $rating/5'),
                      pw.Text('  Message: $message'),
                      pw.Text('  Submitted On: $created'),
                    ],
                  ),
                );
              }),
          ],
        ),
      );

      await file.writeAsBytes(await doc.save());

      if (!mounted) return;
      setState(() => _exporting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _t(
              context,
              'Data exported to: ${file.path}',
              'දත්ත මෙතැනට අපනයනය කළා: ${file.path}',
              'தரவு இங்கே ஏற்றுமதி செய்யப்பட்டது: ${file.path}',
            ),
          ),
          backgroundColor: const Color(0xFF2E7D32),
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: _t(context, 'Open PDF', 'PDF විවෘත කරන්න', 'PDF-ஐ திற'),
            onPressed: () async {
              final result = await OpenFilex.open(file.path);
              if (!mounted || result.type == ResultType.done) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    _t(
                      context,
                      'Could not open PDF. Please install a PDF viewer app.',
                      'PDF විවෘත කළ නොහැක. කරුණාකර PDF viewer app එකක් ස්ථාපනය කරන්න.',
                      'PDF-ஐ திறக்க முடியவில்லை. தயவுசெய்து PDF viewer app-ஐ நிறுவவும்.',
                    ),
                  ),
                  backgroundColor: Colors.red,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _exporting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _t(
              context,
              'Could not export data: $e',
              'දත්ත අපනයනය කළ නොහැක: $e',
              'தரவை ஏற்றுமதி செய்ய முடியவில்லை: $e',
            ),
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: _bg,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(l),
          if (_loading)
            const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator(color: _teal)),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _sectionHeader(
                    Icons.analytics_outlined,
                    _t(
                      context,
                      'Data & Analytics',
                      'දත්ත සහ විශ්ලේෂණ',
                      'தரவு மற்றும் பகுப்பாய்வு',
                    ),
                    _navy,
                  ),
                  const SizedBox(height: 8),
                  _card([
                    _toggle(
                      _t(context, 'Analytics', 'විශ්ලේෂණ', 'பகுப்பாய்வு'),
                      _t(
                        context,
                        'Help us improve MindCare with anonymous usage data',
                        'නාමරහිත භාවිත දත්ත සමඟ MindCare උසස් කිරීමට අපට උදව් කරන්න',
                        'அடையாளமற்ற பயன்பாட்டு தரவால் MindCare-ஐ மேம்படுத்த உதவவும்',
                      ),
                      _analyticsEnabled,
                      (v) => _setAndPersist(() => _analyticsEnabled = v),
                      Icons.bar_chart_rounded,
                      _teal,
                    ),
                    _divider(),
                    _toggle(
                      _t(
                        context,
                        'Crash Reports',
                        'බිඳවැටීම් වාර්තා',
                        'செயலிழப்பு அறிக்கைகள்',
                      ),
                      _t(
                        context,
                        'Automatically send crash reports to fix bugs faster',
                        'දෝෂ ඉක්මනින් නිවැරදි කිරීමට බිඳවැටීම් වාර්තා ස්වයංක්‍රීයව යවන්න',
                        'பிழைகளை விரைவில் சரிசெய்ய செயலிழப்பு அறிக்கைகளை தானாக அனுப்பவும்',
                      ),
                      _crashReports,
                      (v) => _setAndPersist(() => _crashReports = v),
                      Icons.bug_report_outlined,
                      _amber,
                    ),
                    _divider(),
                    _toggle(
                      _t(
                        context,
                        'Personalised AI',
                        'පුද්ගලීකරණ AI',
                        'தனிப்பயன் AI',
                      ),
                      _t(
                        context,
                        'Use your journal and mood history to tailor AI responses',
                        'AI පිළිතුරු අනුගත කිරීමට ඔබේ දිනපොත සහ මනෝභාව ඉතිහාසය භාවිත කරන්න',
                        'AI பதில்களை உங்கள் ஜர்னல் மற்றும் மனநிலை வரலாற்றுடன் தனிப்பயனாக்கவும்',
                      ),
                      _personalisedAi,
                      (v) => _setAndPersist(() => _personalisedAi = v),
                      Icons.psychology_outlined,
                      const Color(0xFF4A90E2),
                    ),
                    _divider(),
                    _toggle(
                      _t(
                        context,
                        'Data Sharing with Counsellors',
                        'උපදේශකයන් සමඟ දත්ත බෙදාගැනීම',
                        'ஆலோசகர்களுடன் தரவு பகிர்வு',
                      ),
                      _t(
                        context,
                        'Share mood trends with your booked counsellors',
                        'ඔබ වෙන්කරගත් උපදේශකයන් සමඟ මනෝභාව ප්‍රවණතා බෙදාගන්න',
                        'நீங்கள் பதிவு செய்த ஆலோசகர்களுடன் மனநிலை போக்குகளை பகிரவும்',
                      ),
                      _dataSharing,
                      (v) => _setAndPersist(() => _dataSharing = v),
                      Icons.share_outlined,
                      Colors.orange,
                    ),
                  ]),
                  const SizedBox(height: 20),
                  _sectionHeader(
                    Icons.shield_outlined,
                    _t(
                      context,
                      'Your Data Rights',
                      'ඔබගේ දත්ත හිමිකම්',
                      'உங்கள் தரவு உரிமைகள்',
                    ),
                    _navy,
                  ),
                  const SizedBox(height: 8),
                  _card([
                    _infoTile(
                      _t(
                        context,
                        'Download My Data',
                        'මගේ දත්ත බාගන්න',
                        'என் தரவைப் பதிவிறக்கு',
                      ),
                      _t(
                        context,
                        'Get a copy of all your MindCare data',
                        'ඔබගේ සියලු MindCare දත්ත පිටපතක් ලබාගන්න',
                        'உங்கள் MindCare தரவின் முழு நகலைப் பெறுங்கள்',
                      ),
                      Icons.download_outlined,
                      const Color(0xFF4A90E2),
                      _exporting ? null : _downloadMyData,
                      trailingText: _exporting
                          ? _t(
                              context,
                              'Exporting...',
                              'අපනයනය වෙමින්...',
                              'ஏற்றுமதி செய்கிறது...',
                            )
                          : null,
                    ),
                    _divider(),
                    _infoTile(
                      _t(
                        context,
                        'Privacy Policy',
                        'පෞද්ගලිකතා ප්‍රතිපත්තිය',
                        'தனியுரிமைக் கொள்கை',
                      ),
                      _t(
                        context,
                        'Read how we handle your personal information',
                        'ඔබගේ පුද්ගලික තොරතුරු අපි හැසිරවන්නේ කෙසේද යන්න කියවන්න',
                        'உங்கள் தனிப்பட்ட தகவலை எவ்வாறு கையாள்கிறோம் என்பதை படிக்கவும்',
                      ),
                      Icons.policy_outlined,
                      _teal,
                      () => Navigator.pushNamed(context, '/privacy_policy'),
                    ),
                    _divider(),
                    _infoTile(
                      _t(
                        context,
                        'Terms of Service',
                        'සේවා නියම',
                        'சேவை விதிமுறைகள்',
                      ),
                      _t(
                        context,
                        'View terms and conditions',
                        'නියම සහ කොන්දේසි බලන්න',
                        'விதிமுறைகள் மற்றும் நிபந்தனைகளைப் பார்க்கவும்',
                      ),
                      Icons.description_outlined,
                      _navy,
                      () => Navigator.pushNamed(context, '/terms_conditions'),
                    ),
                  ]),
                  const SizedBox(height: 28),
                  _saveButton(context),
                ]),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAppBar(AppLocalizations l) {
    return SliverAppBar(
      pinned: true,
      clipBehavior: Clip.antiAlias,
      backgroundColor: _navy,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(44)),
      ),
      expandedHeight: 76,
      leadingWidth: 42,
      titleSpacing: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(
        _t(
          context,
          'Privacy Settings',
          'පෞද්ගලිකත්ව සැකසුම්',
          'தனியுரிமை அமைப்புகள்',
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
      ),
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0E365E), Color(0xFF4A90E2)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
    );
  }

  Widget _sectionHeader(IconData icon, String label, Color color) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color.withValues(alpha: 0.8),
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _navy.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Column(children: children),
      ),
    );
  }

  Widget _toggle(
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
    IconData icon,
    Color iconColor,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _navy,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeThumbColor: _teal,
          ),
        ],
      ),
    );
  }

  Widget _infoTile(
    String title,
    String subtitle,
    IconData icon,
    Color iconColor,
    VoidCallback? onTap, {
    String? trailingText,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _navy,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                  ),
                ],
              ),
            ),
            if (trailingText != null)
              Text(
                trailingText,
                style: const TextStyle(
                  fontSize: 11,
                  color: _teal,
                  fontWeight: FontWeight.w600,
                ),
              )
            else
              const Icon(Icons.chevron_right_rounded, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _divider() => const Divider(
    height: 1,
    indent: 52,
    endIndent: 0,
    color: Color(0xFFEEEEEE),
  );

  Widget _saveButton(BuildContext context) {
    return GestureDetector(
      onTap: _saveSettings,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [_navy, Color(0xFF26A69A)]),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: _navy.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_rounded, color: Colors.white),
            const SizedBox(width: 8),
            Text(
              _t(
                context,
                'Save Changes',
                'වෙනස්කම් සුරකින්න',
                'மாற்றங்களை சேமிக்க',
              ),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
