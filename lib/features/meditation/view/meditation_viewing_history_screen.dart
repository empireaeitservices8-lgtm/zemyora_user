import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/meditation/model/meditation_models.dart';
import 'package:zemyora/features/meditation/view/meditation_recording_details_screen.dart';
import 'package:zemyora/features/meditation/view/recorded_meditation_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Meditation Viewing History Screen in the Meditation feature.
class MeditationViewingHistoryScreen extends StatelessWidget {
  static const String routeName = '/meditation-viewing-history';

  const MeditationViewingHistoryScreen({super.key});

  String _levelFor(MeditationRecordedItem item) {
    if (item.id == 'mindful_moments') return 'Beginner';
    return 'All levels';
  }

  String _thumbnailFor(MeditationRecordedItem item) {
    if (item.id == 'evening_calm') return 'assets/images/get_started_hero.jpg';
    return 'assets/images/yoga_lotus_seated.jpg';
  }

  String _timeProgressLabel(MeditationRecordedItem item) {
    final totalMins = int.tryParse(
          item.durationLabel.replaceAll(RegExp(r'\D'), ''),
        ) ??
        10;
    final totalSecs = totalMins * 60;
    final elapsedSecs = (totalSecs * item.progress).round().clamp(0, totalSecs);
    String fmt(int secs) {
      final m = (secs ~/ 60).toString().padLeft(2, '0');
      final s = (secs % 60).toString().padLeft(2, '0');
      return '$m:$s';
    }

    return '${fmt(elapsedSecs)} / ${fmt(totalSecs)}';
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final inProgress = MeditationRecordedItem.defaults
        .where((r) => r.progress > 0 && r.progress < 1)
        .toList();
    final finished = MeditationRecordedItem.defaults
        .where((r) => r.progress >= 1)
        .toList();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: ZemyoraBackground(
          child: SafeArea(
            top: false,
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(20.w, 30.spMin, 20.w, 20.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Top bar
                        SizedBox(
                          height: 42.h,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Material(
                                  color: Colors.white.withValues(alpha: 0.94),
                                  shape: const CircleBorder(),
                                  child: InkWell(
                                    onTap: () => Navigator.maybePop(context),
                                    customBorder: const CircleBorder(),
                                    child: SizedBox(
                                      width: 40.w,
                                      height: 40.w,
                                      child: Icon(
                                        Icons.arrow_back_rounded,
                                        size: 20.sp,
                                        color: ZemyoraColors.headingDark,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Text(
                                'Viewing history',
                                style: TextStyle(
                                  fontSize: 17.sp,
                                  fontWeight: FontWeight.w700,
                                  color: ZemyoraColors.headingDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 18.h),

                        Text(
                          'Your meditation practice',
                          style: TextStyle(
                            fontSize: 16.5.sp,
                            fontWeight: FontWeight.w800,
                            color: ZemyoraColors.headingDark,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'Resume or replay your previous sessions.',
                          style: TextStyle(
                            fontSize: 11.5.sp,
                            color: ZemyoraColors.mutedText,
                          ),
                        ),
                        SizedBox(height: 20.h),

                        // In progress
                        Text(
                          'In progress',
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w700,
                            color: ZemyoraColors.headingDark,
                          ),
                        ),
                        SizedBox(height: 10.h),
                        ...inProgress.map(
                          (item) => Padding(
                            padding: EdgeInsets.only(bottom: 12.h),
                            child: _HistorySessionCard(
                              title: item.title,
                              metaLabel:
                                  '${item.durationLabel} · ${_levelFor(item)}',
                              progress: item.progress,
                              timeLabel: _timeProgressLabel(item),
                              actionLabel: 'Resume',
                              imageAsset: _thumbnailFor(item),
                              onTap: () {
                                Navigator.of(context).pushNamed(
                                  MeditationRecordingDetailsScreen.routeName,
                                  arguments: item,
                                );
                              },
                            ),
                          ),
                        ),
                        SizedBox(height: 12.h),

                        // Finished
                        Text(
                          'Finished',
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w700,
                            color: ZemyoraColors.headingDark,
                          ),
                        ),
                        SizedBox(height: 10.h),
                        ...finished.map(
                          (item) => Padding(
                            padding: EdgeInsets.only(bottom: 12.h),
                            child: _HistorySessionCard(
                              title: item.title,
                              metaLabel:
                                  '${item.durationLabel} · ${_levelFor(item)}',
                              progress: item.progress,
                              timeLabel: _timeProgressLabel(item),
                              actionLabel: 'Watch again',
                              imageAsset: _thumbnailFor(item),
                              onTap: () {
                                Navigator.of(context).pushNamed(
                                  MeditationRecordingDetailsScreen.routeName,
                                  arguments: item,
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Bottom Explore recordings CTA
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    20.w,
                    8.h,
                    20.w,
                    bottomInset > 0 ? 12.h : 20.h,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: 54.h,
                    child: Material(
                      color: ZemyoraColors.forestGreen,
                      borderRadius: BorderRadius.circular(28.r),
                      child: InkWell(
                        onTap: () {
                          Navigator.of(context)
                              .pushNamed(RecordedMeditationScreen.routeName);
                        },
                        borderRadius: BorderRadius.circular(28.r),
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 24.w),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Text(
                                'Explore recordings',
                                style: TextStyle(
                                  fontSize: 14.5.sp,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              Align(
                                alignment: Alignment.centerRight,
                                child: Icon(
                                  Icons.arrow_forward_rounded,
                                  color: Colors.white,
                                  size: 20.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HistorySessionCard extends StatelessWidget {
  final String title;
  final String metaLabel;
  final double progress;
  final String timeLabel;
  final String actionLabel;
  final String imageAsset;
  final VoidCallback onTap;

  const _HistorySessionCard({
    required this.title,
    required this.metaLabel,
    required this.progress,
    required this.timeLabel,
    required this.actionLabel,
    required this.imageAsset,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFFAF9F4).withValues(alpha: 0.90),
      borderRadius: BorderRadius.circular(22.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22.r),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22.r),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.92),
              width: 1.1,
            ),
          ),
          child: Row(
            children: [
              // Thumbnail with centered circular play icon
              SizedBox(
                width: 92.w,
                height: 92.w,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16.r),
                      child: Image.asset(
                        imageAsset,
                        width: 92.w,
                        height: 92.w,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Container(
                      width: 34.w,
                      height: 34.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.92),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.play_arrow_outlined,
                        size: 20.sp,
                        color: ZemyoraColors.headingDark,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 14.w),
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
                    SizedBox(height: 3.h),
                    Text(
                      metaLabel,
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: ZemyoraColors.mutedText,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4.r),
                      child: LinearProgressIndicator(
                        value: progress.clamp(0.0, 1.0),
                        minHeight: 4.5.h,
                        backgroundColor: const Color(0xFFDDE3D7),
                        color: ZemyoraColors.forestGreen,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      timeLabel,
                      style: TextStyle(
                        fontSize: 10.5.sp,
                        color: ZemyoraColors.mutedText,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        actionLabel,
                        style: TextStyle(
                          fontSize: 11.5.sp,
                          fontWeight: FontWeight.w700,
                          color: ZemyoraColors.forestGreen,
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
