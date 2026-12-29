import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/doc/view/add_family_member_screen.dart';
import 'package:zemyora/features/profile/model/profile_sub_models.dart';
import 'package:zemyora/features/profile/repo/profile_repo.dart';
import 'package:zemyora/features/profile/view/family_member_details_screen.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Family Members Screen in the Profile & Account Settings feature.
/// Uses APIs: GET /api/v1/accounts/me/, GET /api/v1/accounts/family-members/.
class FamilyMembersScreen extends StatefulWidget {
  static const String routeName = '/family-members';

  const FamilyMembersScreen({super.key});

  @override
  State<FamilyMembersScreen> createState() => _FamilyMembersScreenState();
}

class _FamilyMembersScreenState extends State<FamilyMembersScreen> {
  final ProfileRepo _repo = ProfileRepo();
  List<ProfileFamilyMember> _members = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadMembers();
  }

  /// Handles loadMembers by calling GET /api/v1/accounts/me/, GET /api/v1/accounts/family-members/.
  Future<void> _loadMembers() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      ProfileFamilyMember? owner;
      List<ProfileFamilyMember> familyList = [];

      await Future.wait([
        _repo.getProfile().then((profile) {
          owner = ProfileFamilyMember.fromUserProfile(profile);
        }).catchError((_) {}),
        _repo.getFamilyMembers().then((list) {
          familyList = list;
        }),
      ]);

      if (!mounted) return;
      setState(() {
        _members = [
          if (owner != null) owner!,
          ...familyList,
        ];
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = ApiHelper.extractError(
          e,
          fallback: 'Unable to load family members.',
        );
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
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
          isLoading: _isLoading,
          child: ZemyoraBackground(
          child: SafeArea(
            top: false,
            child: Column(
              children: [
                Expanded(
                  child: RefreshIndicator(
                    color: ZemyoraColors.forestGreen,
                    onRefresh: _loadMembers,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: EdgeInsets.fromLTRB(20.w, 30.spMin, 20.w, 20.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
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
                                      onTap: () => Navigator.maybePop(context),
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
                                  'Family members',
                                  style: TextStyle(
                                    fontSize: 17.sp,
                                    fontWeight: FontWeight.w700,
                                    color: ZemyoraColors.headingDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 18.h),

                          Text(
                            'Manage family profiles',
                            style: TextStyle(
                              fontSize: 16.5.sp,
                              fontWeight: FontWeight.w800,
                              color: ZemyoraColors.headingDark,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'Book consultations for yourself or your family.',
                            style: TextStyle(
                              fontSize: 11.5.sp,
                              color: ZemyoraColors.mutedText,
                            ),
                          ),
                          SizedBox(height: 18.h),

                          if (_isLoading && _members.isEmpty)
                            SizedBox(height: 120.h)
                          else if (_errorMessage != null && _members.isEmpty)
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(18.w),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFAF9F4)
                                    .withValues(alpha: 0.90),
                                borderRadius: BorderRadius.circular(20.r),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.92),
                                ),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    _errorMessage!,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      color: ZemyoraColors.headingDark,
                                    ),
                                  ),
                                  SizedBox(height: 10.h),
                                  TextButton(
                                    onPressed: _loadMembers,
                                    child: const Text(
                                      'Retry',
                                      style: TextStyle(
                                        color: ZemyoraColors.forestGreen,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else ...[
                            ...List.generate(_members.length, (index) {
                              final m = _members[index];
                              return Padding(
                                padding: EdgeInsets.only(bottom: 12.h),
                                child: Material(
                                  color: const Color(0xFFFAF9F4)
                                      .withValues(alpha: 0.90),
                                  borderRadius: BorderRadius.circular(22.r),
                                  child: InkWell(
                                    onTap: () async {
                                      final result =
                                          await Navigator.of(context).pushNamed(
                                        FamilyMemberDetailsScreen.routeName,
                                        arguments: m,
                                      );
                                      if (!mounted) return;
                                      if (result == 'deleted') {
                                        _loadMembers();
                                      } else if (result
                                          is ProfileFamilyMember) {
                                        setState(
                                            () => _members[index] = result);
                                      }
                                    },
                                    borderRadius: BorderRadius.circular(22.r),
                                    child: Container(
                                      width: double.infinity,
                                      padding: EdgeInsets.all(16.w),
                                      decoration: BoxDecoration(
                                        borderRadius:
                                            BorderRadius.circular(22.r),
                                        border: Border.all(
                                          color: Colors.white
                                              .withValues(alpha: 0.92),
                                          width: 1.1,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 52.w,
                                            height: 52.w,
                                            decoration: const BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: Color(0xFFDCE6D4),
                                            ),
                                            alignment: Alignment.center,
                                            child: Text(
                                              m.initials,
                                              style: TextStyle(
                                                fontSize: 14.5.sp,
                                                fontWeight: FontWeight.w800,
                                                color:
                                                    ZemyoraColors.forestGreen,
                                              ),
                                            ),
                                          ),
                                          SizedBox(width: 14.w),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  m.name,
                                                  style: TextStyle(
                                                    fontSize: 14.5.sp,
                                                    fontWeight: FontWeight.w700,
                                                    color: ZemyoraColors
                                                        .headingDark,
                                                  ),
                                                ),
                                                SizedBox(height: 2.h),
                                                Text(
                                                  m.relationship,
                                                  style: TextStyle(
                                                    fontSize: 11.5.sp,
                                                    color:
                                                        ZemyoraColors.mutedText,
                                                  ),
                                                ),
                                                SizedBox(height: 8.h),
                                                Container(
                                                  padding: EdgeInsets.symmetric(
                                                    horizontal: 12.w,
                                                    vertical: 4.h,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color:
                                                        const Color(0xFFDFEAD4),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            14.r),
                                                  ),
                                                  child: Text(
                                                    m.isSelf
                                                        ? 'Account owner'
                                                        : 'Family member',
                                                    style: TextStyle(
                                                      fontSize: 10.5.sp,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: ZemyoraColors
                                                          .forestGreen,
                                                    ),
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
                                ),
                              );
                            }),
                          ],
                          SizedBox(height: 6.h),

                          Text(
                            'Each family member has separate medical records.',
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: ZemyoraColors.mutedText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Add family member CTA
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    20.w,
                    8.h,
                    20.w,
                    bottomInset > 0 ? 12.h : 20.h,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: 54.h,
                    child: Material(
                      color: ZemyoraColors.forestGreen,
                      borderRadius: BorderRadius.circular(28.r),
                      child: InkWell(
                        onTap: () async {
                          final created = await Navigator.of(context)
                              .pushNamed(AddFamilyMemberScreen.routeName);
                          if (created != null && mounted) {
                            _loadMembers();
                          }
                        },
                        borderRadius: BorderRadius.circular(28.r),
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 24.w),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Text(
                                'Add family member',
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
