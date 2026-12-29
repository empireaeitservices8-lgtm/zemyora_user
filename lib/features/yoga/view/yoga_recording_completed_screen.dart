import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/yoga/model/yoga_booking_models.dart';
import 'package:zemyora/features/yoga/view/recorded_yoga_classes_screen.dart';
import 'package:zemyora/features/yoga/view/yoga_class_recording_player_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Yoga Recording Completed Screen in the Yoga feature.
class YogaRecordingCompletedScreen extends StatelessWidget {
  static const String routeName = '/yoga-recording-completed';

  final YogaRecordedClassItem recording;

  const YogaRecordingCompletedScreen({
    super.key,
    required this.recording,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ZemyoraBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ZemyoraPageHeader(title: 'Class recording'),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 20.h),
                  child: Column(
                    children: [
                      const Spacer(),
                      const ZemyoraSuccessIconBadge(),
                      SizedBox(height: 18.h),
                      Text(
                        'Practice completed!',
                        style: TextStyle(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.w800,
                          color: ZemyoraColors.headingDark,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        'You finished this recorded class.',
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
                            SizedBox(height: 10.h),
                            const ZemyoraStatusPill(label: 'Completed'),
                          ],
                        ),
                      ),
                      const Spacer(),
                      ZemyoraPrimaryButton(
                        label: 'Explore recordings',
                        onPressed: () {
                          Navigator.of(context).pushNamedAndRemoveUntil(
                            RecordedYogaClassesScreen.routeName,
                            (route) => route.isFirst,
                          );
                        },
                      ),
                      SizedBox(height: 10.h),
                      ZemyoraOutlinedButton(
                        label: 'Watch again',
                        onPressed: () {
                          Navigator.of(context).pushReplacementNamed(
                            YogaClassRecordingPlayerScreen.routeName,
                            arguments: recording,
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
