import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

class SupportRequestSubmittedScreen extends StatelessWidget {
  static const String routeName = '/support-request-submitted';

  const SupportRequestSubmittedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ZemyoraBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ZemyoraPageHeader(title: 'Support request'),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 20.h),
                  child: Column(
                    children: [
                      const Spacer(),
                      const ZemyoraSuccessIconBadge(),
                      SizedBox(height: 18.h),
                      Text(
                        'Request submitted',
                        style: TextStyle(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.w800,
                          color: ZemyoraColors.headingDark,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        'Our support team will review your message.',
                        style: TextStyle(
                          fontSize: 13.5.sp,
                          color: ZemyoraColors.mutedText,
                        ),
                      ),
                      SizedBox(height: 22.h),
                      const ZemyoraCard(
                        child: Column(
                          children: [
                            ZemyoraInfoRow(
                              label: 'Request ID',
                              value: 'ZY-HELP-1024',
                            ),
                            ZemyoraInfoRow(
                              label: 'Status',
                              value: 'Submitted',
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      ZemyoraPrimaryButton(
                        label: 'Back to profile',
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
