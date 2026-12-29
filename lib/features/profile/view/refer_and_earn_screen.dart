import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

class ReferAndEarnScreen extends StatelessWidget {
  static const String routeName = '/refer-and-earn';

  const ReferAndEarnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ZemyoraBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ZemyoraPageHeader(title: 'Refer and earn'),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                  children: [
                    Container(
                      padding: EdgeInsets.all(18.w),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22.r),
                        gradient: const LinearGradient(
                          colors: [Color(0xFF3E5F4A), Color(0xFF53785F)],
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Share wellness',
                            style: TextStyle(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'Invite friends to Zemyora',
                            style: TextStyle(
                              fontSize: 12.5.sp,
                              color: Colors.white70,
                            ),
                          ),
                          SizedBox(height: 14.h),
                          Text(
                            'Your referral code',
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: Colors.white70,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'ANAYA26',
                            style: TextStyle(
                              fontSize: 22.sp,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.5,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 12.h),
                    ZemyoraCard(
                      onTap: () {
                        Clipboard.setData(
                          const ClipboardData(
                            text: 'https://zemyora.app/r/ANAYA26',
                          ),
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Referral link copied')),
                        );
                      },
                      child: const Row(
                        children: [
                          Expanded(
                            child: Text(
                              'zemyora.app/r/ANAYA26',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                          Icon(
                            Icons.copy_rounded,
                            color: ZemyoraColors.forestGreen,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Row(
                      children: [
                        Expanded(
                          child: ZemyoraCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '2',
                                  style: TextStyle(
                                    fontSize: 20.sp,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  'Friends joined',
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: ZemyoraColors.mutedText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: ZemyoraCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '₹100',
                                  style: TextStyle(
                                    fontSize: 20.sp,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  'Rewards earned',
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: ZemyoraColors.mutedText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    const ZemyoraSectionTitle(title: 'Referral activity'),
                    SizedBox(height: 8.h),
                    const ZemyoraCard(
                      child: Column(
                        children: [
                          ZemyoraInfoRow(
                            label: 'Referral 01',
                            value: 'Qualified • ₹100 credited',
                          ),
                          Divider(color: Color(0xFFE3E8DC)),
                          ZemyoraInfoRow(
                            label: 'Referral 02',
                            value: 'Pending first session',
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
                  label: 'Share referral link',
                  onPressed: () {
                    Clipboard.setData(
                      const ClipboardData(
                        text: 'https://zemyora.app/r/ANAYA26',
                      ),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Referral link copied to share'),
                      ),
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
