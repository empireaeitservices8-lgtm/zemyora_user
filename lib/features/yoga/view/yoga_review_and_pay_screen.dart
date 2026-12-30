import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/yoga/model/yoga_booking_models.dart';
import 'package:zemyora/features/yoga/repo/yoga_repo.dart';
import 'package:zemyora/features/yoga/view/yoga_payment_success_screen.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Yoga Review And Pay Screen in the Yoga feature.
/// Uses APIs: POST /api/v1/yoga/live-sessions/{id}/book/.
class YogaReviewAndPayScreen extends StatefulWidget {
  static const String routeName = '/yoga-review-and-pay';

  final YogaBookingItem booking;

  const YogaReviewAndPayScreen({
    super.key,
    required this.booking,
  });

  @override
  State<YogaReviewAndPayScreen> createState() => _YogaReviewAndPayScreenState();
}

class _YogaReviewAndPayScreenState extends State<YogaReviewAndPayScreen> {
  final YogaRepo _repo = YogaRepo();
  String _paymentMethod = 'UPI';
  bool _confirmed = true;
  bool _isPaying = false;

  String get _apiPaymentMethod => _paymentMethod == 'UPI' ? 'UPI' : 'CARD';

  /// Submits booking & payment via POST /api/v1/yoga/live-sessions/{id}/book/.
  Future<void> _handlePay() async {
    if (_isPaying || !_confirmed) return;
    final sessionId = widget.booking.yogaClass.id;
    setState(() => _isPaying = true);
    try {
      final createdBooking = await _repo.bookLiveSession(
        sessionId: sessionId,
        patientProfileId: widget.booking.patientProfileId,
        paymentMethod: _apiPaymentMethod,
        recordingConsent: _confirmed,
      );
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(
        YogaPaymentSuccessScreen.routeName,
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
            duration: const Duration(seconds: 3),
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
    final fee = widget.booking.yogaClass.feeInr;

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
                            Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12.r),
                                  child: Image.asset(
                                    'assets/images/yoga_lotus_seated.jpg',
                                    width: 48.w,
                                    height: 48.w,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        widget.booking.yogaClass.title,
                                        style: TextStyle(
                                          fontSize: 15.sp,
                                          fontWeight: FontWeight.w800,
                                          color: ZemyoraColors.headingDark,
                                        ),
                                      ),
                                      Text(
                                        '${widget.booking.yogaClass.instructor} • ${widget.booking.sessionType}',
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          color: ZemyoraColors.mutedText,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            Divider(
                              color: const Color(0xFFE3E8DC),
                              height: 18.h,
                            ),
                            ZemyoraInfoRow(
                              label: 'Schedule',
                              value:
                                  '${widget.booking.yogaClass.dateLabel} • ${widget.booking.yogaClass.timeLabel}',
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
                            ZemyoraInfoRow(label: 'Class fee', value: '₹$fee'),
                            const ZemyoraInfoRow(
                                label: 'Other fees', value: '₹0'),
                            const Divider(color: Color(0xFFE3E8DC)),
                            ZemyoraInfoRow(
                              label: 'Total payable',
                              value: '₹$fee',
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 16.h),
                      const ZemyoraSectionTitle(title: 'Payment method'),
                      SizedBox(height: 8.h),
                      ...['UPI', 'Debit / credit card'].map(
                        (method) => Padding(
                          padding: EdgeInsets.only(bottom: 8.h),
                          child: ZemyoraCard(
                            onTap: () =>
                                setState(() => _paymentMethod = method),
                            child: Row(
                              children: [
                                Icon(
                                  method == 'UPI'
                                      ? Icons.account_balance_wallet_outlined
                                      : Icons.credit_card_rounded,
                                  color: ZemyoraColors.forestGreen,
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: Text(
                                    method,
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w700,
                                      color: ZemyoraColors.headingDark,
                                    ),
                                  ),
                                ),
                                Radio<String>(
                                  value: method,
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
                      CheckboxListTile(
                        value: _confirmed,
                        onChanged: (v) =>
                            setState(() => _confirmed = v ?? false),
                        activeColor: ZemyoraColors.forestGreen,
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        title: Text(
                          'Booking is confirmed after successful payment.',
                          style: TextStyle(
                            fontSize: 12.5.sp,
                            color: ZemyoraColors.bodyDark,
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
                    onPressed: (_confirmed && !_isPaying) ? _handlePay : null,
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
