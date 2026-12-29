import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/meditation/model/meditation_models.dart';
import 'package:zemyora/features/meditation/view/join_live_meditation_screen.dart';
import 'package:zemyora/features/meditation/view/meditation_booking_cancelled_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Meditation Booking Details Screen in the Meditation feature.
class MeditationBookingDetailsScreen extends StatelessWidget {
  static const String routeName = '/meditation-booking-details';

  final MeditationBookingItem booking;

  const MeditationBookingDetailsScreen({
    super.key,
    required this.booking,
  });

  void _showCancelSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFFFAF9F4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20.w,
            20.h,
            20.w,
            MediaQuery.of(sheetContext).padding.bottom + 20.h,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ZemyoraSuccessIconBadge(
                icon: Icons.priority_high_rounded,
                iconColor: Color(0xFF9E3B3B),
                size: 64,
              ),
              SizedBox(height: 12.h),
              Text(
                'Cancel this session?',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w800,
                  color: ZemyoraColors.headingDark,
                ),
              ),
              SizedBox(height: 18.h),
              ZemyoraDestructiveButton(
                label: 'Confirm cancellation',
                onPressed: () {
                  Navigator.pop(sheetContext);
                  Navigator.of(context).pushReplacementNamed(
                    MeditationBookingCancelledScreen.routeName,
                    arguments: booking,
                  );
                },
              ),
              SizedBox(height: 10.h),
              ZemyoraOutlinedButton(
                label: 'Keep booking',
                onPressed: () => Navigator.pop(sheetContext),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ZemyoraBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ZemyoraPageHeader(title: 'My booking'),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                  children: [
                    ZemyoraCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            booking.session.title,
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w800,
                              color: ZemyoraColors.headingDark,
                            ),
                          ),
                          Text(
                            '${booking.session.instructor} • ${booking.session.durationLabel}',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: ZemyoraColors.mutedText,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          const ZemyoraStatusPill(label: 'Confirmed'),
                        ],
                      ),
                    ),
                    SizedBox(height: 16.h),
                    const ZemyoraSectionTitle(title: 'Session information'),
                    SizedBox(height: 8.h),
                    ZemyoraCard(
                      child: Column(
                        children: [
                          ZemyoraInfoRow(
                            label: 'Schedule',
                            value:
                                '${booking.session.dateLabel} • ${booking.session.timeLabel}',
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
                    const ZemyoraSectionTitle(title: 'Payment information'),
                    SizedBox(height: 8.h),
                    ZemyoraCard(
                      child: Column(
                        children: [
                          ZemyoraInfoRow(
                            label: 'Amount paid',
                            value: '₹${booking.session.feeInr}',
                          ),
                          const ZemyoraInfoRow(
                            label: 'Payment status',
                            value: 'Paid',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                child: Column(
                  children: [
                    ZemyoraPrimaryButton(
                      label: 'Join session',
                      onPressed: () {
                        Navigator.of(context).pushNamed(
                          JoinLiveMeditationScreen.routeName,
                          arguments: booking,
                        );
                      },
                    ),
                    SizedBox(height: 10.h),
                    ZemyoraOutlinedButton(
                      label: 'Cancel booking',
                      textColor: const Color(0xFF9E3B3B),
                      onPressed: () => _showCancelSheet(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
