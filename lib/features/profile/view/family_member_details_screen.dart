import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/profile/model/profile_sub_models.dart';
import 'package:zemyora/features/profile/repo/profile_repo.dart';
import 'package:zemyora/features/profile/view/edit_family_member_screen.dart';
import 'package:zemyora/features/profile/view/health_records_screen.dart';
import 'package:zemyora/features/profile/view/medical_history_screen.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Family Member Details Screen in the Profile & Account Settings feature.
/// Uses APIs: DELETE /api/v1/accounts/family-members/{id}/.
class FamilyMemberDetailsScreen extends StatefulWidget {
  static const String routeName = '/family-member-details';

  final ProfileFamilyMember member;

  const FamilyMemberDetailsScreen({
    super.key,
    required this.member,
  });

  @override
  State<FamilyMemberDetailsScreen> createState() =>
      _FamilyMemberDetailsScreenState();
}

class _FamilyMemberDetailsScreenState extends State<FamilyMemberDetailsScreen> {
  final ProfileRepo _repo = ProfileRepo();
  late ProfileFamilyMember _member;
  bool _isDeleting = false;

  @override
  void initState() {
    super.initState();
    _member = widget.member;
  }

  /// Prompts confirmation and executes confirm and delete.
  Future<void> _confirmAndDelete() async {
    if (_isDeleting || _member.isSelf) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFAF9F4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18.r),
          ),
          title: Text(
            'Delete family member',
            style: TextStyle(
              fontSize: 17.5.sp,
              fontWeight: FontWeight.w800,
              color: ZemyoraColors.headingDark,
            ),
          ),
          content: Text(
            'Are you sure you want to remove ${_member.name} from your family members?',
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
                backgroundColor: const Color(0xFF9E2A2B),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isDeleting = true);
    try {
      await _repo.deleteFamilyMember(_member.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            backgroundColor: Color(0xFF233B2C),
            duration: const Duration(seconds: 1),
            content: Row(
              children: [
                Icon(
                  Icons.check_circle_rounded,
                  color: Color(0xFFB7E4C7),
                  size: 20,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Family member deleted',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      Navigator.pop(context, 'deleted');
    } catch (e) {
      if (!mounted) return;
      final msg = ApiHelper.extractError(
        e,
        fallback: 'Unable to delete family member.',
      );
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF9E2A2B),
            duration: const Duration(seconds: 1),
            content: Row(
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    msg,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: ZemyoraLoadingOverlay(
          isLoading: _isDeleting,
          child: ZemyoraBackground(
          child: SafeArea(
            top: false,
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(20.w, 30.spMin, 20.w, 20.h),
                    child: Column(
                      children: [
                        // Top bar
                        SizedBox(
                          height: 42.h,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Material(
                                  color: Colors.white.withValues(alpha: 0.94),
                                  shape: const CircleBorder(),
                                  child: InkWell(
                                    onTap: () => Navigator.pop(context, _member),
                                    customBorder: const CircleBorder(),
                                    child: SizedBox(
                                      width: 40.w,
                                      height: 40.w,
                                      child: Icon(
                                        Icons.arrow_back_rounded,
                                        size: 20.sp,
                                        color: ZemyoraColors.headingDark,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Text(
                                'Family member',
                                style: TextStyle(
                                  fontSize: 17.sp,
                                  fontWeight: FontWeight.w700,
                                  color: ZemyoraColors.headingDark,
                                ),
                              ),
                              if (!_member.isSelf)
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: Material(
                                    color: Colors.white.withValues(alpha: 0.94),
                                    shape: const CircleBorder(),
                                    child: InkWell(
                                      onTap: _isDeleting
                                          ? null
                                          : _confirmAndDelete,
                                      customBorder: const CircleBorder(),
                                      child: SizedBox(
                                        width: 40.w,
                                        height: 40.w,
                                        child: Icon(
                                          Icons.delete_outline_rounded,
                                          size: 20.sp,
                                          color: const Color(0xFF9E2A2B),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        SizedBox(height: 22.h),

                        // Centered avatar + name + relationship
                        Container(
                          width: 76.w,
                          height: 76.w,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFFDCE6D4),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            _member.initials,
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w800,
                              color: ZemyoraColors.forestGreen,
                            ),
                          ),
                        ),
                        SizedBox(height: 14.h),
                        Text(
                          _member.name,
                          style: TextStyle(
                            fontSize: 19.sp,
                            fontWeight: FontWeight.w800,
                            color: ZemyoraColors.headingDark,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          _member.relationship,
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: ZemyoraColors.mutedText,
                          ),
                        ),
                        SizedBox(height: 22.h),

                        // Info card
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(18.w),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFAF9F4)
                                .withValues(alpha: 0.90),
                            borderRadius: BorderRadius.circular(22.r),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.92),
                              width: 1.1,
                            ),
                          ),
                          child: Column(
                            children: [
                              _MemberInfoRow(
                                label: 'Relationship',
                                value: _member.relationship,
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 14.h),
                                child: Divider(
                                  color: ZemyoraColors.inactiveDot
                                      .withValues(alpha: 0.55),
                                  height: 1,
                                ),
                              ),
                              _MemberInfoRow(
                                label: 'Date of birth',
                                value: _member.dob,
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 14.h),
                                child: Divider(
                                  color: ZemyoraColors.inactiveDot
                                      .withValues(alpha: 0.55),
                                  height: 1,
                                ),
                              ),
                              _MemberInfoRow(
                                label: 'Gender',
                                value: _member.gender,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 14.h),

                        // Medical history card
                        _MemberActionCard(
                          icon: Icons.favorite_border_rounded,
                          title: 'Medical history',
                          subtitle: 'View member-specific details',
                          onTap: () => Navigator.of(context).pushNamed(
                            MedicalHistoryScreen.routeName,
                            arguments: _member,
                          ),
                        ),
                        SizedBox(height: 10.h),

                        // Health records card
                        _MemberActionCard(
                          icon: Icons.description_outlined,
                          title: 'Health records',
                          subtitle: "View member's documents",
                          onTap: () => Navigator.of(context).pushNamed(
                            HealthRecordsScreen.routeName,
                            arguments: _member,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Edit & Delete CTAs
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    20.w,
                    8.h,
                    20.w,
                    bottomInset > 0 ? 12.h : 20.h,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: double.infinity,
                        height: 54.h,
                        child: Material(
                          color: ZemyoraColors.forestGreen,
                          borderRadius: BorderRadius.circular(28.r),
                          child: InkWell(
                            onTap: () async {
                              final updated =
                                  await Navigator.of(context).pushNamed(
                                EditFamilyMemberScreen.routeName,
                                arguments: _member,
                              );
                              if (updated is ProfileFamilyMember && mounted) {
                                setState(() => _member = updated);
                              }
                            },
                            borderRadius: BorderRadius.circular(28.r),
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 24.w),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Text(
                                    'Edit member',
                                    style: TextStyle(
                                      fontSize: 14.5.sp,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: Icon(
                                      Icons.arrow_forward_rounded,
                                      color: Colors.white,
                                      size: 20.sp,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (!_member.isSelf) ...[
                        SizedBox(height: 10.h),
                        SizedBox(
                          width: double.infinity,
                          height: 48.h,
                          child: OutlinedButton.icon(
                            onPressed: _isDeleting ? null : _confirmAndDelete,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF9E2A2B),
                              side: BorderSide(
                                color: const Color(0xFF9E2A2B)
                                    .withValues(alpha: 0.45),
                                width: 1.1,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24.r),
                              ),
                            ),
                            icon: Icon(
                              Icons.delete_outline_rounded,
                              size: 18.sp,
                              color: const Color(0xFF9E2A2B),
                            ),
                            label: Text(
                              'Delete family member',
                              style: TextStyle(
                                fontSize: 13.5.sp,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF9E2A2B),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        ),
      ),
    );
  }
}

class _MemberInfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _MemberInfoRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            color: ZemyoraColors.mutedText,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 12.5.sp,
            fontWeight: FontWeight.w700,
            color: ZemyoraColors.headingDark,
          ),
        ),
      ],
    );
  }
}

class _MemberActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MemberActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFFAF9F4).withValues(alpha: 0.90),
      borderRadius: BorderRadius.circular(20.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20.r),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.92),
              width: 1.1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 38.w,
                height: 38.w,
                decoration: BoxDecoration(
                  color: const Color(0xFFE2ECD6),
                  borderRadius: BorderRadius.circular(11.r),
                ),
                alignment: Alignment.center,
                child: Icon(
                  icon,
                  size: 19.sp,
                  color: ZemyoraColors.forestGreen,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 13.5.sp,
                        fontWeight: FontWeight.w700,
                        color: ZemyoraColors.headingDark,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: ZemyoraColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 20.sp,
                color: ZemyoraColors.mutedText,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
