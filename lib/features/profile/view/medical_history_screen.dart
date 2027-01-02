import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/profile/model/medical_history_model.dart';
import 'package:zemyora/features/profile/model/profile_sub_models.dart';
import 'package:zemyora/features/profile/repo/profile_repo.dart';
import 'package:zemyora/features/profile/view/edit_medical_history_screen.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Medical History Screen in the Profile & Account Settings feature.
/// Uses APIs: GET /api/v1/accounts/me/, GET /api/v1/accounts/family-members/, GET /api/v1/health-records/medical-history/.
class MedicalHistoryScreen extends StatefulWidget {
  static const String routeName = '/medical-history';

  const MedicalHistoryScreen({super.key});

  @override
  State<MedicalHistoryScreen> createState() => _MedicalHistoryScreenState();
}

class _MedicalHistoryScreenState extends State<MedicalHistoryScreen> {
  final ProfileRepo _repo = ProfileRepo();
  List<ProfileFamilyMember> _members = [];
  ProfileFamilyMember? _selectedMember;
  MedicalHistoryModel _history = const MedicalHistoryModel();
  bool _isLoading = true;
  bool _didInitArgs = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didInitArgs) {
      _didInitArgs = true;
      final arg = ModalRoute.of(context)?.settings.arguments;
      final initialMember = arg is ProfileFamilyMember ? arg : null;
      _loadInitial(initialMember: initialMember);
    }
  }

  /// Handles loadInitial by calling GET /api/v1/accounts/me/, GET /api/v1/accounts/family-members/, GET /api/v1/health-records/medical-history/.
  Future<void> _loadInitial({ProfileFamilyMember? initialMember}) async {
    setState(() {
      _isLoading = true;
      if (initialMember != null) {
        _selectedMember = initialMember;
      }
    });
    try {
      ProfileFamilyMember? owner;
      List<ProfileFamilyMember> familyList = [];
      MedicalHistoryModel? fetchedHistory;

      final initialProfileId =
          (initialMember != null && !initialMember.isSelf)
              ? initialMember.patientProfileId
              : null;

      await Future.wait([
        _repo.getProfile().then((profile) {
          owner = ProfileFamilyMember.fromUserProfile(profile);
        }).catchError((_) {}),
        _repo.getFamilyMembers().then((list) {
          familyList = list;
        }).catchError((_) {}),
        _repo
            .getMedicalHistory(patientProfileId: initialProfileId)
            .then((history) {
          fetchedHistory = history;
        }),
      ]);

      if (!mounted) return;
      final allMembers = [
        if (owner != null) owner!,
        ...familyList,
      ];
      ProfileFamilyMember? matched;
      if (initialMember != null) {
        for (final m in allMembers) {
          if (m.id == initialMember.id && m.isSelf == initialMember.isSelf) {
            matched = m;
            break;
          }
        }
        matched ??= initialMember;
      } else if (allMembers.isNotEmpty) {
        matched = allMembers.first;
      }

      setState(() {
        _members = allMembers;
        _selectedMember = matched;
        if (fetchedHistory != null) {
          _history = fetchedHistory!;
        }
      });
    } catch (e) {
      if (!mounted) return;
      final msg = ApiHelper.extractError(
        e,
        fallback: 'Unable to load medical history.',
      );
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(duration: const Duration(seconds: 1), 
            backgroundColor: const Color(0xFF9E2A2B),
            content: Text(
              msg,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// Handles loadHistoryForSelected by calling GET /api/v1/health-records/medical-history/.
  Future<void> _loadHistoryForSelected() async {
    setState(() => _isLoading = true);
    try {
      final profileId =
          (_selectedMember != null && !_selectedMember!.isSelf)
              ? _selectedMember!.patientProfileId
              : null;
      final fetched = await _repo.getMedicalHistory(
        patientProfileId: profileId,
      );
      if (!mounted) return;
      setState(() => _history = fetched);
    } catch (e) {
      if (!mounted) return;
      final msg = ApiHelper.extractError(
        e,
        fallback: 'Unable to load medical history.',
      );
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(duration: const Duration(seconds: 1), 
            backgroundColor: const Color(0xFF9E2A2B),
            content: Text(
              msg,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// Updates user selection (pick member).
  void _pickMember() {
    if (_members.isEmpty) return;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFFFAF9F4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 20.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: ZemyoraColors.inactiveDot,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  'Select profile',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                    color: ZemyoraColors.headingDark,
                  ),
                ),
                SizedBox(height: 12.h),
                ..._members.map((member) {
                  final isSelected = member.id == _selectedMember?.id &&
                      member.isSelf == _selectedMember?.isSelf;
                  return Padding(
                    padding: EdgeInsets.only(bottom: 8.h),
                    child: Material(
                      color: isSelected
                          ? const Color(0xFFE5EFE0)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(16.r),
                      child: InkWell(
                        onTap: () {
                          Navigator.pop(ctx);
                          if (!isSelected) {
                            setState(() => _selectedMember = member);
                            _loadHistoryForSelected();
                          }
                        },
                        borderRadius: BorderRadius.circular(16.r),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 14.w,
                            vertical: 12.h,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 40.w,
                                height: 40.w,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color(0xFFDCE6D4),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  member.initials,
                                  style: TextStyle(
                                    fontSize: 13.sp,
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
                                      member.name,
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w700,
                                        color: ZemyoraColors.headingDark,
                                      ),
                                    ),
                                    Text(
                                      member.relationship,
                                      style: TextStyle(
                                        fontSize: 11.5.sp,
                                        color: ZemyoraColors.mutedText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (isSelected)
                                Icon(
                                  Icons.check_rounded,
                                  size: 20.sp,
                                  color: ZemyoraColors.forestGreen,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  String _displayValue(String raw) => raw.trim().isEmpty ? 'Not added' : raw;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final displayMember = _selectedMember;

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
                      onRefresh: _loadHistoryForSelected,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        padding:
                            EdgeInsets.fromLTRB(20.w, 30.spMin, 20.w, 20.h),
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
                                      color:
                                          Colors.white.withValues(alpha: 0.94),
                                      shape: const CircleBorder(),
                                      child: InkWell(
                                        onTap: () =>
                                            Navigator.maybePop(context),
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
                                    'Medical history',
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

                            // Profile selector card
                            if (displayMember != null)
                              Material(
                                color: const Color(0xFFFAF9F4)
                                    .withValues(alpha: 0.90),
                                borderRadius: BorderRadius.circular(20.r),
                                child: InkWell(
                                  onTap: _pickMember,
                                  borderRadius: BorderRadius.circular(20.r),
                                  child: Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 14.w,
                                      vertical: 13.h,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20.r),
                                      border: Border.all(
                                        color:
                                            Colors.white.withValues(alpha: 0.92),
                                        width: 1.1,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 44.w,
                                          height: 44.w,
                                          decoration: const BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: Color(0xFFDCE6D4),
                                          ),
                                          alignment: Alignment.center,
                                          child: Text(
                                            displayMember.initials,
                                            style: TextStyle(
                                              fontSize: 13.5.sp,
                                              fontWeight: FontWeight.w800,
                                              color: ZemyoraColors.forestGreen,
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: 12.w),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                displayMember.name,
                                                style: TextStyle(
                                                  fontSize: 13.5.sp,
                                                  fontWeight: FontWeight.w700,
                                                  color:
                                                      ZemyoraColors.headingDark,
                                                ),
                                              ),
                                              SizedBox(height: 2.h),
                                              Text(
                                                displayMember.relationship,
                                                style: TextStyle(
                                                  fontSize: 11.sp,
                                                  color:
                                                      ZemyoraColors.mutedText,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Icon(
                                          Icons.keyboard_arrow_down_rounded,
                                          size: 20.sp,
                                          color: ZemyoraColors.mutedText,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            SizedBox(height: 16.h),

                            // 4 medical history cards
                            _HistoryFieldCard(
                              icon: Icons.favorite_border_rounded,
                              title: 'Existing conditions',
                              value: _displayValue(_history.chronicConditions),
                              hasValue: _history.chronicConditions.isNotEmpty,
                            ),
                            SizedBox(height: 12.h),
                            _HistoryFieldCard(
                              icon: Icons.verified_user_outlined,
                              title: 'Allergies',
                              value: _displayValue(_history.allergies),
                              hasValue: _history.allergies.isNotEmpty,
                            ),
                            SizedBox(height: 12.h),
                            _HistoryFieldCard(
                              icon: Icons.description_outlined,
                              title: 'Current medications',
                              value: _displayValue(_history.currentMedications),
                              hasValue: _history.currentMedications.isNotEmpty,
                            ),
                            SizedBox(height: 12.h),
                            _HistoryFieldCard(
                              icon: Icons.medical_services_outlined,
                              title: 'Past surgeries',
                              value: _displayValue(_history.surgicalHistory),
                              hasValue: _history.surgicalHistory.isNotEmpty,
                            ),
                            SizedBox(height: 20.h),

                            // Privacy note
                            Row(
                              children: [
                                Icon(
                                  Icons.lock_outline_rounded,
                                  size: 18.sp,
                                  color: ZemyoraColors.mutedText,
                                ),
                                SizedBox(width: 10.w),
                                Expanded(
                                  child: Text(
                                    'Shared only with authorised care providers.',
                                    style: TextStyle(
                                      fontSize: 11.sp,
                                      color: ZemyoraColors.mutedText,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Edit medical history CTA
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
                            final profileId = (displayMember != null &&
                                    !displayMember.isSelf)
                                ? displayMember.patientProfileId
                                : null;
                            final updated =
                                await Navigator.of(context).pushNamed(
                              EditMedicalHistoryScreen.routeName,
                              arguments: EditMedicalHistoryArgs(
                                patientName:
                                    displayMember?.name ?? 'Myself',
                                patientProfileId: profileId,
                                history: _history,
                              ),
                            );
                            if (!mounted) return;
                            if (updated is MedicalHistoryModel) {
                              setState(() => _history = updated);
                            } else {
                              _loadHistoryForSelected();
                            }
                          },
                          borderRadius: BorderRadius.circular(28.r),
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 24.w),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Text(
                                  'Edit medical history',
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

class _HistoryFieldCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final bool hasValue;

  const _HistoryFieldCard({
    required this.icon,
    required this.title,
    required this.value,
    this.hasValue = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 18.h),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF9F4).withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.92),
          width: 1.1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 1.h),
            child: Icon(
              icon,
              size: 21.sp,
              color: ZemyoraColors.forestGreen,
            ),
          ),
          SizedBox(width: 14.w),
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
                SizedBox(height: 6.h),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: hasValue ? FontWeight.w500 : FontWeight.w400,
                    color: hasValue
                        ? ZemyoraColors.bodyDark
                        : ZemyoraColors.mutedText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
