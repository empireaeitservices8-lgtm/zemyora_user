import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/doc/view/add_family_member_screen.dart';
import 'package:zemyora/features/profile/model/profile_sub_models.dart';
import 'package:zemyora/features/profile/view/family_member_details_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

class FamilyMembersScreen extends StatelessWidget {
  static const String routeName = '/family-members';

  const FamilyMembersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ZemyoraBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ZemyoraPageHeader(title: 'Family members'),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                  children: [
                    Text(
                      'Manage family profiles',
                      style: TextStyle(
                        fontSize: 22.sp,
                        fontWeight: FontWeight.w800,
                        color: ZemyoraColors.headingDark,
                      ),
                    ),
                    SizedBox(height: 14.h),
                    ...ProfileFamilyMember.defaults.map(
                      (m) => Padding(
                        padding: EdgeInsets.only(bottom: 10.h),
                        child: ZemyoraCard(
                          onTap: () {
                            Navigator.of(context).pushNamed(
                              FamilyMemberDetailsScreen.routeName,
                              arguments: m,
                            );
                          },
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 22.r,
                                backgroundColor: const Color(0xFFE9EEDF),
                                child: Text(
                                  m.initials,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: ZemyoraColors.forestGreen,
                                  ),
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      m.name,
                                      style: TextStyle(
                                        fontSize: 15.sp,
                                        fontWeight: FontWeight.w700,
                                        color: ZemyoraColors.headingDark,
                                      ),
                                    ),
                                    Text(
                                      m.relationship,
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: ZemyoraColors.mutedText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_right_rounded),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                child: ZemyoraPrimaryButton(
                  label: 'Add family member',
                  onPressed: () {
                    Navigator.of(context)
                        .pushNamed(AddFamilyMemberScreen.routeName);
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
