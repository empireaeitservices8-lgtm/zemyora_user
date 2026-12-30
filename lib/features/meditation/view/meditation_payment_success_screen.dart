import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/meditation/model/meditation_models.dart';
import 'package:zemyora/features/meditation/view/meditation_booking_details_screen.dart';
import 'package:zemyora/features/meditation/view/meditation_home_screen.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_premium_success_layout.dart';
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
    final amountPaid = booking.formattedAmountPaid.isNotEmpty
        ? booking.formattedAmountPaid
        : '₹${booking.amountPaidInr > 0 ? booking.amountPaidInr : booking.session.feeInr}';

    return ZemyoraPremiumSuccessLayout(
      headerTitle: 'Payment successful',
      title: 'Your session is booked!',
      subtitle: 'Payment received successfully.',
      summaryCard: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44.w,
                height: 44.w,
                decoration: BoxDecoration(
                  color: const Color(0xFFE4ECD8),
                  borderRadius: BorderRadius.circular(14.r),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.spa_rounded,
                  size: 24.sp,
                  color: ZemyoraColors.forestGreen,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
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
                  ],
                ),
              ),
            ],
          ),
          Divider(
            color: const Color(0xFFE3E8DC),
            height: 20.h,
          ),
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
            label: 'Booking ID',
            value: booking.bookingId,
          ),
          ZemyoraInfoRow(
            label: 'Amount paid',
            value: amountPaid,
          ),
        ],
      ),
      primaryButtonLabel: 'View my booking',
      onPrimaryPressed: () {
        Navigator.of(context).pushReplacementNamed(
          MeditationBookingDetailsScreen.routeName,
          arguments: booking,
        );
      },
      secondaryButtonLabel: 'Back to meditation',
      onSecondaryPressed: () {
        Navigator.of(context).pushNamedAndRemoveUntil(
          MeditationHomeScreen.routeName,
          (route) => route.isFirst,
        );
      },
    );
  }
}
