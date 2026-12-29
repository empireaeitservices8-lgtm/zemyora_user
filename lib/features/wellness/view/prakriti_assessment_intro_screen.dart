import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/wellness/view/prakriti_assessment_questions_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Prakriti Assessment Intro Screen in the Wellness & Prakriti feature.
class PrakritiAssessmentIntroScreen extends StatelessWidget {
  static const String routeName = '/prakriti-assessment-intro';

  const PrakritiAssessmentIntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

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
                                'Prakriti assessment',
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

                        // Dosha showcase card
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.fromLTRB(18.w, 34.h, 18.w, 24.h),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDCE8D5),
                            borderRadius: BorderRadius.circular(24.r),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                children: const [
                                  _DoshaCircle(
                                    label: 'Vata',
                                    icon: Icons.eco_outlined,
                                    circleColor: Color(0xFFF2F3E4),
                                  ),
                                  _DoshaCircle(
                                    label: 'Pitta',
                                    icon: Icons.wb_sunny_outlined,
                                    circleColor: Color(0xFFF6E4D8),
                                  ),
                                  _DoshaCircle(
                                    label: 'Kapha',
                                    icon: Icons.favorite_border_rounded,
                                    circleColor: Color(0xFFEDF0E1),
                                  ),
                                ],
                              ),
                              SizedBox(height: 26.h),
                              Text(
                                'Traditional Ayurvedic constitution',
                                style: TextStyle(
                                  fontSize: 11.5.sp,
                                  fontWeight: FontWeight.w500,
                                  color: ZemyoraColors.forestGreen,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 24.h),

                        // Heading & subtitle
                        Text(
                          'Discover your Prakriti',
                          style: TextStyle(
                            fontSize: 22.sp,
                            fontWeight: FontWeight.w800,
                            color: ZemyoraColors.headingDark,
                            letterSpacing: -0.3,
                          ),
                        ),
                        SizedBox(height: 6.h),
                        Text(
                          'A questionnaire about your usual characteristics.',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: ZemyoraColors.mutedText,
                          ),
                        ),
                        SizedBox(height: 24.h),

                        // Before you begin
                        Text(
                          'Before you begin',
                          style: TextStyle(
                            fontSize: 15.5.sp,
                            fontWeight: FontWeight.w800,
                            color: ZemyoraColors.headingDark,
                          ),
                        ),
                        SizedBox(height: 12.h),
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(18.w),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFAF9F4)
                                .withValues(alpha: 0.90),
                            borderRadius: BorderRadius.circular(22.r),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.92),
                              width: 1.1,
                            ),
                          ),
                          child: Column(
                            children: [
                              const _GuidelineRow(
                                icon: Icons.description_outlined,
                                title: 'Answer a few questions',
                                subtitle:
                                    'Choose what best describes your usual self.',
                              ),
                              SizedBox(height: 18.h),
                              const _GuidelineRow(
                                icon: Icons.schedule_rounded,
                                title: 'Take your time',
                                subtitle:
                                    'There are no right or wrong answers.',
                              ),
                              SizedBox(height: 18.h),
                              const _GuidelineRow(
                                icon: Icons.verified_user_outlined,
                                title: 'For wellness awareness',
                                subtitle: 'This is not a medical diagnosis.',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Start assessment CTA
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
                          Navigator.of(context).pushNamed(
                            PrakritiAssessmentQuestionsScreen.routeName,
                          );
                        },
                        borderRadius: BorderRadius.circular(28.r),
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 24.w),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Text(
                                'Start assessment',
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

class _DoshaCircle extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color circleColor;

  const _DoshaCircle({
    required this.label,
    required this.icon,
    required this.circleColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 78.w,
          height: 78.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: circleColor,
          ),
          alignment: Alignment.center,
          child: Icon(
            icon,
            size: 24.sp,
            color: ZemyoraColors.forestGreen,
          ),
        ),
        SizedBox(height: 12.h),
        Text(
          label,
          style: TextStyle(
            fontSize: 13.5.sp,
            fontWeight: FontWeight.w700,
            color: ZemyoraColors.headingDark,
          ),
        ),
      ],
    );
  }
}

class _GuidelineRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _GuidelineRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 2.h),
          child: Icon(
            icon,
            size: 22.sp,
            color: ZemyoraColors.forestGreen,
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
                  fontSize: 13.5.sp,
                  fontWeight: FontWeight.w700,
                  color: ZemyoraColors.headingDark,
                ),
              ),
              SizedBox(height: 3.h),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 11.5.sp,
                  color: ZemyoraColors.mutedText,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
