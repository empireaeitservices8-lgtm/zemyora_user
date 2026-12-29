import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/wellness/view/prakriti_assessment_result_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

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
    return Scaffold(
      body: ZemyoraBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ZemyoraPageHeader(title: 'Prakriti assessment'),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                  children: [
                    Text(
                      'Tell us about yourself',
                      style: TextStyle(
                        fontSize: 22.sp,
                        fontWeight: FontWeight.w800,
                        color: ZemyoraColors.headingDark,
                      ),
                    ),
                    SizedBox(height: 14.h),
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
                    SizedBox(height: 12.h),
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
                    SizedBox(height: 12.h),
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
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                child: ZemyoraPrimaryButton(
                  label: 'View assessment result',
                  onPressed: () {
                    Navigator.of(context).pushReplacementNamed(
                      PrakritiAssessmentResultScreen.routeName,
                    );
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
    return ZemyoraCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            question,
            style: TextStyle(
              fontSize: 14.5.sp,
              fontWeight: FontWeight.w700,
              color: ZemyoraColors.headingDark,
            ),
          ),
          SizedBox(height: 8.h),
          ...List.generate(options.length, (i) {
            return RadioListTile<int>(
              value: i,
              groupValue: selected,
              activeColor: ZemyoraColors.forestGreen,
              contentPadding: EdgeInsets.zero,
              title: Text(
                options[i],
                style: TextStyle(fontSize: 13.sp),
              ),
              onChanged: (v) {
                if (v != null) onSelect(v);
              },
            );
          }),
        ],
      ),
    );
  }
}
