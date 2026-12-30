import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/meditation/model/meditation_models.dart';
import 'package:zemyora/features/meditation/view/meditation_player_screen.dart';
import 'package:zemyora/features/meditation/view/recorded_meditation_screen.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_premium_success_layout.dart';

/// UI screen for Meditation Practice Completed Screen in the Meditation feature.
class MeditationPracticeCompletedScreen extends StatelessWidget {
  static const String routeName = '/meditation-practice-completed';

  final MeditationRecordedItem recording;

  const MeditationPracticeCompletedScreen({
    super.key,
    required this.recording,
  });

  @override
  Widget build(BuildContext context) {
    return ZemyoraPremiumSuccessLayout(
      headerTitle: 'Meditation completed',
      title: 'Practice completed!',
      subtitle: 'You finished your guided meditation.',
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
                      recording.title,
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w800,
                        color: ZemyoraColors.headingDark,
                      ),
                    ),
                    Text(
                      '${recording.instructor} • ${recording.durationLabel}',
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Session status',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: ZemyoraColors.mutedText,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 12.w,
                  vertical: 5.h,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFDFEAD4),
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_circle_rounded,
                      size: 13.sp,
                      color: ZemyoraColors.forestGreen,
                    ),
                    SizedBox(width: 5.w),
                    Text(
                      'Completed',
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.w700,
                        color: ZemyoraColors.forestGreen,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      primaryButtonLabel: 'Explore recordings',
      onPrimaryPressed: () {
        Navigator.of(context).pushNamedAndRemoveUntil(
          RecordedMeditationScreen.routeName,
          (route) => route.isFirst,
        );
      },
      secondaryButtonLabel: 'Watch again',
      onSecondaryPressed: () {
        Navigator.of(context).pushReplacementNamed(
          MeditationPlayerScreen.routeName,
          arguments: recording,
        );
      },
    );
  }
}
