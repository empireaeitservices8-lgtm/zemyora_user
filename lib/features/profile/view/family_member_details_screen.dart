import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/profile/model/profile_sub_models.dart';
import 'package:zemyora/features/profile/view/edit_family_member_screen.dart';
import 'package:zemyora/features/profile/view/health_records_screen.dart';
import 'package:zemyora/features/profile/view/medical_history_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

class FamilyMemberDetailsScreen extends StatelessWidget {
  static const String routeName = '/family-member-details';

  final ProfileFamilyMember member;

  const FamilyMemberDetailsScreen({
    super.key,
    required this.member,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ZemyoraBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ZemyoraPageHeader(title: 'Family member'),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                  children: [
                    Center(
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 34.r,
                            backgroundColor: const Color(0xFFE9EEDF),
                            child: Text(
                              member.initials,
                              style: TextStyle(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.w800,
                                color: ZemyoraColors.forestGreen,
                              ),
                            ),
                          ),
                          SizedBox(height: 10.h),
                          Text(
                            member.name,
                            style: TextStyle(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w800,
                              color: ZemyoraColors.headingDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 16.h),
                    ZemyoraCard(
                      child: Column(
                        children: [
                          ZemyoraInfoRow(
                            label: 'Relationship',
                            value: member.relationship,
                          ),
                          ZemyoraInfoRow(
                            label: 'Date of birth',
                            value: member.dob,
                          ),
                          ZemyoraInfoRow(
                            label: 'Gender',
                            value: member.gender,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 12.h),
                    ZemyoraCard(
                      onTap: () {
                        Navigator.of(context)
                            .pushNamed(MedicalHistoryScreen.routeName);
                      },
                      child: const Row(
                        children: [
                          Icon(
                            Icons.favorite_border_rounded,
                            color: ZemyoraColors.forestGreen,
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Medical history',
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
                            .pushNamed(HealthRecordsScreen.routeName);
                      },
                      child: const Row(
                        children: [
                          Icon(
                            Icons.folder_outlined,
                            color: ZemyoraColors.forestGreen,
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Health records',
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
                  label: 'Edit member',
                  onPressed: () {
                    Navigator.of(context).pushNamed(
                      EditFamilyMemberScreen.routeName,
                      arguments: member,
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
