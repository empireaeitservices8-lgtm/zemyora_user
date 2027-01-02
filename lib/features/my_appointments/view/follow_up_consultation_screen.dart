import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Follow Up Consultation Screen in the My Appointments & Care Plans feature.
class FollowUpConsultationScreen extends StatefulWidget {
  static const String routeName = '/follow-up-consultation';

  const FollowUpConsultationScreen({super.key});

  @override
  State<FollowUpConsultationScreen> createState() =>
      _FollowUpConsultationScreenState();
}

class _FollowUpConsultationScreenState
    extends State<FollowUpConsultationScreen> {
  bool _confirmedTerms = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ZemyoraBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ZemyoraPageHeader(title: 'Follow-up consultation'),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                  children: [
                    ZemyoraCard(
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 26.r,
                            backgroundColor: const Color(0xFFE9EEDF),
                            child: Icon(
                              Icons.medical_services_outlined,
                              color: ZemyoraColors.forestGreen,
                              size: 24.sp,
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Dr. Meera Nair',
                                  style: TextStyle(
                                    fontSize: 15.5.sp,
                                    fontWeight: FontWeight.w800,
                                    color: ZemyoraColors.headingDark,
                                  ),
                                ),
                                SizedBox(height: 2.h),
                                Text(
                                  'BAMS • Ayurveda physician',
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: ZemyoraColors.mutedText,
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                const ZemyoraStatusPill(
                                  label: 'Follow-up consultation',
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 16.h),
                    const ZemyoraSectionTitle(
                      title: 'Doctor-recommended follow-up',
                    ),
                    SizedBox(height: 8.h),
                    ZemyoraCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 38.w,
                                height: 38.w,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE9EEDF),
                                  borderRadius: BorderRadius.circular(10.r),
                                ),
                                child: Icon(
                                  Icons.calendar_today_rounded,
                                  size: 18.sp,
                                  color: ZemyoraColors.forestGreen,
                                ),
                              ),
                              SizedBox(width: 10.w),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Thursday, 24 December 2026',
                                    style: TextStyle(
                                      fontSize: 13.5.sp,
                                      fontWeight: FontWeight.w700,
                                      color: ZemyoraColors.headingDark,
                                    ),
                                  ),
                                  Text(
                                    '10:30 AM IST',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      color: ZemyoraColors.mutedText,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          SizedBox(height: 10.h),
                          const Divider(color: Color(0xFFE3E8DC)),
                          const ZemyoraInfoRow(
                            label: 'Patient',
                            value: 'Anaya Menon',
                          ),
                          const ZemyoraInfoRow(
                            label: 'Previous visit',
                            value: '10 December 2026',
                          ),
                          const ZemyoraInfoRow(
                            label: 'Consultation type',
                            value: 'Video call',
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 16.h),
                    const ZemyoraSectionTitle(title: 'Payment summary'),
                    SizedBox(height: 8.h),
                    const ZemyoraCard(
                      child: Column(
                        children: [
                          ZemyoraInfoRow(
                            label: 'Consultation fee',
                            value: '₹500',
                          ),
                          Divider(color: Color(0xFFE3E8DC)),
                          ZemyoraInfoRow(
                            label: 'Total payable',
                            value: '₹500',
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 12.h),
                    CheckboxListTile(
                      value: _confirmedTerms,
                      onChanged: (v) =>
                          setState(() => _confirmedTerms = v ?? false),
                      activeColor: ZemyoraColors.forestGreen,
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: Text(
                        'Confirm follow-up appointment by completing payment.',
                        style: TextStyle(
                          fontSize: 12.5.sp,
                          color: ZemyoraColors.bodyDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                child: ZemyoraPrimaryButton(
                  label: 'Pay ₹500 and confirm',
                  onPressed: _confirmedTerms
                      ? () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(duration: const Duration(seconds: 1), 
                              content: Text(
                                'Follow-up consultation confirmed for 24 Dec 2026.',
                              ),
                            ),
                          );
                          Navigator.of(context).pop();
                        }
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
