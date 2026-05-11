import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  static const _navy = Color(0xFF0E365E);
  static const _teal = Color(0xFF26A69A);
  static const _amber = Color(0xFFF4A261);
  static const _bg = Color(0xFFF8FAFF);

  final _formKey = GlobalKey<FormState>();
  final _messageCtrl = TextEditingController();

  int _rating = 0;
  String _selectedCategory = 'General';
  bool _loading = false;
  bool _submitted = false;

  bool get _isTamil => Localizations.localeOf(context).languageCode == 'ta';

  String _t(String en, String si, String ta) {
    final code = Localizations.localeOf(context).languageCode;
    if (code == 'si') return si;
    if (code == 'ta') return ta;
    return en;
  }

  List<String> get _categories => [
    _t('General', 'සාමාන්‍ය', 'பொது'),
    _t('AI Chatbot', 'AI චැට්බොට්', 'AI உரையாடல்'),
    _t('Booking', 'වෙන්කරවා ගැනීම', 'முன்பதிவு'),
    _t('Journal', 'දිනපොත', 'ஜர்னல்'),
    _t('Tracking', 'අනුගමනය', 'கண்காணிப்பு'),
    _t('Bug Report', 'දෝෂ වාර්තාව', 'பிழை அறிக்கை'),
    _t('Feature Request', 'විශේෂාංග ඉල්ලීම', 'அம்ச கோரிக்கை'),
  ];

  List<_RatingLabel> get _ratings => [
    _RatingLabel(1, '😞', _t('Poor', 'දුර්වල', 'மோசம்')),
    _RatingLabel(2, '😐', _t('Fair', 'සාමාන්‍ය', 'சராசரி')),
    _RatingLabel(3, '🙂', _t('Good', 'හොඳ', 'நன்று')),
    _RatingLabel(4, '😊', _t('Great', 'ඉතා හොඳ', 'மிக நல்லது')),
    _RatingLabel(5, '🤩', _t('Amazing', 'විශිෂ්ට', 'அற்புதம்')),
  ];

  @override
  void dispose() {
    _messageCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _t(
              'Please rate your experience',
              'ඔබගේ අත්දැකීම ඇගයීමට ලක් කරන්න',
              'உங்கள் அனுபவத்தை மதிப்பிடவும்',
            ),
          ),
          backgroundColor: _amber,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      await FirebaseFirestore.instance.collection('feedback').add({
        'userId': uid,
        'rating': _rating,
        'category': _selectedCategory,
        'message': _messageCtrl.text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      setState(() {
        _loading = false;
        _submitted = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _t(
              'Failed to send feedback. Please try again.',
              'ප්‍රතිපෝෂණය යැවීම අසාර්ථකයි. නැවත උත්සාහ කරන්න.',
              'பின்னூட்டம் அனுப்ப முடியவில்லை. மீண்டும் முயற்சிக்கவும்.',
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
    return Scaffold(
      backgroundColor: _bg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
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
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
              ),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              _t(
                'Share Feedback',
                'ප්‍රතිපෝෂණය බෙදාගන්න',
                'பின்னூட்டத்தை பகிருங்கள்',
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
                  colors: [_navy, Color(0xFFF4A261)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(child: _submitted ? _successView() : _formView()),
        ],
      ),
    );
  }

  Widget _successView() {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          const SizedBox(height: 40),
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              color: _teal.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_circle_rounded,
              color: _teal,
              size: 48,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            _t('Thank you!', 'ස්තූතියි!', 'நன்றி!'),
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: _navy,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _t(
              'Your feedback helps us make MindCare better for everyone.',
              'ඔබගේ ප්‍රතිපෝෂණය MindCare සියලු දෙනාටම වඩා හොඳ කිරීමට උපකාරී වේ.',
              'உங்கள் பின்னூட்டம் MindCare-ஐ அனைவருக்கும் மேம்படுத்த உதவுகிறது.',
            ),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
              height: 1.5,
            ),
          ),
          const SizedBox(height: 32),
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 32),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [_navy, _teal]),
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: Text(
                _t('Go Back', 'ආපසු යන්න', 'திரும்பிச் செல்ல'),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _formView() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionLabel(
              Icons.star_outline_rounded,
              _t(
                'How would you rate MindCare?',
                'MindCare ඔබ ඇගයීමට ලක් කරන්නේ කෙසේද?',
                'MindCare-ஐ நீங்கள் எப்படி மதிப்பிடுகிறீர்கள்?',
              ),
              _navy,
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              children: _ratings
                  .map(
                    (r) => GestureDetector(
                      onTap: () => setState(() => _rating = r.value),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: _isTamil ? 54 : 58,
                        height: _isTamil ? 72 : 68,
                        decoration: BoxDecoration(
                          color: _rating == r.value
                              ? _amber.withValues(alpha: 0.15)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: _rating == r.value
                                ? _amber
                                : Colors.grey.shade200,
                            width: _rating == r.value ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(r.emoji, style: const TextStyle(fontSize: 26)),
                            const SizedBox(height: 4),
                            Text(
                              r.label,
                              style: TextStyle(
                                fontSize: _isTamil ? 9 : 10,
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 24),
            _sectionLabel(
              Icons.category_outlined,
              _t('Category', 'ප්‍රවර්ගය', 'வகை'),
              _navy,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _categories
                  .map(
                    (c) => GestureDetector(
                      onTap: () => setState(() => _selectedCategory = c),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: _selectedCategory == c
                              ? _teal.withValues(alpha: 0.12)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _selectedCategory == c
                                ? _teal
                                : Colors.grey.shade200,
                            width: _selectedCategory == c ? 1.5 : 1,
                          ),
                        ),
                        child: Text(
                          c,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _selectedCategory == c
                                ? _teal
                                : Colors.grey[600],
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 24),
            _sectionLabel(
              Icons.message_outlined,
              _t('Your Message', 'ඔබගේ පණිවිඩය', 'உங்கள் செய்தி'),
              _navy,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _messageCtrl,
              maxLines: 5,
              validator: (v) => (v == null || v.trim().length < 10)
                  ? _t(
                      'Please write at least 10 characters',
                      'අවම වශයෙන් අක්ෂර 10ක් ලියන්න',
                      'குறைந்தது 10 எழுத்துகள் எழுதவும்',
                    )
                  : null,
              decoration: InputDecoration(
                hintText: _t(
                  'Tell us what you think, what you love, or what can be better...',
                  'ඔබ සිතන දේ, ඔබ කැමති දේ, හෝ වැඩිදියුණු කළ හැකි දේ කියන්න...',
                  'நீங்கள் நினைப்பது, விருப்பமானது, மேம்படுத்த வேண்டியது என்ன என்பதை சொல்லுங்கள்...',
                ),
                hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.all(16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: Colors.grey.shade200),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: _teal, width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 28),
            GestureDetector(
              onTap: _loading ? null : _submit,
              child: Container(
                height: 52,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: _loading
                        ? [Colors.grey, Colors.grey]
                        : [_navy, _teal],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: _loading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.send_rounded, color: Colors.white),
                          const SizedBox(width: 8),
                          Text(
                            _t(
                              'Send Feedback',
                              'ප්‍රතිපෝෂණය යවන්න',
                              'பின்னூட்டத்தை அனுப்பு',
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
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(IconData icon, String label, Color color) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _RatingLabel {
  final int value;
  final String emoji;
  final String label;
  const _RatingLabel(this.value, this.emoji, this.label);
}
