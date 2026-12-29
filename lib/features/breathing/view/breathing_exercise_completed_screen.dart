import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/breathing/model/breathing_model.dart';
import 'package:zemyora/features/breathing/view/breathing_exercises_screen.dart';
import 'package:zemyora/features/breathing/view/guided_breathing_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Breathing Exercise Completed Screen in the Breathing Exercises feature.
class BreathingExerciseCompletedScreen extends StatelessWidget {
  static const String routeName = '/breathing-exercise-completed';

  final BreathingExerciseItem exercise;

  const BreathingExerciseCompletedScreen({
    super.key,
    required this.exercise,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ZemyoraBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ZemyoraPageHeader(title: 'Exercise completed'),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 20.h),
                  child: Column(
                    children: [
                      const Spacer(),
                      const ZemyoraSuccessIconBadge(),
                      SizedBox(height: 18.h),
                      Text(
                        'Well done, Anaya!',
                        style: TextStyle(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.w800,
                          color: ZemyoraColors.headingDark,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        'You completed your breathing practice.',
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
                              'Practice summary',
                              style: TextStyle(
                                fontSize: 13.5.sp,
                                fontWeight: FontWeight.w700,
                                color: ZemyoraColors.headingDark,
                              ),
                            ),
                            SizedBox(height: 10.h),
                            Row(
                              children: [
                                Container(
                                  width: 40.w,
                                  height: 40.w,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE9EEDF),
                                    borderRadius: BorderRadius.circular(10.r),
                                  ),
                                  child: Icon(
                                    Icons.air_rounded,
                                    color: ZemyoraColors.forestGreen,
                                    size: 20.sp,
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        exercise.title,
                                        style: TextStyle(
                                          fontSize: 14.sp,
                                          fontWeight: FontWeight.w700,
                                          color: ZemyoraColors.headingDark,
                                        ),
                                      ),
                                      Text(
                                        'Self-guided session',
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
                              label: 'Time practised',
                              value: exercise.durationLabel,
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      ZemyoraPrimaryButton(
                        label: 'Explore exercises',
                        onPressed: () {
                          Navigator.of(context).pushNamedAndRemoveUntil(
                            BreathingExercisesScreen.routeName,
                            (route) => route.isFirst,
                          );
                        },
                      ),
                      SizedBox(height: 10.h),
                      ZemyoraOutlinedButton(
                        label: 'Practice again',
                        onPressed: () {
                          Navigator.of(context).pushReplacementNamed(
                            GuidedBreathingScreen.routeName,
                            arguments: exercise,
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
