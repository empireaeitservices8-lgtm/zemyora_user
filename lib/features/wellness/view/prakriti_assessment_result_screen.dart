import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/doc/view/doc_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

class PrakritiAssessmentResultScreen extends StatelessWidget {
  static const String routeName = '/prakriti-assessment-result';

  const PrakritiAssessmentResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ZemyoraBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ZemyoraPageHeader(title: 'Assessment result'),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 20.h),
                  child: Column(
                    children: [
                      const Spacer(),
                      const ZemyoraSuccessIconBadge(icon: Icons.eco_outlined),
                      SizedBox(height: 18.h),
                      Text(
                        'Your assessment is complete',
                        style: TextStyle(
                          fontSize: 21.sp,
                          fontWeight: FontWeight.w800,
                          color: ZemyoraColors.headingDark,
                        ),
                      ),
                      SizedBox(height: 18.h),
                      ZemyoraCard(
                        child: Column(
                          children: [
                            Text(
                              'Your suggested Prakriti',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: ZemyoraColors.mutedText,
                              ),
                            ),
                            SizedBox(height: 6.h),
                            Text(
                              'Vata-Pitta',
                              style: TextStyle(
                                fontSize: 24.sp,
                                fontWeight: FontWeight.w800,
                                color: ZemyoraColors.headingDark,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              'Traditional constitution grouping',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: ZemyoraColors.mutedText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 12.h),
                      const ZemyoraCard(
                        child: Row(
                          children: [
                            Icon(
                              Icons.verified_user_outlined,
                              color: ZemyoraColors.forestGreen,
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'What happens next? Your doctor can review your responses and tailor your wellness programme.',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      ZemyoraPrimaryButton(
                        label: 'Consult a doctor',
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const DocScreen(),
                            ),
                          );
                        },
                      ),
                      SizedBox(height: 10.h),
                      ZemyoraOutlinedButton(
                        label: 'Back to wellness',
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
