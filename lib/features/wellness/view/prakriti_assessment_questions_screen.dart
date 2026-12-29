import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/wellness/view/prakriti_assessment_result_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Prakriti Assessment Questions Screen in the Wellness & Prakriti feature.
class PrakritiAssessmentQuestionsScreen extends StatefulWidget {
  static const String routeName = '/prakriti-assessment-questions';

  const PrakritiAssessmentQuestionsScreen({super.key});

  @override
  State<PrakritiAssessmentQuestionsScreen> createState() =>
      _PrakritiAssessmentQuestionsScreenState();
}

class _PrakritiAssessmentQuestionsScreenState
    extends State<PrakritiAssessmentQuestionsScreen> {
  int _q1 = 0;
  int _q2 = 1;
  int _q3 = 0;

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

                        Text(
                          'Tell us about yourself',
                          style: TextStyle(
                            fontSize: 22.sp,
                            fontWeight: FontWeight.w800,
                            color: ZemyoraColors.headingDark,
                            letterSpacing: -0.3,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'Choose one answer for each question.',
                          style: TextStyle(
                            fontSize: 11.5.sp,
                            color: ZemyoraColors.mutedText,
                          ),
                        ),
                        SizedBox(height: 18.h),

                        _QuestionCard(
                          question: '1. How is your usual energy?',
                          options: const [
                            'Changes throughout the day',
                            'Usually steady',
                            'Slow to get going',
                          ],
                          selected: _q1,
                          onSelect: (v) => setState(() => _q1 = v),
                        ),
                        SizedBox(height: 14.h),

                        _QuestionCard(
                          question: '2. How is your usual appetite?',
                          options: const [
                            'Varies from day to day',
                            'Fairly regular',
                            'Often less noticeable',
                          ],
                          selected: _q2,
                          onSelect: (v) => setState(() => _q2 = v),
                        ),
                        SizedBox(height: 14.h),

                        _QuestionCard(
                          question: '3. How is your usual sleep?',
                          options: const [
                            'Light or easily interrupted',
                            'Moderate',
                            'Deep and restful',
                          ],
                          selected: _q3,
                          onSelect: (v) => setState(() => _q3 = v),
                        ),
                        SizedBox(height: 16.h),

                        Text(
                          'Sample questions · final questionnaire set by care team.',
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: ZemyoraColors.mutedText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // View assessment result CTA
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
                          Navigator.of(context).pushReplacementNamed(
                            PrakritiAssessmentResultScreen.routeName,
                          );
                        },
                        borderRadius: BorderRadius.circular(28.r),
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 24.w),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Text(
                                'View assessment result',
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

class _QuestionCard extends StatelessWidget {
  final String question;
  final List<String> options;
  final int selected;
  final ValueChanged<int> onSelect;

  const _QuestionCard({
    required this.question,
    required this.options,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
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
          Text(
            question,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w700,
              color: ZemyoraColors.headingDark,
            ),
          ),
          SizedBox(height: 12.h),
          ...List.generate(options.length, (i) {
            final isSelected = i == selected;
            return Padding(
              padding: EdgeInsets.only(bottom: i == options.length - 1 ? 0 : 8.h),
              child: GestureDetector(
                onTap: () => onSelect(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 11.h,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFFD9E7D0)
                        : Colors.white.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(24.r),
                    border: Border.all(
                      color: isSelected
                          ? ZemyoraColors.forestGreen
                          : const Color(0xFFE5E8DF),
                      width: isSelected ? 1.1 : 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 18.w,
                        height: 18.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected
                                ? ZemyoraColors.forestGreen
                                : ZemyoraColors.inactiveDot,
                            width: 1.5,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: isSelected
                            ? Container(
                                width: 8.w,
                                height: 8.w,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: ZemyoraColors.forestGreen,
                                ),
                              )
                            : null,
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          options[i],
                          style: TextStyle(
                            fontSize: 12.5.sp,
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w400,
                            color: ZemyoraColors.headingDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
