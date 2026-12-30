import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/meditation/model/meditation_models.dart';
import 'package:zemyora/features/meditation/view/meditation_home_screen.dart';
import 'package:zemyora/features/meditation/view/my_meditation_sessions_screen.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_premium_success_layout.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Meditation Session Completed Screen in the Meditation feature.
class MeditationSessionCompletedScreen extends StatelessWidget {
  static const String routeName = '/meditation-session-completed';

  final MeditationBookingItem booking;

  const MeditationSessionCompletedScreen({
    super.key,
    required this.booking,
  });

  @override
  Widget build(BuildContext context) {
    final firstName = booking.participant.trim().split(' ').first;
    final greeting =
        firstName.isNotEmpty && firstName.toLowerCase() != 'myself'
            ? 'Well done, $firstName!'
            : 'Well done!';

    return ZemyoraPremiumSuccessLayout(
      headerTitle: 'Session completed',
      title: greeting,
      subtitle: 'Your live meditation session has ended.',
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
                      booking.session.instructor,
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
            label: 'Session length',
            value: booking.sessionLengthMinutes != null
                ? '${booking.sessionLengthMinutes} min'
                : booking.session.durationLabel,
          ),
          ZemyoraInfoRow(
            label: 'Your attendance',
            value: booking.attendanceMinutes != null
                ? '${booking.attendanceMinutes} min'
                : booking.session.durationLabel,
          ),
        ],
      ),
      primaryButtonLabel: 'My meditation sessions',
      onPrimaryPressed: () {
        Navigator.of(context).pushNamedAndRemoveUntil(
          MyMeditationSessionsScreen.routeName,
          (route) => route.isFirst,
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
