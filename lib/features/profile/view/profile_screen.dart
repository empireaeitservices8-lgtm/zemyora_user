import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora/features/doc/view/add_family_member_screen.dart';
import 'package:zemyora/features/login/view/login_screen.dart';
import 'package:zemyora/features/my_appointments/view/my_appointments_screen.dart';
import 'package:zemyora/features/my_appointments/view/prescription_screen.dart';
import 'package:zemyora/features/my_appointments/view/treatment_plan_screen.dart';
import 'package:zemyora/features/profile/view/edit_profile_screen.dart';
import 'package:zemyora/features/profile/view_model/profile_view_model.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

class ProfileScreen extends StatefulWidget {
  final ValueChanged<int>? onSwitchTab;

  const ProfileScreen({
    super.key,
    this.onSwitchTab,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final ProfileViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ProfileViewModel();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _confirmLogout(BuildContext context, ProfileViewModel vm) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFAF9F4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18.r),
          ),
          title: Text(
            'Sign out',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w800,
              color: ZemyoraColors.headingDark,
            ),
          ),
          content: Text(
            'Are you sure you want to sign out of your Zemyora account?',
            style: TextStyle(
              fontSize: 13.5.sp,
              color: ZemyoraColors.bodyDark,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text(
                'Cancel',
                style: TextStyle(color: ZemyoraColors.mutedText),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: ZemyoraColors.forestGreen,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Sign out'),
            ),
          ],
        );
      },
    );

    if (shouldLogout == true && context.mounted) {
      await vm.logout();
      if (context.mounted) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          LoginScreen.routeName,
          (route) => false,
        );
      }
    }
  }

  void _showInfoSheet(BuildContext context, String title, String message) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFFFAF9F4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22.r)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20.w,
            18.h,
            20.w,
            MediaQuery.of(sheetContext).padding.bottom + 20.h,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w800,
                  color: ZemyoraColors.headingDark,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                message,
                style: TextStyle(
                  fontSize: 13.5.sp,
                  height: 1.45,
                  color: ZemyoraColors.bodyDark,
                ),
              ),
              SizedBox(height: 16.h),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ZemyoraColors.forestGreen,
                    foregroundColor: Colors.white,
                    minimumSize: Size(double.infinity, 46.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  onPressed: () => Navigator.pop(sheetContext),
                  child: const Text('Got it'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: ZemyoraBackground(
        child: Consumer<ProfileViewModel>(
          builder: (context, vm, _) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                20.w,
                topPadding + 16.h,
                20.w,
                112.h,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Profile',
                    style: TextStyle(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.w800,
                      color: ZemyoraColors.headingDark,
                      letterSpacing: -0.4,
                    ),
                  ),
                  SizedBox(height: 16.h),

                  // User Card
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(color: const Color(0xFFE7EBE2)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 56.w,
                          height: 56.w,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFFDCE6CE),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            vm.userInitials,
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w800,
                              color: ZemyoraColors.forestGreen,
                            ),
                          ),
                        ),
                        SizedBox(width: 14.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                vm.userName,
                                style: TextStyle(
                                  fontSize: 17.sp,
                                  fontWeight: FontWeight.w800,
                                  color: ZemyoraColors.headingDark,
                                ),
                              ),
                              SizedBox(height: 3.h),
                              Text(
                                vm.subtitleContact,
                                style: TextStyle(
                                  fontSize: 12.5.sp,
                                  color: ZemyoraColors.mutedText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Edit profile',
                          onPressed: () {
                            Navigator.pushNamed(
                              context,
                              EditProfileScreen.routeName,
                            );
                          },
                          constraints: const BoxConstraints(
                            minWidth: 48,
                            minHeight: 48,
                          ),
                          style: IconButton.styleFrom(
                            backgroundColor: const Color(0xFFF3F6EE),
                          ),
                          icon: Icon(
                            Icons.edit_outlined,
                            size: 19.sp,
                            color: ZemyoraColors.forestGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 14.h),

                  // Membership Banner
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: ZemyoraColors.forestGreen,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42.w,
                          height: 42.w,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Icon(
                            Icons.auto_awesome_outlined,
                            color: Colors.white,
                            size: 22.sp,
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Zemyora Care Membership',
                                style: TextStyle(
                                  fontSize: 14.5.sp,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                'Priority doctor consults & daily live yoga',
                                style: TextStyle(
                                  fontSize: 11.5.sp,
                                  color: Colors.white.withValues(alpha: 0.82),
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () => _showInfoSheet(
                            context,
                            'Zemyora Care Membership',
                            'Your membership includes unlimited access to daily live yoga sessions, Prakriti tracking, and priority Ayurveda consultations.',
                          ),
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFFEFF4E4),
                            minimumSize: const Size(48, 36),
                          ),
                          child: const Text('View'),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20.h),

                  Text(
                    'Health & Records',
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      color: ZemyoraColors.headingDark,
                    ),
                  ),
                  SizedBox(height: 10.h),
                  _ProfileMenuGroup(
                    children: [
                      _ProfileMenuTile(
                        icon: Icons.calendar_today_outlined,
                        title: 'My Appointments',
                        subtitle: 'Upcoming & past consultations',
                        onTap: () => Navigator.pushNamed(
                          context,
                          MyAppointmentsScreen.routeName,
                        ),
                      ),
                      _ProfileMenuTile(
                        icon: Icons.description_outlined,
                        title: 'Prescriptions',
                        subtitle: 'Doctor prescriptions & notes',
                        onTap: () => Navigator.pushNamed(
                          context,
                          PrescriptionScreen.routeName,
                        ),
                      ),
                      _ProfileMenuTile(
                        icon: Icons.spa_outlined,
                        title: 'Treatment Plans',
                        subtitle: 'Ongoing Ayurveda care plans',
                        onTap: () => Navigator.pushNamed(
                          context,
                          TreatmentPlanScreen.routeName,
                        ),
                      ),
                      _ProfileMenuTile(
                        icon: Icons.group_add_outlined,
                        title: 'Family Members',
                        subtitle: 'Add & manage family profiles',
                        showDivider: false,
                        onTap: () => Navigator.pushNamed(
                          context,
                          AddFamilyMemberScreen.routeName,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 18.h),

                  Text(
                    'Preferences & Support',
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      color: ZemyoraColors.headingDark,
                    ),
                  ),
                  SizedBox(height: 10.h),
                  _ProfileMenuGroup(
                    children: [
                      SwitchListTile(
                        value: vm.notificationsEnabled,
                        onChanged: vm.toggleNotifications,
                        activeColor: ZemyoraColors.forestGreen,
                        secondary: const Icon(
                          Icons.notifications_none_rounded,
                          color: ZemyoraColors.forestGreen,
                        ),
                        title: Text(
                          'Wellness Reminders',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: ZemyoraColors.headingDark,
                          ),
                        ),
                        subtitle: Text(
                          'Daily ritual & consultation alerts',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: ZemyoraColors.mutedText,
                          ),
                        ),
                      ),
                      const Divider(height: 1, color: Color(0xFFEAECE6)),
                      _ProfileMenuTile(
                        icon: Icons.help_outline_rounded,
                        title: 'Help & Support',
                        subtitle: 'FAQs and care concierge',
                        showDivider: false,
                        onTap: () => _showInfoSheet(
                          context,
                          'Zemyora Care Support',
                          'Need help with a booking or prescription? Reach our care team at support@zemyora.com.',
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 18.h),

                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFB33A3A),
                        side: const BorderSide(color: Color(0xFFE2CACA)),
                        backgroundColor: Colors.white,
                        minimumSize: Size(double.infinity, 48.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                      ),
                      onPressed: () => _confirmLogout(context, vm),
                      icon: const Icon(Icons.logout_rounded),
                      label: Text(
                        'Sign Out',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ProfileMenuGroup extends StatelessWidget {
  final List<Widget> children;

  const _ProfileMenuGroup({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: const Color(0xFFE7EBE2)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}

class _ProfileMenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool showDivider;

  const _ProfileMenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          onTap: onTap,
          leading: Icon(icon, color: ZemyoraColors.forestGreen),
          title: Text(
            title,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: ZemyoraColors.headingDark,
            ),
          ),
          subtitle: Text(
            subtitle,
            style: TextStyle(
              fontSize: 12.sp,
              color: ZemyoraColors.mutedText,
            ),
          ),
          trailing: const Icon(
            Icons.chevron_right_rounded,
            color: ZemyoraColors.mutedText,
          ),
        ),
        if (showDivider) const Divider(height: 1, color: Color(0xFFEAECE6)),
      ],
    );
  }
}
