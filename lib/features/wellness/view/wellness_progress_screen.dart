import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/wellness/view/log_weight_screen.dart';
import 'package:zemyora/features/wellness/view/programme_progress_screen.dart';
import 'package:zemyora/features/wellness/view/weekly_wellness_report_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

class WellnessProgressScreen extends StatefulWidget {
  static const String routeName = '/wellness-progress';

  const WellnessProgressScreen({super.key});

  @override
  State<WellnessProgressScreen> createState() => _WellnessProgressScreenState();
}

class _WellnessProgressScreenState extends State<WellnessProgressScreen> {
  double _currentWeight = 62.1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ZemyoraBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ZemyoraPageHeader(title: 'Wellness progress'),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                  children: [
                    Text(
                      'Your wellness overview',
                      style: TextStyle(
                        fontSize: 22.sp,
                        fontWeight: FontWeight.w800,
                        color: ZemyoraColors.headingDark,
                      ),
                    ),
                    SizedBox(height: 14.h),
                    Row(
                      children: [
                        Expanded(
                          child: ZemyoraCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Current weight',
                                  style: TextStyle(
                                    fontSize: 11.5.sp,
                                    color: ZemyoraColors.mutedText,
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  '${_currentWeight.toStringAsFixed(1)} kg',
                                  style: TextStyle(
                                    fontSize: 20.sp,
                                    fontWeight: FontWeight.w800,
                                    color: ZemyoraColors.headingDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: ZemyoraCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Programme progress',
                                  style: TextStyle(
                                    fontSize: 11.5.sp,
                                    color: ZemyoraColors.mutedText,
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  '29%',
                                  style: TextStyle(
                                    fontSize: 20.sp,
                                    fontWeight: FontWeight.w800,
                                    color: ZemyoraColors.forestGreen,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    const ZemyoraSectionTitle(title: 'Weight history'),
                    SizedBox(height: 8.h),
                    ZemyoraCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Recent entries (kg)',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: ZemyoraColors.mutedText,
                            ),
                          ),
                          SizedBox(height: 12.h),
                          const ZemyoraInfoRow(
                            label: '20 Dec 2026',
                            value: '62.4 kg',
                          ),
                          const ZemyoraInfoRow(
                            label: '22 Dec 2026',
                            value: '62.2 kg',
                          ),
                          ZemyoraInfoRow(
                            label: 'Today',
                            value: '${_currentWeight.toStringAsFixed(1)} kg',
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 12.h),
                    ZemyoraCard(
                      onTap: () async {
                        final updated = await Navigator.of(context)
                            .pushNamed(LogWeightScreen.routeName);
                        if (updated is double && mounted) {
                          setState(() => _currentWeight = updated);
                        }
                      },
                      child: const Row(
                        children: [
                          Icon(
                            Icons.monitor_weight_outlined,
                            color: ZemyoraColors.forestGreen,
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Log weight',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                          Icon(Icons.chevron_right_rounded),
                        ],
                      ),
                    ),
                    SizedBox(height: 10.h),
                    ZemyoraCard(
                      onTap: () {
                        Navigator.of(context)
                            .pushNamed(ProgrammeProgressScreen.routeName);
                      },
                      child: const Row(
                        children: [
                          Icon(
                            Icons.insights_rounded,
                            color: ZemyoraColors.forestGreen,
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Programme progress',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                          Icon(Icons.chevron_right_rounded),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                child: ZemyoraPrimaryButton(
                  label: 'View weekly report',
                  onPressed: () {
                    Navigator.of(context)
                        .pushNamed(WeeklyWellnessReportScreen.routeName);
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
