import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import '../../models/therapist_model.dart';
import '../../services/booking_service.dart';
import '../../components/shared/booking_stepper.dart';
import 'booking_confirmation_screen.dart';

/// Payment screen — Step 2 of the 3-phase booking flow.
/// Collects card details via Stripe Payment Sheet and, on success,
/// creates the confirmed booking in Firestore with a Jitsi Meet room ID.

class PaymentScreen extends StatefulWidget {
  final Therapist therapist;
  final DateTime selectedDate;
  final String selectedTime;

  const PaymentScreen({
    super.key,
    required this.therapist,
    required this.selectedDate,
    required this.selectedTime,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  static const Color _navy = Color(0xFF0E365E);
  static const Color _teal = Color(0xFF00BFA5);
  static const int _sessionFeeLkr = 4000;

  // Node.js backend URL — set BACKEND_URL in your .env file.
  // Android emulator default: http://10.0.2.2:3000/createPaymentIntent
  static final String _backendUrl =
      dotenv.env['BACKEND_URL'] ?? 'http://10.0.2.2:3000/createPaymentIntent';

  bool _isLoading = false;
  String? _error;

  String get _counselorName {
    final name = widget.therapist.name.trim();
    return name.isEmpty ? 'Counselor' : name;
  }

  @override
  void initState() {
    super.initState();
    _setupStripe();
  }

  Future<void> _setupStripe() async {
    final key = dotenv.env['STRIPE_PUBLISHABLE_KEY'] ?? '';
    if (key.isNotEmpty) {
      Stripe.publishableKey = key;
      await Stripe.instance.applySettings();
    }
  }

  // ── Main payment flow ──────────────────────────────────────────────────────
  Future<void> _onPayNow() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Step 1: Pre-generate booking ref so we can tie the PaymentIntent to it.
      final prepared = BookingService().prepareBookingRef();
      final bookingRef = prepared.ref;
      final jitsiRoomId = prepared.jitsiRoomId;

      // Step 2: Call backend to create Stripe PaymentIntent.
      // Throws a descriptive Exception on any backend/network error.
      final clientSecret = await _fetchClientSecret(bookingRef.id);

      // Step 3: Initialise Stripe payment sheet.
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: 'MindCare',
          returnURL: 'mindcare://stripe-redirect',
          style: ThemeMode.light,
          appearance: const PaymentSheetAppearance(
            colors: PaymentSheetAppearanceColors(primary: _navy),
          ),
        ),
      );

      // Step 4: Present card payment UI (user enters Visa/MC card details).
      await Stripe.instance.presentPaymentSheet();

