import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/meditation/model/meditation_models.dart';
import 'package:zemyora/features/meditation/view/live_meditation_screen.dart';
import 'package:zemyora/features/meditation/view/meditation_recording_details_screen.dart';
import 'package:zemyora/features/meditation/view/meditation_session_details_screen.dart';
import 'package:zemyora/features/meditation/view/meditation_viewing_history_screen.dart';
import 'package:zemyora/features/meditation/view/my_meditation_sessions_screen.dart';
import 'package:zemyora/features/meditation/view/recorded_meditation_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

class MeditationHomeScreen extends StatelessWidget {
  static const String routeName = '/meditation-home';

  const MeditationHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final nextSession = MeditationLiveSessionItem.defaults.first;
    final recommended = MeditationRecordedItem.defaults.first;

    return Scaffold(
      body: ZemyoraBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ZemyoraPageHeader(title: 'Meditation'),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                  children: [
                    Container(
                      height: 175.h,
                      padding: EdgeInsets.all(18.w),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22.r),
                        gradient: const LinearGradient(
                          colors: [Color(0xFF3E5F4A), Color(0xFF6B8E76)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            'Find a moment of calm.',
                            style: TextStyle(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'Live and recorded guided meditation',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: Colors.white70,
                            ),
                          ),
                          SizedBox(height: 10.h),
                          ElevatedButton(
                            onPressed: () {
                              Navigator.of(context).pushNamed(
                                MyMeditationSessionsScreen.routeName,
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: ZemyoraColors.headingDark,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20.r),
                              ),
                            ),
                            child: Text(
                              'My meditation',
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 18.h),
                    const ZemyoraSectionTitle(title: 'Choose your practice'),
                    SizedBox(height: 10.h),
                    Row(
                      children: [
                        Expanded(
                          child: ZemyoraCard(
                            onTap: () {
                              Navigator.of(context)
                                  .pushNamed(LiveMeditationScreen.routeName);
                            },
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.videocam_outlined,
                                  color: ZemyoraColors.forestGreen,
                                  size: 24.sp,
                                ),
                                SizedBox(height: 8.h),
                                Text(
                                  'Live meditation',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w700,
                                    color: ZemyoraColors.headingDark,
                                  ),
                                ),
                                Text(
                                  'Guided sessions',
                                  style: TextStyle(
                                    fontSize: 11.5.sp,
                                    color: ZemyoraColors.mutedText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: ZemyoraCard(
                            onTap: () {
                              Navigator.of(context).pushNamed(
                                RecordedMeditationScreen.routeName,
                              );
                            },
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.play_circle_outline_rounded,
                                  color: ZemyoraColors.forestGreen,
                                  size: 24.sp,
                                ),
                                SizedBox(height: 8.h),
                                Text(
                                  'Recorded sessions',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w700,
                                    color: ZemyoraColors.headingDark,
                                  ),
                                ),
                                Text(
                                  'Anytime meditation',
                                  style: TextStyle(
                                    fontSize: 11.5.sp,
                                    color: ZemyoraColors.mutedText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 18.h),
                    ZemyoraSectionTitle(
                      title: 'Your next session',
                      trailing: TextButton(
                        onPressed: () {
                          Navigator.of(context)
                              .pushNamed(MyMeditationSessionsScreen.routeName);
                        },
                        child: const Text('My sessions'),
                      ),
                    ),
                    ZemyoraCard(
                      onTap: () {
                        Navigator.of(context).pushNamed(
                          MeditationSessionDetailsScreen.routeName,
                          arguments: nextSession,
                        );
                      },
                      child: Row(
                        children: [
                          Container(
                            width: 48.w,
                            height: 48.w,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE9EEDF),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Icon(
                              Icons.spa_rounded,
                              color: ZemyoraColors.forestGreen,
                              size: 24.sp,
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  nextSession.title,
                                  style: TextStyle(
                                    fontSize: 14.5.sp,
                                    fontWeight: FontWeight.w700,
                                    color: ZemyoraColors.headingDark,
                                  ),
                                ),
                                Text(
                                  '${nextSession.instructor} • ${nextSession.dateLabel}',
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: ZemyoraColors.mutedText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded),
                        ],
                      ),
                    ),
                    SizedBox(height: 18.h),
                    const ZemyoraSectionTitle(title: 'Recommended for you'),
                    SizedBox(height: 8.h),
                    ZemyoraCard(
                      onTap: () {
                        Navigator.of(context).pushNamed(
                          MeditationRecordingDetailsScreen.routeName,
                          arguments: recommended,
                        );
                      },
                      child: Row(
                        children: [
                          Container(
                            width: 48.w,
                            height: 48.w,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE9EEDF),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Icon(
                              Icons.play_arrow_rounded,
                              color: ZemyoraColors.forestGreen,
                              size: 26.sp,
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  recommended.title,
                                  style: TextStyle(
                                    fontSize: 14.5.sp,
                                    fontWeight: FontWeight.w700,
                                    color: ZemyoraColors.headingDark,
                                  ),
                                ),
                                Text(
                                  '${recommended.durationLabel} • ${recommended.category}',
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: ZemyoraColors.mutedText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.play_circle_outline_rounded),
                        ],
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Center(
                      child: TextButton(
                        onPressed: () {
                          Navigator.of(context).pushNamed(
                            MeditationViewingHistoryScreen.routeName,
                          );
                        },
                        child: Text(
                          'Viewing history',
                          style: TextStyle(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w700,
                            color: ZemyoraColors.forestGreen,
                          ),
                        ),
                      ),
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
