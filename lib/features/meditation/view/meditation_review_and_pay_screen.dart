import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/meditation/model/meditation_models.dart';
import 'package:zemyora/features/meditation/repo/meditation_repo.dart';
import 'package:zemyora/features/meditation/view/meditation_payment_success_screen.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Meditation Review And Pay Screen in the Meditation feature.
/// Uses APIs: POST /api/v1/yoga/live-sessions/{id}/book/.
class MeditationReviewAndPayScreen extends StatefulWidget {
  static const String routeName = '/meditation-review-and-pay';

  final MeditationBookingItem booking;

  const MeditationReviewAndPayScreen({
    super.key,
    required this.booking,
  });

  @override
  State<MeditationReviewAndPayScreen> createState() =>
      _MeditationReviewAndPayScreenState();
}

class _MeditationReviewAndPayScreenState
    extends State<MeditationReviewAndPayScreen> {
  final MeditationRepo _repo = MeditationRepo();
  String _paymentMethod = 'UPI';
  bool _isPaying = false;

  String get _apiPaymentMethod => _paymentMethod == 'UPI' ? 'UPI' : 'CARD';

  /// Submits booking & payment via POST /api/v1/yoga/live-sessions/{id}/book/.
  Future<void> _handlePay() async {
    if (_isPaying) return;
    setState(() => _isPaying = true);
    try {
      final createdBooking = await _repo.bookLiveSession(
        sessionId: widget.booking.session.id,
        patientProfileId: widget.booking.patientProfileId,
        paymentMethod: _apiPaymentMethod,
        recordingConsent: true,
      );
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(
        MeditationPaymentSuccessScreen.routeName,
        arguments: createdBooking,
      );
    } catch (e) {
      if (!mounted) return;
      final msg = ApiHelper.extractError(
        e,
        fallback: 'Unable to complete booking. Please try again.',
      );
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF9E2A2B),
            duration: const Duration(seconds: 1),
            content: Row(
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    msg,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
    } finally {
      if (mounted) setState(() => _isPaying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fee = widget.booking.session.feeInr;

    return Scaffold(
      body: ZemyoraLoadingOverlay(
        isLoading: _isPaying,
        child: ZemyoraBackground(
          child: SafeArea(
            child: Column(
              children: [
                const ZemyoraPageHeader(title: 'Review & pay'),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                    children: [
                      const ZemyoraSectionTitle(title: 'Booking summary'),
                      SizedBox(height: 8.h),
                      ZemyoraCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.booking.session.title,
                              style: TextStyle(
                                fontSize: 15.5.sp,
                                fontWeight: FontWeight.w800,
                                color: ZemyoraColors.headingDark,
                              ),
                            ),
                            Text(
                              '${widget.booking.session.instructor} • ${widget.booking.sessionType}',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: ZemyoraColors.mutedText,
                              ),
                            ),
                            const Divider(color: Color(0xFFE3E8DC)),
                            ZemyoraInfoRow(
                              label: 'Schedule',
                              value:
                                  '${widget.booking.session.dateLabel} • ${widget.booking.session.timeLabel}',
                            ),
                            ZemyoraInfoRow(
                              label: 'Participant',
                              value: widget.booking.participant,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 16.h),
                      const ZemyoraSectionTitle(title: 'Payment details'),
                      SizedBox(height: 8.h),
                      ZemyoraCard(
                        child: Column(
                          children: [
                            ZemyoraInfoRow(label: 'Session fee', value: '₹$fee'),
                            const ZemyoraInfoRow(
                                label: 'Other fees', value: '₹0'),
                            const Divider(color: Color(0xFFE3E8DC)),
                            ZemyoraInfoRow(
                                label: 'Total payable', value: '₹$fee'),
                          ],
                        ),
                      ),
                      SizedBox(height: 16.h),
                      const ZemyoraSectionTitle(title: 'Payment method'),
                      SizedBox(height: 8.h),
                      ...['UPI', 'Debit / credit card'].map(
                        (m) => Padding(
                          padding: EdgeInsets.only(bottom: 8.h),
                          child: ZemyoraCard(
                            onTap: () => setState(() => _paymentMethod = m),
                            child: Row(
                              children: [
                                Icon(
                                  m == 'UPI'
                                      ? Icons.account_balance_wallet_outlined
                                      : Icons.credit_card_rounded,
                                  color: ZemyoraColors.forestGreen,
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: Text(
                                    m,
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w700,
                                      color: ZemyoraColors.headingDark,
                                    ),
                                  ),
                                ),
                                Radio<String>(
                                  value: m,
                                  groupValue: _paymentMethod,
                                  activeColor: ZemyoraColors.forestGreen,
                                  onChanged: (v) {
                                    if (v != null) {
                                      setState(() => _paymentMethod = v);
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                  child: ZemyoraPrimaryButton(
                    label: 'Pay ₹$fee',
                    onPressed: _isPaying ? null : _handlePay,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