      // Step 5: Payment succeeded — persist the confirmed booking.
      final paymentIntentId = clientSecret.split('_secret_').first;
      await BookingService().confirmBooking(
        ref: bookingRef,
        therapist: widget.therapist,
        sessionDate: widget.selectedDate,
        sessionTime: widget.selectedTime,
        jitsiRoomId: jitsiRoomId,
        paymentId: paymentIntentId,
        paymentStatus: 'paid',
      );

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => BookingConfirmationScreen(
            therapist: widget.therapist,
            selectedDate: widget.selectedDate,
            selectedTime: widget.selectedTime,
            jitsiRoomId: jitsiRoomId,
            bookingId: bookingRef.id,
          ),
        ),
      );
    } on StripeException catch (e) {
      if (mounted) {
        setState(() {
          final msg = e.error.localizedMessage ?? '';
          _error = msg.isEmpty ? 'Payment cancelled.' : msg;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          // Strip Dart's "Exception: " prefix for clean display.
          final raw = e.toString().replaceFirst(RegExp(r'^Exception:\s*'), '');
          _error = raw.length > 300 ? '${raw.substring(0, 300)}…' : raw;
          _isLoading = false;
        });
        debugPrint('[PaymentScreen] error: $e');
      }
    }
  }

  /// Calls the Node.js backend to create a Stripe PaymentIntent.
  /// Throws a human-readable [Exception] on any error so the catch block
  /// in [_onPayNow] can display it directly to the user.
  Future<String> _fetchClientSecret(String bookingId) async {
    http.Response response;
    try {
      final user = FirebaseAuth.instance.currentUser;
      final idToken = await user?.getIdToken() ?? '';
      response = await http
          .post(
            Uri.parse(_backendUrl),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $idToken',
            },
            body: jsonEncode({
              'amount': _sessionFeeLkr * 100,
              'currency': 'lkr',
              'bookingId': bookingId,
            }),
          )
          .timeout(const Duration(seconds: 30));
    } catch (e) {
      debugPrint('[PaymentScreen] Backend unreachable: $e');
      throw Exception(
        'Could not reach payment server.\n'
        'Make sure the Node.js backend is running and your phone\n'
        'is on the same Wi-Fi as this PC.\n'
        'Backend URL: $_backendUrl',
      );
    }

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final secret = body['clientSecret'] as String?;
      if (secret == null || secret.isEmpty) {
        throw Exception('Backend returned an empty client secret.');
      }
      return secret;
    }

    // Non-200: extract the error message from the JSON body if possible.
    debugPrint(
      '[PaymentScreen] Backend error ${response.statusCode}: ${response.body}',
    );
    String msg = 'Payment server error (${response.statusCode}).';
    try {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      if (body['error'] != null) msg = body['error'].toString();
    } catch (_) {}
    throw Exception(msg);
  }

  // ── UI ─────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final feeStr = 'LKR $_sessionFeeLkr';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      appBar: AppBar(
        title: const Text(
          'Secure Payment',
          style: TextStyle(color: _navy, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: _navy),
          onPressed: _isLoading ? null : () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          BookingStepper(currentStep: 2),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Order Summary ─────────────────────────────────────────
                  _buildSummaryCard(feeStr),
                  const SizedBox(height: 20),

                  // ── Payment Method ─────────────────────────────────────────
                  _buildPaymentMethodCard(),
                  const SizedBox(height: 24),

                  // ── Error ──────────────────────────────────────────────────
                  if (_error != null) ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFEBEE),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.red.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.error_outline_rounded,
                                color: Colors.red,
                                size: 18,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _error!,
                                  style: const TextStyle(
                                    color: Colors.red,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: _onPayNow,
                              icon: const Icon(Icons.refresh_rounded, size: 16),
                              label: const Text('Retry'),
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.red,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // ── Pay Button ─────────────────────────────────────────────
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _navy,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        elevation: 2,
                      ),
                      onPressed: _isLoading ? null : _onPayNow,
                      icon: _isLoading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.lock_rounded, size: 18),
                      label: Text(
                        _isLoading ? 'Processing...' : 'Pay $feeStr Securely',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // ── SSL note ──────────────────────────────────────────────
                  Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.verified_user_outlined,
                          size: 14,
                          color: Colors.grey[500],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Secured by Stripe · 256-bit SSL encryption',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String feeStr) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF2FBFF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD9EDF7)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0E365E).withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.receipt_long_rounded, color: _navy, size: 18),
              const SizedBox(width: 8),
              const Text(
                'Order Summary',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: _navy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _summaryRow(
            Icons.person_outline_rounded,
            'Counselor',
            _counselorName,
          ),
          const SizedBox(height: 10),
          _summaryRow(
            Icons.psychology_outlined,
            'Specialization',
            widget.therapist.specialization,
          ),
          const SizedBox(height: 10),
          _summaryRow(
            Icons.calendar_today_rounded,
            'Date',
            _formatDate(widget.selectedDate),
          ),
          const SizedBox(height: 10),
          _summaryRow(Icons.access_time_rounded, 'Time', widget.selectedTime),
          const SizedBox(height: 10),
          _summaryRow(
            Icons.videocam_outlined,
            'Session Type',
            'Video Call (Jitsi Meet)',
          ),
          const Divider(height: 24, color: Color(0xFFE8ECF2)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: _navy,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _teal.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  feeStr,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                    color: _teal,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0E365E).withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.credit_card_rounded, color: _navy, size: 18),
              const SizedBox(width: 8),
              const Text(
                'Payment Method',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: _navy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Accepted card types — Visa and Mastercard only
          Row(
            children: [
              _CardBadge(label: 'VISA', color: const Color(0xFF1A1F71)),
              const SizedBox(width: 10),
              _CardBadge(label: 'Mastercard', color: const Color(0xFFEB001B)),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF0F4F8),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFDDE3ED)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.lock_outline_rounded,
                  size: 16,
                  color: Colors.grey,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Tap "Pay Securely" to open Stripe\'s encrypted card form. '
                    'MindCare never stores your card number.',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: Colors.grey[500]),
        const SizedBox(width: 8),
        Expanded(
          child: Row(
            children: [
              SizedBox(
                width: 96,
                child: Text(
                  label,
                  style: TextStyle(color: Colors.grey[600], fontSize: 13),
                ),
              ),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    value,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      color: _navy,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _CardBadge extends StatelessWidget {
  final String label;
  final Color color;
  const _CardBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: color,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
