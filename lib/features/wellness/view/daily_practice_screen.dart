import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/breathing/model/breathing_model.dart';
import 'package:zemyora/features/breathing/view/guided_breathing_screen.dart';
import 'package:zemyora/features/meditation/model/meditation_models.dart';
import 'package:zemyora/features/meditation/view/meditation_player_screen.dart';
import 'package:zemyora/features/wellness/view/programme_progress_screen.dart';
import 'package:zemyora/features/yoga/model/yoga_booking_models.dart';
import 'package:zemyora/features/yoga/view/yoga_class_recording_player_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Daily Practice Screen in the Wellness & Prakriti feature.
class DailyPracticeScreen extends StatefulWidget {
  static const String routeName = '/daily-practice';

  const DailyPracticeScreen({super.key});

  @override
  State<DailyPracticeScreen> createState() => _DailyPracticeScreenState();
}

class _DailyPracticeScreenState extends State<DailyPracticeScreen> {
  int _selectedDay = 3;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ZemyoraBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ZemyoraPageHeader(title: 'Daily practice'),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                  children: [
                    Text(
                      '7-Day Gentle Wellness Journey',
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w800,
                        color: ZemyoraColors.headingDark,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'Choose a day to view its activities.',
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        color: ZemyoraColors.mutedText,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    ZemyoraCard(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 12.h,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List.generate(7, (i) {
                          final day = i + 1;
                          final selected = day == _selectedDay;
                          final completed = day <= 2;
                          return InkWell(
                            borderRadius: BorderRadius.circular(18.r),
                            onTap: () => setState(() => _selectedDay = day),
                            child: Container(
                              width: 39.w,
                              padding: EdgeInsets.symmetric(vertical: 8.h),
                              decoration: BoxDecoration(
                                color: selected
                                    ? ZemyoraColors.forestGreen
                                    : (completed
                                        ? const Color(0xFFE9EEDF)
                                        : const Color(0xFFF3F5EE)),
                                borderRadius: BorderRadius.circular(18.r),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    'Day',
                                    style: TextStyle(
                                      fontSize: 9.sp,
                                      color: selected
                                          ? Colors.white70
                                          : ZemyoraColors.mutedText,
                                    ),
                                  ),
                                  SizedBox(height: 2.h),
                                  Text(
                                    '$day',
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.w800,
                                      color: selected
                                          ? Colors.white
                                          : ZemyoraColors.headingDark,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Icon(
                                    completed
                                        ? Icons.check_rounded
                                        : Icons.circle,
                                    size: completed ? 11.sp : 5.sp,
                                    color: selected
                                        ? Colors.white
                                        : (completed
                                            ? ZemyoraColors.forestGreen
                                            : ZemyoraColors.inactiveDot),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                    SizedBox(height: 16.h),
                    ZemyoraSectionTitle(
                      title: 'Day $_selectedDay - Mindful movement',
                      trailing: Text(
                        '0/3 done',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: ZemyoraColors.mutedText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      '58 min total • 3 activities',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: ZemyoraColors.mutedText,
                      ),
                    ),
                    SizedBox(height: 10.h),
                    _ActivityTile(
                      title: 'Morning Hatha Yoga',
                      subtitle: 'Recorded yoga • Beginner',
                      duration: '45 min',
                      imageAsset: 'assets/images/yoga_tree_pose.jpg',
                      onStart: () {
                        Navigator.of(context).pushNamed(
                          YogaClassRecordingPlayerScreen.routeName,
                          arguments: YogaRecordedClassItem.defaults[0],
                        );
                      },
                    ),
                    _ActivityTile(
                      title: 'Mindful Moments',
                      subtitle: 'Recorded meditation',
                      duration: '10 min',
                      imageAsset: 'assets/images/yoga_lotus_seated.jpg',
                      onStart: () {
                        Navigator.of(context).pushNamed(
                          MeditationPlayerScreen.routeName,
                          arguments: MeditationRecordedItem.defaults[0],
                        );
                      },
                    ),
                    _ActivityTile(
                      title: 'Gentle breathing',
                      subtitle: 'Self-guided exercise',
                      duration: '3 min',
                      onStart: () {
                        Navigator.of(context).pushNamed(
                          GuidedBreathingScreen.routeName,
                          arguments: BreathingExerciseItem.defaults[0],
                        );
                      },
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      'Progress is updated after each completed practice.',
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        color: ZemyoraColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                child: ZemyoraPrimaryButton(
                  label: 'View programme progress',
                  onPressed: () {
                    Navigator.of(context)
                        .pushNamed(ProgrammeProgressScreen.routeName);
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

class _ActivityTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final String duration;
  final String? imageAsset;
  final VoidCallback onStart;

  const _ActivityTile({
    required this.title,
    required this.subtitle,
    required this.duration,
    this.imageAsset,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: ZemyoraCard(
        padding: EdgeInsets.all(12.w),
        child: Row(
          children: [
            if (imageAsset != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(14.r),
                child: Image.asset(
                  imageAsset!,
                  width: 64.w,
                  height: 64.w,
                  fit: BoxFit.cover,
                ),
              )
            else
              Container(
                width: 64.w,
                height: 64.w,
                decoration: BoxDecoration(
                  color: const Color(0xFFE9EEDF),
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Icon(
                  Icons.air_rounded,
                  size: 26.sp,
                  color: ZemyoraColors.forestGreen,
                ),
              ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14.5.sp,
                      fontWeight: FontWeight.w700,
                      color: ZemyoraColors.headingDark,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      color: ZemyoraColors.mutedText,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    duration,
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                      color: ZemyoraColors.headingDark,
                    ),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: onStart,
              style: ElevatedButton.styleFrom(
                backgroundColor: ZemyoraColors.forestGreen,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18.r),
                ),
              ),
              child: const Text('Start'),
            ),
          ],
        ),
      ),
    );
  }
}
