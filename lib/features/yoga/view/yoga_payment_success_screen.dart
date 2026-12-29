import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/yoga/model/yoga_booking_models.dart';
import 'package:zemyora/features/yoga/view/my_yoga_classes_screen.dart';
import 'package:zemyora/features/yoga/view/yoga_booking_details_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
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
    final fee = booking.sessionType == 'Group class'
        ? booking.yogaClass.feeInr
        : 499;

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
                        'Your class is booked!',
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
                              'Booking summary',
                              style: TextStyle(
                                fontSize: 13.5.sp,
                                fontWeight: FontWeight.w700,
                                color: ZemyoraColors.headingDark,
                              ),
                            ),
                            SizedBox(height: 10.h),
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
                            Divider(
                              color: const Color(0xFFE3E8DC),
                              height: 18.h,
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
                            YogaBookingDetailsScreen.routeName,
                            arguments: booking,
                          );
                        },
                      ),
                      SizedBox(height: 10.h),
                      ZemyoraOutlinedButton(
                        label: 'My yoga classes',
                        onPressed: () {
                          Navigator.of(context).pushNamedAndRemoveUntil(
                            MyYogaClassesScreen.routeName,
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
