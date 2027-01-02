import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:zemyora/features/profile/model/profile_sub_models.dart';
import 'package:zemyora/features/profile/repo/profile_repo.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/widgets/app_custom_text_field.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Edit Family Member Screen in the Profile & Account Settings feature.
/// Uses APIs: PATCH /api/v1/accounts/me/, PATCH /api/v1/accounts/family-members/{id}/.
class EditFamilyMemberScreen extends StatefulWidget {
  static const String routeName = '/edit-family-member';

  final ProfileFamilyMember member;

  const EditFamilyMemberScreen({
    super.key,
    required this.member,
  });

  @override
  State<EditFamilyMemberScreen> createState() => _EditFamilyMemberScreenState();
}

class _EditFamilyMemberScreenState extends State<EditFamilyMemberScreen> {
  final ProfileRepo _repo = ProfileRepo();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late String _dobLabel;
  DateTime? _selectedDob;
  late String _relationship;
  late String _gender;
  bool _isSaving = false;

  static const _relationships = [
    'Myself',
    'Parent',
    'Mother',
    'Father',
    'Spouse',
    'Child',
    'Sibling',
    'Other',
  ];

  static const Map<String, String> _relationshipApiMap = {
    'Parent': 'PARENT',
    'Mother': 'PARENT',
    'Father': 'PARENT',
    'Spouse': 'SPOUSE',
    'Child': 'CHILD',
    'Sibling': 'SIBLING',
    'Other': 'OTHER',
  };

