import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/profile/view/my_membership_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

class MembershipPaymentSuccessScreen extends StatelessWidget {
  static const String routeName = '/membership-payment-success';

  final String planName;

  const MembershipPaymentSuccessScreen({
    super.key,
    this.planName = 'Monthly',
  });

  @override
  Widget build(BuildContext context) {
    final isMonthly = planName == 'Monthly';

    return Scaffold(
      body: ZemyoraBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ZemyoraPageHeader(title: 'Payment successful'),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 20.h),
                  child: Column(
                    children: [
                      const Spacer(),
                      const ZemyoraSuccessIconBadge(),
                      SizedBox(height: 18.h),
                      Text(
                        'Membership activated!',
                        style: TextStyle(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.w800,
                          color: ZemyoraColors.headingDark,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        'Your payment was successful.',
                        style: TextStyle(
                          fontSize: 13.5.sp,
                          color: ZemyoraColors.mutedText,
                        ),
                      ),
                      SizedBox(height: 22.h),
                      ZemyoraCard(
                        child: Column(
                          children: [
                            ZemyoraInfoRow(
                              label: 'Plan',
                              value: isMonthly
                                  ? 'Monthly membership'
                                  : 'Yearly membership',
                            ),
                            ZemyoraInfoRow(
                              label: 'Amount paid',
                              value: isMonthly ? '₹499' : '₹4,999',
                            ),
                            const ZemyoraInfoRow(
                              label: 'Valid until',
                              value: '26 Jan 2027',
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      ZemyoraPrimaryButton(
                        label: 'View membership',
                        onPressed: () {
                          Navigator.of(context).pushReplacementNamed(
                            MyMembershipScreen.routeName,
                          );
                        },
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
