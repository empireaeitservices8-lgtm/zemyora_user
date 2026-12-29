import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/wellness/view/daily_practice_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Programme Progress Screen in the Wellness & Prakriti feature.
class ProgrammeProgressScreen extends StatelessWidget {
  static const String routeName = '/programme-progress';

  const ProgrammeProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ZemyoraBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ZemyoraPageHeader(title: 'Programme progress'),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                  children: [
                    Text(
                      'Your wellness journey',
                      style: TextStyle(
                        fontSize: 22.sp,
                        fontWeight: FontWeight.w800,
                        color: ZemyoraColors.headingDark,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      '7-Day Gentle Wellness Journey',
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        color: ZemyoraColors.mutedText,
                      ),
                    ),
                    SizedBox(height: 14.h),
                    ZemyoraCard(
                      child: Row(
                        children: [
                          SizedBox(
                            width: 102.w,
                            height: 102.w,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                CircularProgressIndicator(
                                  value: 0.29,
                                  strokeWidth: 9.w,
                                  backgroundColor: const Color(0xFFE3E8DC),
                                  color: ZemyoraColors.forestGreen,
                                ),
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      '29%',
                                      style: TextStyle(
                                        fontSize: 20.sp,
                                        fontWeight: FontWeight.w800,
                                        color: ZemyoraColors.headingDark,
                                      ),
                                    ),
                                    Text(
                                      'Complete',
                                      style: TextStyle(
                                        fontSize: 10.sp,
                                        color: ZemyoraColors.mutedText,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 20.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '2 of 7 days',
                                  style: TextStyle(
                                    fontSize: 15.5.sp,
                                    fontWeight: FontWeight.w800,
                                    color: ZemyoraColors.headingDark,
                                  ),
                                ),
                                Text(
                                  'Completed',
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: ZemyoraColors.mutedText,
                                  ),
                                ),
                                SizedBox(height: 10.h),
                                Text(
                                  '5 days remaining',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w700,
                                    color: ZemyoraColors.headingDark,
                                  ),
                                ),
                                Text(
                                  'Day 3 in progress',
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
                    const ZemyoraSectionTitle(title: 'Daily activity'),
                    SizedBox(height: 8.h),
                    ZemyoraCard(
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: List.generate(7, (i) {
                              final completed = i < 2;
                              final inProgress = i == 2;
                              return Column(
                                children: [
                                  Container(
                                    width: 24.w,
                                    height: 62.h,
                                    decoration: BoxDecoration(
                                      color: completed
                                          ? ZemyoraColors.forestGreen
                                          : const Color(0xFFE9EEDF),
                                      borderRadius: BorderRadius.circular(14.r),
                                      border: inProgress
                                          ? Border.all(
                                              color: ZemyoraColors.forestGreen,
                                              width: 1.5,
                                            )
                                          : null,
                                    ),
                                    alignment: Alignment.center,
                                    child: completed
                                        ? Icon(
                                            Icons.check_rounded,
                                            size: 14.sp,
                                            color: Colors.white,
                                          )
                                        : (inProgress
                                            ? Container(
                                                width: 6.w,
                                                height: 6.w,
                                                decoration: const BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color:
                                                      ZemyoraColors.forestGreen,
                                                ),
                                              )
                                            : null),
                                  ),
                                  SizedBox(height: 6.h),
                                  Text(
                                    'D${i + 1}',
                                    style: TextStyle(
                                      fontSize: 11.sp,
                                      fontWeight: inProgress
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: inProgress
                                          ? ZemyoraColors.headingDark
                                          : ZemyoraColors.mutedText,
                                    ),
                                  ),
                                ],
                              );
                            }),
                          ),
                          SizedBox(height: 12.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _LegendItem(
                                color: ZemyoraColors.forestGreen,
                                label: 'Completed',
                              ),
                              _LegendItem(
                                color: Colors.white,
                                borderColor: ZemyoraColors.forestGreen,
                                label: 'In progress',
                              ),
                              _LegendItem(
                                color: const Color(0xFFE9EEDF),
                                label: 'Upcoming',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 16.h),
                    const ZemyoraSectionTitle(title: 'Practice summary'),
                    SizedBox(height: 8.h),
                    Row(
                      children: [
                        Expanded(
                          child: ZemyoraCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '6 / 21',
                                  style: TextStyle(
                                    fontSize: 20.sp,
                                    fontWeight: FontWeight.w800,
                                    color: ZemyoraColors.headingDark,
                                  ),
                                ),
                                Text(
                                  'Activities completed',
                                  style: TextStyle(
                                    fontSize: 11.5.sp,
                                    color: ZemyoraColors.mutedText,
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
                                  '116 min',
                                  style: TextStyle(
                                    fontSize: 20.sp,
                                    fontWeight: FontWeight.w800,
                                    color: ZemyoraColors.headingDark,
                                  ),
                                ),
                                Text(
                                  'Total practice time',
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
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                child: ZemyoraPrimaryButton(
                  label: 'Continue programme',
                  onPressed: () {
                    Navigator.of(context)
                        .pushNamed(DailyPracticeScreen.routeName);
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

class _LegendItem extends StatelessWidget {
  final Color color;
  final Color? borderColor;
  final String label;

  const _LegendItem({
    required this.color,
    this.borderColor,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8.w,
          height: 8.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
            border: borderColor != null ? Border.all(color: borderColor!) : null,
          ),
        ),
        SizedBox(width: 4.w),
        Text(
          label,
          style: TextStyle(
            fontSize: 10.5.sp,
            color: ZemyoraColors.mutedText,
          ),
        ),
      ],
    );
  }
}