  static const _genders = ['Female', 'Male', 'Other'];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.member.name);
    _phoneController = TextEditingController(text: widget.member.phoneE164);
    _dobLabel = widget.member.dob;
    _selectedDob = _tryParseDob(widget.member.dob);
    _relationship = _relationships.contains(widget.member.relationship)
        ? widget.member.relationship
        : 'Other';
    _gender =
        _genders.contains(widget.member.gender) ? widget.member.gender : 'Other';
  }

  DateTime? _tryParseDob(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty || trimmed == '-') return null;
    final iso = DateTime.tryParse(trimmed);
    if (iso != null) return iso;
    for (final pattern in const ['d MMMM yyyy', 'd MMM yyyy', 'yyyy-MM-dd']) {
      try {
        return DateFormat(pattern).parse(trimmed);
      } catch (_) {}
    }
    return null;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  /// Updates user selection (pick dob).
  Future<void> _pickDob() async {
    final initial = _selectedDob ?? DateTime(1970, 5, 12);

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
      builder: (ctx, child) {
        return Theme(
          data: Theme.of(ctx).copyWith(
            colorScheme: const ColorScheme.light(
              primary: ZemyoraColors.forestGreen,
              onPrimary: Colors.white,
              surface: ZemyoraColors.creamBadge,
              onSurface: ZemyoraColors.headingDark,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDob = picked;
        _dobLabel = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  /// Handles onSave by calling PATCH /api/v1/accounts/me/.
  Future<void> _onSave() async {
    if (_isSaving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();
    setState(() => _isSaving = true);

    try {
      final name = _nameController.text.trim();
      final rawPhone = _phoneController.text.trim();
      final phoneNumber = rawPhone.isEmpty
          ? ''
          : rawPhone.startsWith('+')
              ? rawPhone
              : '+91$rawPhone';
      final dobApi = _selectedDob != null
          ? DateFormat('yyyy-MM-dd').format(_selectedDob!)
          : (_dobLabel != '-' ? _dobLabel : '');

      ProfileFamilyMember updated;
      if (widget.member.isSelf) {
        final payload = <String, dynamic>{
          'full_name': name,
          if (dobApi.isNotEmpty) 'date_of_birth': dobApi,
          'gender': _gender.toUpperCase(),
        };
        final profile = await _repo.updateProfile(payload);
        updated = ProfileFamilyMember.fromUserProfile(profile);
      } else {
        final payload = <String, dynamic>{
          'full_name': name,
          'relationship': _relationshipApiMap[_relationship] ?? 'OTHER',
          if (dobApi.isNotEmpty) 'date_of_birth': dobApi,
          'gender': _gender.toUpperCase(),
          'phone_number': phoneNumber,
          'is_authorized': widget.member.isAuthorized,
        };
        updated = await _repo.updateFamilyMember(widget.member.id, payload);
      }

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
                    'Family member updated successfully',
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
      Navigator.of(context).pop(updated);
    } catch (e) {
      if (!mounted) return;
      final msg = ApiHelper.extractError(
        e,
        fallback: 'Unable to update family member.',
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
      if (mounted) setState(() => _isSaving = false);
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
          isLoading: _isSaving,
          child: ZemyoraBackground(
            child: SafeArea(
              top: false,
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(20.w, 30.spMin, 20.w, 20.h),
                      child: Form(
                        key: _formKey,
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
                                    'Edit family member',
                                    style: TextStyle(
                                      fontSize: 17.sp,
                                      fontWeight: FontWeight.w700,
                                      color: ZemyoraColors.headingDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 22.h),

                            // Full name
                            Text(
                              'Full name',
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w700,
                                color: ZemyoraColors.headingDark,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            CustomTextField(
                              controller: _nameController,
                              hint: 'Enter full name',
                              padding: EdgeInsets.zero,
                              fillColor: Colors.white.withValues(alpha: 0.96),
                              enableRoundedBorder: true,
                              borderRadius: 16.r,
                              enabledBorderColor: const Color(0xFFE5E8DF),
                              borderColor: ZemyoraColors.forestGreen,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 15.h,
                              ),
                              textStyle: TextStyle(
                                fontSize: 13.5.sp,
                                fontWeight: FontWeight.w600,
                                color: ZemyoraColors.headingDark,
                              ),
                              validator: (v) {
                                if ((v ?? '').trim().isEmpty) {
                                  return 'Please enter full name.';
                                }
                                return null;
                              },
                            ),
                            SizedBox(height: 16.h),

                            // Relationship
                            Text(
                              'Relationship',
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w700,
                                color: ZemyoraColors.headingDark,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 2.h,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.96),
                                borderRadius: BorderRadius.circular(16.r),
                                border: Border.all(
                                  color: const Color(0xFFE5E8DF),
                                  width: 1,
                                ),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: _relationship,
                                  isExpanded: true,
                                  dropdownColor: const Color(0xFFFAF9F4),
                                  borderRadius: BorderRadius.circular(16.r),
                                  icon: Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    size: 20.sp,
                                    color: ZemyoraColors.mutedText,
                                  ),
                                  style: TextStyle(
                                    fontSize: 13.5.sp,
                                    fontWeight: FontWeight.w600,
                                    color: ZemyoraColors.headingDark,
                                  ),
                                  items: _relationships
                                      .map(
                                        (e) => DropdownMenuItem(
                                          value: e,
                                          child: Text(e),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (v) {
                                    if (v != null) {
                                      setState(() => _relationship = v);
                                    }
                                  },
                                ),
                              ),
                            ),
                            SizedBox(height: 16.h),

                            // Date of birth
                            Text(
                              'Date of birth',
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w700,
                                color: ZemyoraColors.headingDark,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Material(
                              color: Colors.white.withValues(alpha: 0.96),
                              borderRadius: BorderRadius.circular(16.r),
                              child: InkWell(
                                onTap: _pickDob,
                                borderRadius: BorderRadius.circular(16.r),
                                child: Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 16.w,
                                    vertical: 15.h,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16.r),
                                    border: Border.all(
                                      color: const Color(0xFFE5E8DF),
                                      width: 1,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          _dobLabel,
                                          style: TextStyle(
                                            fontSize: 13.5.sp,
                                            fontWeight: FontWeight.w600,
                                            color: ZemyoraColors.headingDark,
                                          ),
                                        ),
                                      ),
                                      Icon(
                                        Icons.calendar_today_outlined,
                                        size: 18.sp,
                                        color: ZemyoraColors.forestGreen,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 16.h),

                            // Gender
                            Text(
                              'Gender',
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w700,
                                color: ZemyoraColors.headingDark,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 2.h,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.96),
                                borderRadius: BorderRadius.circular(16.r),
                                border: Border.all(
                                  color: const Color(0xFFE5E8DF),
                                  width: 1,
                                ),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: _gender,
                                  isExpanded: true,
                                  dropdownColor: const Color(0xFFFAF9F4),
                                  borderRadius: BorderRadius.circular(16.r),
                                  icon: Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    size: 20.sp,
                                    color: ZemyoraColors.mutedText,
                                  ),
                                  style: TextStyle(
                                    fontSize: 13.5.sp,
                                    fontWeight: FontWeight.w600,
                                    color: ZemyoraColors.headingDark,
                                  ),
                                  items: _genders
                                      .map(
                                        (e) => DropdownMenuItem(
                                          value: e,
                                          child: Text(e),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (v) {
                                    if (v != null) {
                                      setState(() => _gender = v);
                                    }
                                  },
                                ),
                              ),
                            ),
                            SizedBox(height: 16.h),

                            // Phone number
                            Text(
                              'Phone number (optional)',
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w700,
                                color: ZemyoraColors.headingDark,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            CustomTextField(
                              controller: _phoneController,
                              kbType: TextInputType.phone,
                              hint: '+919876543210',
                              padding: EdgeInsets.zero,
                              fillColor: Colors.white.withValues(alpha: 0.96),
                              enableRoundedBorder: true,
                              borderRadius: 16.r,
                              enabledBorderColor: const Color(0xFFE5E8DF),
                              borderColor: ZemyoraColors.forestGreen,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 15.h,
                              ),
                              textStyle: TextStyle(
                                fontSize: 13.5.sp,
                                fontWeight: FontWeight.w600,
                                color: ZemyoraColors.headingDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Save changes CTA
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
                          onTap: _isSaving ? null : _onSave,
                          borderRadius: BorderRadius.circular(28.r),
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 24.w),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Text(
                                  _isSaving ? 'Saving...' : 'Save changes',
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
