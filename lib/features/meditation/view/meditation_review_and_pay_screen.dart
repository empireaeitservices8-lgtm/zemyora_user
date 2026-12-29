import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/meditation/model/meditation_models.dart';
import 'package:zemyora/features/meditation/view/meditation_payment_success_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Meditation Review And Pay Screen in the Meditation feature.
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
  String _paymentMethod = 'UPI';

  @override
  Widget build(BuildContext context) {
    final fee = widget.booking.sessionType == 'Group class'
        ? widget.booking.session.feeInr
        : 399;

    return Scaffold(
      body: ZemyoraBackground(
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
                          const ZemyoraInfoRow(label: 'Other fees', value: '₹0'),
                          const Divider(color: Color(0xFFE3E8DC)),
                          ZemyoraInfoRow(label: 'Total payable', value: '₹$fee'),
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
                  onPressed: () {
                    Navigator.of(context).pushReplacementNamed(
                      MeditationPaymentSuccessScreen.routeName,
                      arguments: widget.booking,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
