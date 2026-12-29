import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/meditation/model/meditation_models.dart';
import 'package:zemyora/features/meditation/view/meditation_player_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Meditation Recording Details Screen in the Meditation feature.
class MeditationRecordingDetailsScreen extends StatelessWidget {
  static const String routeName = '/meditation-recording-details';

  final MeditationRecordedItem recording;

  const MeditationRecordingDetailsScreen({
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
              const ZemyoraPageHeader(title: 'Recording details'),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                  children: [
                    Container(
                      height: 185.h,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22.r),
                        gradient: const LinearGradient(
                          colors: [Color(0xFF4B6D56), Color(0xFF83A486)],
                        ),
                      ),
                      child: Center(
                        child: Icon(
                          Icons.play_circle_fill_rounded,
                          size: 64.sp,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      recording.title,
                      style: TextStyle(
                        fontSize: 22.sp,
                        fontWeight: FontWeight.w800,
                        color: ZemyoraColors.headingDark,
                      ),
                    ),
                    Text(
                      '${recording.durationLabel} • ${recording.category}',
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: ZemyoraColors.mutedText,
                      ),
                    ),
                    SizedBox(height: 14.h),
                    ZemyoraCard(
                      child: Row(
                        children: [
                          const CircleAvatar(
                            backgroundColor: Color(0xFFE9EEDF),
                            child: Icon(
                              Icons.person_rounded,
                              color: ZemyoraColors.forestGreen,
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  recording.instructor,
                                  style: TextStyle(
                                    fontSize: 14.5.sp,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  'Meditation instructor',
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
                    ),
                    SizedBox(height: 16.h),
                    const ZemyoraSectionTitle(title: 'About this practice'),
                    SizedBox(height: 8.h),
                    Text(
                      recording.description,
                      style: TextStyle(
                        fontSize: 13.5.sp,
                        height: 1.45,
                        color: ZemyoraColors.bodyDark,
                      ),
                    ),
                    SizedBox(height: 14.h),
                    const ZemyoraCard(
                      child: Row(
                        children: [
                          Icon(
                            Icons.spa_outlined,
                            color: ZemyoraColors.forestGreen,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Before you begin: find a comfortable, quiet space.',
                            ),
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
                  label: 'Start meditation',
                  onPressed: () {
                    Navigator.of(context).pushNamed(
                      MeditationPlayerScreen.routeName,
                      arguments: recording,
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
