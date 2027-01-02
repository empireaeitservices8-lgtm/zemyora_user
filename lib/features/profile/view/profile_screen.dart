import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora/features/login/view/login_screen.dart';
import 'package:zemyora/features/my_appointments/view/my_appointments_screen.dart';
import 'package:zemyora/features/my_appointments/view/prescriptions_list_screen.dart';
import 'package:zemyora/features/profile/view/edit_profile_screen.dart';
import 'package:zemyora/features/profile/view/family_members_screen.dart';
import 'package:zemyora/features/profile/view/health_records_screen.dart';
import 'package:zemyora/features/profile/view/help_and_support_screen.dart';
import 'package:zemyora/features/profile/view/language_screen.dart';
import 'package:zemyora/features/profile/view/medical_history_screen.dart';
import 'package:zemyora/features/profile/view/membership_screen.dart';
import 'package:zemyora/features/profile/view/my_membership_screen.dart';
import 'package:zemyora/features/profile/view/notifications_screen.dart';
import 'package:zemyora/features/profile/view/payment_history_screen.dart';
import 'package:zemyora/features/profile/view/refer_and_earn_screen.dart';
import 'package:zemyora/features/profile/view_model/profile_view_model.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Profile Screen in the Profile & Account Settings feature.
/// Uses APIs: POST /api/v1/auth/logout/.
class ProfileScreen extends StatefulWidget {
  final ValueChanged<int>? onSwitchTab;
  final bool isActive;

