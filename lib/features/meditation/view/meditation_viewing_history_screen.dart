import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/meditation/model/meditation_models.dart';
import 'package:zemyora/features/meditation/view/meditation_recording_details_screen.dart';
import 'package:zemyora/features/meditation/view/recorded_meditation_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

class MeditationViewingHistoryScreen extends StatelessWidget {
  static const String routeName = '/meditation-viewing-history';

  const MeditationViewingHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final inProgress = MeditationRecordedItem.defaults
        .where((r) => r.progress > 0 && r.progress < 1)
        .toList();
    final finished = MeditationRecordedItem.defaults
        .where((r) => r.progress >= 1)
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
                      'Your meditation practice',
                      style: TextStyle(
                        fontSize: 22.sp,
                        fontWeight: FontWeight.w800,
                        color: ZemyoraColors.headingDark,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    const ZemyoraSectionTitle(title: 'In progress'),
                    SizedBox(height: 8.h),
                    ...inProgress.map(
                      (r) => Padding(
                        padding: EdgeInsets.only(bottom: 10.h),
                        child: ZemyoraCard(
                          onTap: () {
                            Navigator.of(context).pushNamed(
                              MeditationRecordingDetailsScreen.routeName,
                              arguments: r,
                            );
                          },
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                r.title,
                                style: TextStyle(
                                  fontSize: 14.5.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                '${r.durationLabel} • ${r.category}',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: ZemyoraColors.mutedText,
                                ),
                              ),
                              SizedBox(height: 8.h),
                              LinearProgressIndicator(
                                value: r.progress,
                                minHeight: 5.h,
                                backgroundColor: const Color(0xFFE3E8DC),
                                color: ZemyoraColors.forestGreen,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 14.h),
                    const ZemyoraSectionTitle(title: 'Finished'),
                    SizedBox(height: 8.h),
                    ...finished.map(
                      (r) => Padding(
                        padding: EdgeInsets.only(bottom: 10.h),
                        child: ZemyoraCard(
                          onTap: () {
                            Navigator.of(context).pushNamed(
                              MeditationRecordingDetailsScreen.routeName,
                              arguments: r,
                            );
                          },
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      r.title,
                                      style: TextStyle(
                                        fontSize: 14.5.sp,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      '${r.durationLabel} • ${r.category}',
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: ZemyoraColors.mutedText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Text(
                                'Watch again',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: ZemyoraColors.forestGreen,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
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
                        .pushNamed(RecordedMeditationScreen.routeName);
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
