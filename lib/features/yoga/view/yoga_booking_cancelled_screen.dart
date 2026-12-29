import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/yoga/model/yoga_booking_models.dart';
import 'package:zemyora/features/yoga/view/my_yoga_classes_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Yoga Booking Cancelled Screen in the Yoga feature.
class YogaBookingCancelledScreen extends StatelessWidget {
  static const String routeName = '/yoga-booking-cancelled';

  final YogaBookingItem booking;

  const YogaBookingCancelledScreen({
    super.key,
    required this.booking,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ZemyoraBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ZemyoraPageHeader(title: 'Booking cancelled'),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 20.h),
                  child: Column(
                    children: [
                      const Spacer(),
                      const ZemyoraSuccessIconBadge(),
                      SizedBox(height: 18.h),
                      Text(
                        'Booking cancelled',
                        style: TextStyle(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.w800,
                          color: ZemyoraColors.headingDark,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        'Your class booking has been cancelled.',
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
                              booking.yogaClass.title,
                              style: TextStyle(
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w800,
                                color: ZemyoraColors.headingDark,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            ZemyoraInfoRow(
                              label: 'Participant',
                              value: booking.participant,
                            ),
                            ZemyoraInfoRow(
                              label: 'Booking ID',
                              value: booking.bookingId,
                            ),
                            const ZemyoraInfoRow(
                              label: 'Booking status',
                              value: 'Cancelled',
                              valueColor: Color(0xFF9E3B3B),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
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