  const ProfileScreen({
    super.key,
    this.onSwitchTab,
    this.isActive = true,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final ProfileViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ProfileViewModel(autoLoad: widget.isActive);
  }

  @override
  void didUpdateWidget(covariant ProfileScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isActive && widget.isActive) {
      _viewModel.loadProfile();
    }
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  /// Prompts confirmation and executes confirm logout.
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

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: ZemyoraBackground(
        child: SafeArea(
          top: false,
          bottom: false,
          child: Consumer<ProfileViewModel>(
            builder: (context, vm, _) {
              return ZemyoraLoadingOverlay(
                isLoading: vm.isLoading,
                child: RefreshIndicator(
                color: ZemyoraColors.forestGreen,
                onRefresh: vm.loadProfile,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: EdgeInsets.fromLTRB(20.w, 30.spMin, 20.w, 112.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top header row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                        Material(
                          color: Colors.white.withValues(alpha: 0.94),
                          shape: const CircleBorder(),
                          child: InkWell(
                            onTap: () => Navigator.of(context)
                                .pushNamed(NotificationsScreen.routeName),
                            customBorder: const CircleBorder(),
                            child: SizedBox(
                              width: 42.w,
                              height: 42.w,
                              child: Icon(
                                Icons.notifications_none_rounded,
                                size: 21.sp,
                                color: ZemyoraColors.headingDark,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 18.h),

                    // User profile card
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(18.w),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFAF9F4).withValues(alpha: 0.90),
                        borderRadius: BorderRadius.circular(22.r),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.92),
                          width: 1.1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 58.w,
                            height: 58.w,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFFDCE6D4),
                            ),
                            clipBehavior: Clip.antiAlias,
                            alignment: Alignment.center,
                            child: vm.avatarUrl.isNotEmpty
                                ? Image.network(
                                    vm.avatarUrl,
                                    width: 58.w,
                                    height: 58.w,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Text(
                                      vm.userInitials,
                                      style: TextStyle(
                                        fontSize: 15.5.sp,
                                        fontWeight: FontWeight.w800,
                                        color: ZemyoraColors.forestGreen,
                                      ),
                                    ),
                                  )
                                : Text(
                                    vm.userInitials,
                                    style: TextStyle(
                                      fontSize: 15.5.sp,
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
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 16.5.sp,
                                    fontWeight: FontWeight.w800,
                                    color: ZemyoraColors.headingDark,
                                  ),
                                ),
                                if (vm.maskedContact.isNotEmpty) ...[
                                  SizedBox(height: 3.h),
                                  Text(
                                    vm.maskedContact,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11.5.sp,
                                      color: ZemyoraColors.mutedText,
                                    ),
                                  ),
                                ],
                                SizedBox(height: 4.h),
                                Text(
                                  vm.countryLanguageLabel,
                                  style: TextStyle(
                                    fontSize: 11.5.sp,
                                    fontWeight: FontWeight.w700,
                                    color: ZemyoraColors.forestGreen,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Material(
                            color: const Color(0xFFE2ECD6),
                            borderRadius: BorderRadius.circular(18.r),
                            child: InkWell(
                              onTap: () async {
                                await Navigator.of(context).pushNamed(
                                  EditProfileScreen.routeName,
                                  arguments: vm.profile,
                                );
                                if (mounted) {
                                  vm.loadProfile();
                                }
                              },
                              borderRadius: BorderRadius.circular(18.r),
                              child: SizedBox(
                                width: 46.w,
                                height: 34.h,
                                child: Icon(
                                  Icons.edit_outlined,
                                  size: 18.sp,
                                  color: ZemyoraColors.forestGreen,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 22.h),

                    // My health and care
                    Text(
                      'My health and care',
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w800,
                        color: ZemyoraColors.headingDark,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    _ProfileMenuGroup(
                      children: [
                        _ProfileMenuRow(
                          icon: Icons.people_outline_rounded,
                          title: 'Family members',
                          onTap: () => Navigator.of(context)
                              .pushNamed(FamilyMembersScreen.routeName),
                        ),
                        _ProfileMenuRow(
                          icon: Icons.favorite_border_rounded,
                          title: 'Medical history',
                          onTap: () => Navigator.of(context)
                              .pushNamed(MedicalHistoryScreen.routeName),
                        ),
                        _ProfileMenuRow(
                          icon: Icons.description_outlined,
                          title: 'Health records',
                          onTap: () => Navigator.of(context)
                              .pushNamed(HealthRecordsScreen.routeName),
                        ),
                        _ProfileMenuRow(
                          icon: Icons.calendar_today_outlined,
                          title: 'My appointments',
                          onTap: () => Navigator.of(context)
                              .pushNamed(MyAppointmentsScreen.routeName),
                        ),
                        _ProfileMenuRow(
                          icon: Icons.assignment_outlined,
                          title: 'Prescriptions',
                          showDivider: false,
                          onTap: () => Navigator.of(context)
                              .pushNamed(PrescriptionsListScreen.routeName),
                        ),
                      ],
                    ),
                    SizedBox(height: 22.h),

                    // Account and preferences
                    Text(
                      'Account and preferences',
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w800,
                        color: ZemyoraColors.headingDark,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    _ProfileMenuGroup(
                      children: [
                        _ProfileMenuRow(
                          icon: Icons.auto_awesome_outlined,
                          title: 'Membership',
                          onTap: () async {
                            final current = await vm.checkCurrentMembership();
                            if (!context.mounted) return;
                            if (current != null &&
                                current.active &&
                                current.subscription != null) {
                              Navigator.of(context).pushNamed(
                                MyMembershipScreen.routeName,
                                arguments: current,
                              );
                            } else {
                              Navigator.of(context)
                                  .pushNamed(MembershipScreen.routeName);
                            }
                          },
                        ),
                        _ProfileMenuRow(
                          icon: Icons.account_balance_wallet_outlined,
                          title: 'Payment history',
                          onTap: () => Navigator.of(context)
                              .pushNamed(PaymentHistoryScreen.routeName),
                        ),
                        _ProfileMenuRow(
                          icon: Icons.card_giftcard_outlined,
                          title: 'Refer and earn',
                          onTap: () => Navigator.of(context)
                              .pushNamed(ReferAndEarnScreen.routeName),
                        ),
                        _ProfileMenuRow(
                          icon: Icons.language_rounded,
                          title: 'Language',
                          onTap: () async {
                            await Navigator.of(context).pushNamed(
                              LanguageScreen.routeName,
                              arguments: vm.profile?.language,
                            );
                            if (mounted) {
                              vm.loadProfile();
                            }
                          },
                        ),
                        _ProfileMenuRow(
                          icon: Icons.help_outline_rounded,
                          title: 'Help and support',
                          onTap: () => Navigator.of(context)
                              .pushNamed(HelpAndSupportScreen.routeName),
                        ),
                        _ProfileMenuRow(
                          icon: Icons.logout_rounded,
                          title: 'Sign out',
                          showDivider: false,
                          onTap: () => _confirmLogout(context, vm),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              ),
              );
            },
          ),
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
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFFAF9F4).withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.92),
          width: 1.1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: Column(children: children),
      ),
    );
  }
}

class _ProfileMenuRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool showDivider;

  const _ProfileMenuRow({
    required this.icon,
    required this.title,
    required this.onTap,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 15.h),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 20.sp,
                  color: ZemyoraColors.forestGreen,
                ),
                SizedBox(width: 14.w),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 13.5.sp,
                      fontWeight: FontWeight.w700,
                      color: ZemyoraColors.headingDark,
                    ),
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 19.sp,
                  color: ZemyoraColors.mutedText,
                ),
              ],
            ),
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            indent: 16.w,
            endIndent: 16.w,
            color: const Color(0xFFE7EBE2),
          ),
      ],
    );
  }
}
