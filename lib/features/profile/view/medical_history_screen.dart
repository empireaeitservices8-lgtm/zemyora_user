import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/profile/view/edit_medical_history_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

class MedicalHistoryScreen extends StatefulWidget {
  static const String routeName = '/medical-history';

  const MedicalHistoryScreen({super.key});

  @override
  State<MedicalHistoryScreen> createState() => _MedicalHistoryScreenState();
}

class _MedicalHistoryScreenState extends State<MedicalHistoryScreen> {
  String _patient = 'Anaya Menon';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ZemyoraBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ZemyoraPageHeader(title: 'Medical history'),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                  children: [
                    ZemyoraCard(
                      padding: EdgeInsets.symmetric(horizontal: 14.w),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _patient,
                          isExpanded: true,
                          items: const ['Anaya Menon', 'Lakshmi Menon']
                              .map((e) =>
                                  DropdownMenuItem(value: e, child: Text(e)))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _patient = v);
                          },
                        ),
                      ),
                    ),
                    SizedBox(height: 14.h),
                    const _HistoryFieldCard(
                      title: 'Existing conditions',
                      value: 'None added',
                    ),
                    const _HistoryFieldCard(
                      title: 'Allergies',
                      value: 'None added',
                    ),
                    const _HistoryFieldCard(
                      title: 'Current medications',
                      value: 'None added',
                    ),
                    const _HistoryFieldCard(
                      title: 'Past surgeries',
                      value: 'None added',
                    ),
                    SizedBox(height: 8.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.lock_outline_rounded,
                          size: 14.sp,
                          color: ZemyoraColors.mutedText,
                        ),
                        SizedBox(width: 6.w),
                        Text(
                          'Shared only with authorised care providers',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: ZemyoraColors.mutedText,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                child: ZemyoraPrimaryButton(
                  label: 'Edit medical history',
                  onPressed: () {
                    Navigator.of(context)
                        .pushNamed(EditMedicalHistoryScreen.routeName);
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

class _HistoryFieldCard extends StatelessWidget {
  final String title;
  final String value;

  const _HistoryFieldCard({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: ZemyoraCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w700,
                color: ZemyoraColors.headingDark,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              value,
              style: TextStyle(
                fontSize: 12.5.sp,
                color: ZemyoraColors.mutedText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
