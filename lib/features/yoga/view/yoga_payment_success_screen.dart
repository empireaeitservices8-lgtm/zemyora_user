import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/yoga/model/yoga_booking_models.dart';
import 'package:zemyora/features/yoga/view/my_yoga_classes_screen.dart';
import 'package:zemyora/features/yoga/view/yoga_booking_details_screen.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_premium_success_layout.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Yoga Payment Success Screen in the Yoga feature.
class YogaPaymentSuccessScreen extends StatelessWidget {
  static const String routeName = '/yoga-payment-success';

  final YogaBookingItem booking;

  const YogaPaymentSuccessScreen({
    super.key,
    required this.booking,
  });

  @override
  Widget build(BuildContext context) {
    final fee = booking.yogaClass.feeInr;

    return ZemyoraPremiumSuccessLayout(
      headerTitle: 'Payment successful',
      title: 'Your class is booked!',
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
                  Icons.self_improvement_rounded,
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
                      booking.yogaClass.title,
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w800,
                        color: ZemyoraColors.headingDark,
                      ),
                    ),
                    Text(
                      '${booking.yogaClass.instructor} • ${booking.sessionType}',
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
            value: booking.yogaClass.dateLabel,
          ),
          ZemyoraInfoRow(
            label: 'Time',
            value: booking.yogaClass.timeLabel,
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
            value: '₹$fee',
          ),
        ],
      ),
      primaryButtonLabel: 'View my booking',
      onPrimaryPressed: () {
        Navigator.of(context).pushReplacementNamed(
          YogaBookingDetailsScreen.routeName,
          arguments: booking,
        );
      },
      secondaryButtonLabel: 'My yoga classes',
      onSecondaryPressed: () {
        Navigator.of(context).pushNamedAndRemoveUntil(
          MyYogaClassesScreen.routeName,
          (route) => route.isFirst,
        );
      },
    );
  }
}
