import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/meditation/model/meditation_models.dart';
import 'package:zemyora/features/meditation/view/meditation_booking_details_screen.dart';
import 'package:zemyora/features/meditation/view/meditation_home_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Meditation Payment Success Screen in the Meditation feature.
class MeditationPaymentSuccessScreen extends StatelessWidget {
  static const String routeName = '/meditation-payment-success';

  final MeditationBookingItem booking;

  const MeditationPaymentSuccessScreen({
    super.key,
    required this.booking,
  });

  @override
  Widget build(BuildContext context) {
    final fee = booking.sessionType == 'Group class'
        ? booking.session.feeInr
        : 399;

    return Scaffold(
      body: ZemyoraBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ZemyoraPageHeader(title: 'Payment successful'),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 20.h),
                  child: Column(
                    children: [
                      const Spacer(),
                      const ZemyoraSuccessIconBadge(),
                      SizedBox(height: 18.h),
                      Text(
                        'Your session is booked!',
                        style: TextStyle(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.w800,
                          color: ZemyoraColors.headingDark,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        'Payment received successfully.',
                        style: TextStyle(
                          fontSize: 13.5.sp,
                          color: ZemyoraColors.mutedText,
                        ),
                      ),
                      SizedBox(height: 22.h),
                      ZemyoraCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              booking.session.title,
                              style: TextStyle(
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w800,
                                color: ZemyoraColors.headingDark,
                              ),
                            ),
                            Text(
                              '${booking.session.instructor} • ${booking.sessionType}',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: ZemyoraColors.mutedText,
                              ),
                            ),
                            const Divider(color: Color(0xFFE3E8DC)),
                            ZemyoraInfoRow(
                              label: 'Date',
                              value: booking.session.dateLabel,
                            ),
                            ZemyoraInfoRow(
                              label: 'Time',
                              value: booking.session.timeLabel,
                            ),
                            ZemyoraInfoRow(
                              label: 'Participant',
                              value: booking.participant,
                            ),
                            ZemyoraInfoRow(
                              label: 'Amount paid',
                              value: '₹$fee',
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      ZemyoraPrimaryButton(
                        label: 'View my booking',
                        onPressed: () {
                          Navigator.of(context).pushReplacementNamed(
                            MeditationBookingDetailsScreen.routeName,
                            arguments: booking,
                          );
                        },
                      ),
                      SizedBox(height: 10.h),
                      ZemyoraOutlinedButton(
                        label: 'Back to meditation',
                        onPressed: () {
                          Navigator.of(context).pushNamedAndRemoveUntil(
                            MeditationHomeScreen.routeName,
                            (route) => route.isFirst,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
