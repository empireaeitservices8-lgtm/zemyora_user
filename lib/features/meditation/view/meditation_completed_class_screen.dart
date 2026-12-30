import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/meditation/model/meditation_models.dart';
import 'package:zemyora/features/meditation/view/meditation_player_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Meditation Completed Class Screen in the Meditation feature.
class MeditationCompletedClassScreen extends StatelessWidget {
  static const String routeName = '/meditation-completed-class';

  final MeditationBookingItem booking;

  const MeditationCompletedClassScreen({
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
              const ZemyoraPageHeader(title: 'Completed class'),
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
                          const ZemyoraStatusPill(label: 'Completed'),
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
                    const ZemyoraSectionTitle(title: 'Attendance and payment'),
                    SizedBox(height: 8.h),
                    ZemyoraCard(
                      child: Column(
                        children: [
                          ZemyoraInfoRow(
                            label: 'Attended',
                            value: booking.session.durationLabel,
                          ),
                          ZemyoraInfoRow(
                            label: 'Session fee paid',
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
                child: ZemyoraPrimaryButton(
                  label: 'Watch recording',
                  onPressed: () {
                    Navigator.of(context).pushNamed(
                      MeditationPlayerScreen.routeName,
                      arguments: MeditationRecordedItem(
                        id: booking.session.id,
                        title: booking.session.title,
                        instructor: booking.session.instructor,
                        durationLabel: booking.session.durationLabel,
                        category: 'Meditation',
                        progress: 1.0,
                        description: booking.session.description,
                      ),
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
