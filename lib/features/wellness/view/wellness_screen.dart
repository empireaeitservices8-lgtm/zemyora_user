import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/my_appointments/view/treatment_plan_screen.dart';
import 'package:zemyora/features/wellness/view/daily_routine_screen.dart';
import 'package:zemyora/features/wellness/view/my_programme_screen.dart';
import 'package:zemyora/features/wellness/view/personalised_diet_plan_screen.dart';
import 'package:zemyora/features/wellness/view/prakriti_assessment_intro_screen.dart';
import 'package:zemyora/features/wellness/view/weekly_wellness_report_screen.dart';
import 'package:zemyora/features/wellness/view/wellness_progress_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Wellness Screen in the Wellness & Prakriti feature.
class WellnessScreen extends StatelessWidget {
  const WellnessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final careItems = <_WellnessCareItem>[
      _WellnessCareItem(
        icon: Icons.eco_outlined,
        title: 'Prakriti assessment',
        subtitle: 'Know your constitution',
        onTap: () => Navigator.of(context)
            .pushNamed(PrakritiAssessmentIntroScreen.routeName),
      ),
      _WellnessCareItem(
        icon: Icons.restaurant_outlined,
        title: 'Diet plan',
        subtitle: 'Personalised meals',
        onTap: () => Navigator.of(context)
            .pushNamed(PersonalisedDietPlanScreen.routeName),
      ),
      _WellnessCareItem(
        icon: Icons.wb_sunny_outlined,
        title: 'Daily routine',
        subtitle: 'Lifestyle guidance',
        onTap: () =>
            Navigator.of(context).pushNamed(DailyRoutineScreen.routeName),
      ),
      _WellnessCareItem(
        icon: Icons.show_chart_rounded,
        title: 'Wellness progress',
        subtitle: 'Track your activity',
        onTap: () =>
            Navigator.of(context).pushNamed(WellnessProgressScreen.routeName),
      ),
      _WellnessCareItem(
        icon: Icons.favorite_border_rounded,
        title: 'Treatment plan',
        subtitle: 'Doctor-supervised care',
        onTap: () =>
            Navigator.of(context).pushNamed(TreatmentPlanScreen.routeName),
      ),
      _WellnessCareItem(
        icon: Icons.description_outlined,
        title: 'Weekly reports',
        subtitle: 'Your wellness summary',
        onTap: () => Navigator.of(context)
            .pushNamed(WeeklyWellnessReportScreen.routeName),
      ),
    ];

    return ZemyoraBackground(
      child: SafeArea(
        top: false,
        bottom: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.fromLTRB(20.w, 30.spMin, 20.w, 112.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              Text(
                'Wellness',
                style: TextStyle(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.w800,
                  color: ZemyoraColors.headingDark,
                  letterSpacing: -0.4,
                ),
              ),
              SizedBox(height: 18.h),

              // Hero card with floating dark green journey overlay
              ClipRRect(
                borderRadius: BorderRadius.circular(24.r),
                child: SizedBox(
                  width: double.infinity,
                  height: 232.h,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        'assets/images/get_started_hero.jpg',
                        fit: BoxFit.cover,
                        alignment: const Alignment(0, -0.35),
                      ),
                      Positioned(
                        left: 10.w,
                        right: 10.w,
                        bottom: 10.h,
                        child: Container(
                          padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 14.h),
                          decoration: BoxDecoration(
                            color: const Color(0xFF284132)
                                .withValues(alpha: 0.93),
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Your wellness journey',
                                style: TextStyle(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                '7-Day Gentle Wellness Journey',
                                style: TextStyle(
                                  fontSize: 11.5.sp,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.white.withValues(alpha: 0.84),
                                ),
                              ),
                              SizedBox(height: 12.h),
                              Material(
                                color: const Color(0xFFF3F5EC),
                                borderRadius: BorderRadius.circular(22.r),
                                child: InkWell(
                                  onTap: () {
                                    Navigator.of(context)
                                        .pushNamed(MyProgrammeScreen.routeName);
                                  },
                                  borderRadius: BorderRadius.circular(22.r),
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 22.w,
                                      vertical: 9.h,
                                    ),
                                    child: Text(
                                      'Continue programme',
                                      style: TextStyle(
                                        fontSize: 11.5.sp,
                                        fontWeight: FontWeight.w700,
                                        color: ZemyoraColors.headingDark,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 22.h),

              // Section heading
              Text(
                'Your wellness care',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w800,
                  color: ZemyoraColors.headingDark,
                ),
              ),
              SizedBox(height: 14.h),

              // 2x3 Wellness care grid
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                itemCount: careItems.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12.w,
                  mainAxisSpacing: 12.h,
                  childAspectRatio: 1.24,
                ),
                itemBuilder: (context, index) {
                  return _WellnessCareCard(item: careItems[index]);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WellnessCareItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _WellnessCareItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
}

class _WellnessCareCard extends StatelessWidget {
  final _WellnessCareItem item;

  const _WellnessCareCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFFAF9F4).withValues(alpha: 0.90),
      borderRadius: BorderRadius.circular(20.r),
      child: InkWell(
        onTap: item.onTap,
        borderRadius: BorderRadius.circular(20.r),
        child: Container(
          padding: EdgeInsets.all(15.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.92),
              width: 1.1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 40.w,
                    height: 40.w,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2ECD6),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      item.icon,
                      size: 20.sp,
                      color: ZemyoraColors.forestGreen,
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 18.sp,
                    color: ZemyoraColors.mutedText,
                  ),
                ],
              ),
              const Spacer(),
              Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5.sp,
                  fontWeight: FontWeight.w700,
                  color: ZemyoraColors.headingDark,
                ),
              ),
              SizedBox(height: 3.h),
              Text(
                item.subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.sp,
                  color: ZemyoraColors.mutedText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
