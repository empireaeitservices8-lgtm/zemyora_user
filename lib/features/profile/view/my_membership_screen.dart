import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/profile/view/membership_screen.dart';
import 'package:zemyora/features/profile/view/payment_history_screen.dart';
import 'package:zemyora/features/yoga/view/recorded_yoga_classes_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

class MyMembershipScreen extends StatelessWidget {
  static const String routeName = '/my-membership';

  const MyMembershipScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ZemyoraBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ZemyoraPageHeader(title: 'My membership'),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                  children: [
                    ZemyoraCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Icon(
                                Icons.auto_awesome_outlined,
                                color: ZemyoraColors.forestGreen,
                              ),
                              ZemyoraStatusPill(label: 'Active'),
                            ],
                          ),
                          SizedBox(height: 10.h),
                          Text(
                            'Monthly membership',
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w800,
                              color: ZemyoraColors.headingDark,
                            ),
                          ),
                          Text(
                            '₹499 / month',
                            style: TextStyle(
                              fontSize: 13.5.sp,
                              color: ZemyoraColors.mutedText,
                            ),
                          ),
                          const Divider(color: Color(0xFFE3E8DC)),
                          const ZemyoraInfoRow(
                            label: 'Valid until',
                            value: '26 Jan 2027',
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 16.h),
                    const ZemyoraSectionTitle(title: 'Your access'),
                    SizedBox(height: 8.h),
                    ZemyoraCard(
                      onTap: () {
                        Navigator.of(context)
                            .pushNamed(RecordedYogaClassesScreen.routeName);
                      },
                      child: const Row(
                        children: [
                          Icon(
                            Icons.play_circle_outline_rounded,
                            color: ZemyoraColors.forestGreen,
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Recorded classes',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                          Icon(Icons.chevron_right_rounded),
                        ],
                      ),
                    ),
                    SizedBox(height: 10.h),
                    ZemyoraCard(
                      onTap: () {
                        Navigator.of(context)
                            .pushNamed(PaymentHistoryScreen.routeName);
                      },
                      child: const Row(
                        children: [
                          Icon(
                            Icons.receipt_long_outlined,
                            color: ZemyoraColors.forestGreen,
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Payment history',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                          Icon(Icons.chevron_right_rounded),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                child: ZemyoraPrimaryButton(
                  label: 'View plans',
                  onPressed: () {
                    Navigator.of(context).pushNamed(MembershipScreen.routeName);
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
