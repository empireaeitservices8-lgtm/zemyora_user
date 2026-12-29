import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/yoga/model/yoga_booking_models.dart';
import 'package:zemyora/features/yoga/view/recorded_yoga_classes_screen.dart';
import 'package:zemyora/features/yoga/view/yoga_recording_details_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Yoga Viewing History Screen in the Yoga feature.
class YogaViewingHistoryScreen extends StatelessWidget {
  static const String routeName = '/yoga-viewing-history';

  const YogaViewingHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final inProgress = YogaRecordedClassItem.defaults
        .where((r) => r.progress > 0 && r.progress < 1.0)
        .toList();
    final finished = YogaRecordedClassItem.defaults
        .where((r) => r.progress >= 1.0)
        .toList();

    return Scaffold(
      body: ZemyoraBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ZemyoraPageHeader(title: 'Viewing history'),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                  children: [
                    Text(
                      'Continue your practice',
                      style: TextStyle(
                        fontSize: 22.sp,
                        fontWeight: FontWeight.w800,
                        color: ZemyoraColors.headingDark,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'Your recorded class progress is saved here.',
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: ZemyoraColors.mutedText,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    const ZemyoraSectionTitle(title: 'In progress'),
                    SizedBox(height: 8.h),
                    ...inProgress.map(
                      (r) => _HistoryCard(item: r, actionLabel: 'Resume'),
                    ),
                    SizedBox(height: 14.h),
                    const ZemyoraSectionTitle(title: 'Finished'),
                    SizedBox(height: 8.h),
                    ...finished.map(
                      (r) => _HistoryCard(item: r, actionLabel: 'Watch again'),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                child: ZemyoraPrimaryButton(
                  label: 'Explore recordings',
                  onPressed: () {
                    Navigator.of(context)
                        .pushNamed(RecordedYogaClassesScreen.routeName);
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

class _HistoryCard extends StatelessWidget {
  final YogaRecordedClassItem item;
  final String actionLabel;

  const _HistoryCard({
    required this.item,
    required this.actionLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: ZemyoraCard(
        onTap: () {
          Navigator.of(context).pushNamed(
            YogaRecordingDetailsScreen.routeName,
            arguments: item,
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48.w,
                  height: 48.w,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE9EEDF),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Icon(
                    Icons.play_circle_outline_rounded,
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
                        item.title,
                        style: TextStyle(
                          fontSize: 14.5.sp,
                          fontWeight: FontWeight.w700,
                          color: ZemyoraColors.headingDark,
                        ),
                      ),
                      Text(
                        '${item.instructor} • ${item.durationLabel}',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: ZemyoraColors.mutedText,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  actionLabel,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: ZemyoraColors.forestGreen,
                  ),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            ClipRRect(
              borderRadius: BorderRadius.circular(6.r),
              child: LinearProgressIndicator(
                value: item.progress,
                minHeight: 5.h,
                backgroundColor: const Color(0xFFE3E8DC),
                color: ZemyoraColors.forestGreen,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
