import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/wellness/view/prakriti_assessment_questions_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

class PrakritiAssessmentIntroScreen extends StatelessWidget {
  static const String routeName = '/prakriti-assessment-intro';

  const PrakritiAssessmentIntroScreen({super.key});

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
                    ZemyoraCard(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 22.h,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: const [
                          _DoshaCircle(label: 'Vata', icon: Icons.air_rounded),
                          _DoshaCircle(
                            label: 'Pitta',
                            icon: Icons.wb_sunny_outlined,
                          ),
                          _DoshaCircle(
                            label: 'Kapha',
                            icon: Icons.water_drop_outlined,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 18.h),
                    Text(
                      'Discover your Prakriti',
                      style: TextStyle(
                        fontSize: 22.sp,
                        fontWeight: FontWeight.w800,
                        color: ZemyoraColors.headingDark,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      'A quick look at your natural mind-body constitution.',
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: ZemyoraColors.mutedText,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    const ZemyoraSectionTitle(title: 'Before you begin'),
                    SizedBox(height: 8.h),
                    const ZemyoraCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '• Answer a few simple questions',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          SizedBox(height: 8),
                          Text(
                            '• Take your time with each choice',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          SizedBox(height: 8),
                          Text(
                            '• For wellness awareness, not medical diagnosis',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                child: ZemyoraPrimaryButton(
                  label: 'Start assessment',
                  onPressed: () {
                    Navigator.of(context).pushNamed(
                      PrakritiAssessmentQuestionsScreen.routeName,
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

class _DoshaCircle extends StatelessWidget {
  final String label;
  final IconData icon;

  const _DoshaCircle({
    required this.label,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: 26.r,
          backgroundColor: const Color(0xFFE9EEDF),
          child: Icon(icon, color: ZemyoraColors.forestGreen),
        ),
        SizedBox(height: 6.h),
        Text(
          label,
          style: TextStyle(
            fontSize: 12.5.sp,
            fontWeight: FontWeight.w700,
            color: ZemyoraColors.headingDark,
          ),
        ),
      ],
    );
  }
}
