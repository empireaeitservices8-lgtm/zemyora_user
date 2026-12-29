import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/yoga/model/yoga_booking_models.dart';
import 'package:zemyora/features/yoga/view/live_yoga_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Yoga Cancelled Booking Details Screen in the Yoga feature.
class YogaCancelledBookingDetailsScreen extends StatelessWidget {
  static const String routeName = '/yoga-cancelled-booking-details';

  final YogaBookingItem booking;

  const YogaCancelledBookingDetailsScreen({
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
              const ZemyoraPageHeader(title: 'Cancelled booking'),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                  children: [
                    ZemyoraCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            booking.yogaClass.title,
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w800,
                              color: ZemyoraColors.headingDark,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            '${booking.yogaClass.instructor} • ${booking.yogaClass.durationLabel}',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: ZemyoraColors.mutedText,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          const ZemyoraStatusPill(
                            label: 'Cancelled',
                            backgroundColor: Color(0xFFF7E4E4),
                            textColor: Color(0xFF9E3B3B),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 16.h),
                    const ZemyoraSectionTitle(title: 'Booking information'),
                    SizedBox(height: 8.h),
                    ZemyoraCard(
                      child: Column(
                        children: [
                          ZemyoraInfoRow(
                            label: 'Schedule',
                            value:
                                '${booking.yogaClass.dateLabel} • ${booking.yogaClass.timeLabel}',
                          ),
                          ZemyoraInfoRow(
                            label: 'Participant',
                            value: booking.participant,
                          ),
                          ZemyoraInfoRow(
                            label: 'Booking ID',
                            value: booking.bookingId,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 16.h),
                    const ZemyoraSectionTitle(title: 'Cancellation information'),
                    SizedBox(height: 8.h),
                    const ZemyoraCard(
                      child: Column(
                        children: [
                          ZemyoraInfoRow(
                            label: 'Cancelled on',
                            value: '24 Dec 2026',
                          ),
                          ZemyoraInfoRow(
                            label: 'Cancelled by',
                            value: 'Patient',
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 16.h),
                    const ZemyoraSectionTitle(title: 'Payment and refund'),
                    SizedBox(height: 8.h),
                    ZemyoraCard(
                      child: Column(
                        children: [
                          ZemyoraInfoRow(
                            label: 'Amount paid',
                            value: '₹${booking.yogaClass.feeInr}',
                          ),
                          const ZemyoraInfoRow(
                            label: 'Refund status',
                            value: 'Under review',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                child: ZemyoraPrimaryButton(
                  label: 'Book again',
                  onPressed: () {
                    Navigator.of(context).pushNamed(LiveYogaScreen.routeName);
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
