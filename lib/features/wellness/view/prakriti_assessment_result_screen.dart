import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/doc/view/doc_screen.dart';
import 'package:zemyora/features/wellness/model/prakriti_model.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Prakriti Assessment Result Screen in the Wellness & Prakriti feature.
/// Displays the computed Prakriti result returned by POST /api/v1/health-records/prakriti/assessments/.
class PrakritiAssessmentResultScreen extends StatelessWidget {
  static const String routeName = '/prakriti-assessment-result';

  const PrakritiAssessmentResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final arg = ModalRoute.of(context)?.settings.arguments;
    final result = arg is PrakritiAssessmentResultModel ? arg : null;
    final prakritiLabel = result?.displayPrakriti ?? 'Vata–Pitta';
    final summaryText = (result != null && result.summary.isNotEmpty)
        ? result.summary
        : 'Discuss the result with your Ayurveda doctor.';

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
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                20.w,
                30.spMin,
                20.w,
                bottomInset > 0 ? 12.h : 20.h,
              ),
              child: Column(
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
                          'Assessment result',
                          style: TextStyle(
                            fontSize: 17.sp,
                            fontWeight: FontWeight.w700,
                            color: ZemyoraColors.headingDark,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),

                  // Concentric leaf badge
                  Container(
                    width: 122.w,
                    height: 122.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: ZemyoraColors.sageRing.withValues(alpha: 0.72),
                    ),
                    alignment: Alignment.center,
                    child: Container(
                      width: 92.w,
                      height: 92.w,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: ZemyoraColors.outerBadgeRing,
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.eco_outlined,
                        size: 40.sp,
                        color: ZemyoraColors.forestGreen,
                      ),
                    ),
                  ),
                  SizedBox(height: 18.h),

                  Text(
                    'Your assessment is complete',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w800,
                      color: ZemyoraColors.headingDark,
                      letterSpacing: -0.3,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    'Illustrative result · Not a diagnosis',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      color: ZemyoraColors.mutedText,
                    ),
                  ),
                  SizedBox(height: 22.h),

                  // Suggested Prakriti card
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 22.h,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFAF9F4).withValues(alpha: 0.90),
                      borderRadius: BorderRadius.circular(22.r),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.92),
                        width: 1.1,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Your suggested Prakriti',
                          style: TextStyle(
                            fontSize: 11.5.sp,
                            color: ZemyoraColors.mutedText,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          prakritiLabel,
                          style: TextStyle(
                            fontSize: 25.sp,
                            fontWeight: FontWeight.w800,
                            color: ZemyoraColors.forestGreen,
                            letterSpacing: -0.3,
                          ),
                        ),
                        SizedBox(height: 6.h),
                        Text(
                          'Traditional constitution grouping',
                          style: TextStyle(
                            fontSize: 11.5.sp,
                            color: ZemyoraColors.mutedText,
                          ),
                        ),
                        SizedBox(height: 16.h),
                        Text(
                          summaryText,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: ZemyoraColors.mutedText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 14.h),

                  // What happens next card
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(18.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFAF9F4).withValues(alpha: 0.90),
                      borderRadius: BorderRadius.circular(22.r),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.92),
                        width: 1.1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.verified_user_outlined,
                              size: 20.sp,
                              color: ZemyoraColors.forestGreen,
                            ),
                            SizedBox(width: 10.w),
                            Text(
                              'What happens next?',
                              style: TextStyle(
                                fontSize: 13.5.sp,
                                fontWeight: FontWeight.w700,
                                color: ZemyoraColors.headingDark,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10.h),
                        Text(
                          'Your care team can review your responses\nand tailor your wellness programme.',
                          style: TextStyle(
                            fontSize: 11.5.sp,
                            color: ZemyoraColors.mutedText,
                            height: 1.55,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),

                  // Consult a doctor CTA
                  SizedBox(
                    width: double.infinity,
                    height: 54.h,
                    child: Material(
                      color: ZemyoraColors.forestGreen,
                      borderRadius: BorderRadius.circular(28.r),
                      child: InkWell(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const Scaffold(
                                backgroundColor: Colors.transparent,
                                body: DocScreen(),
                              ),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(28.r),
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 24.w),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Text(
                                'Consult a doctor',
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
                  SizedBox(height: 12.h),

                  // Back to wellness button
                  SizedBox(
                    width: double.infinity,
                    height: 50.h,
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context)
                          .popUntil((route) => route.isFirst),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                          color: ZemyoraColors.forestGreen,
                          width: 1.1,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(26.r),
                        ),
                      ),
                      child: Text(
                        'Back to wellness',
                        style: TextStyle(
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.w700,
                          color: ZemyoraColors.headingDark,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
