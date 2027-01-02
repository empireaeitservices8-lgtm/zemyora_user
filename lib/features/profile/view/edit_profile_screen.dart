import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:zemyora/features/profile/model/user_profile_model.dart';
import 'package:zemyora/features/profile/repo/profile_repo.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Edit Profile Screen in the Profile & Account Settings feature.
/// Uses APIs: GET /api/v1/accounts/me/, PATCH /api/v1/accounts/me/.
class EditProfileScreen extends StatefulWidget {
  static const String routeName = '/edit-profile';

  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final ProfileRepo _repo = ProfileRepo();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _dobController = TextEditingController();
  final _emailController = TextEditingController();

  final List<String> _genderOptions = ['Female', 'Male', 'Other'];
  final List<String> _countryOptions = ['India', 'UAE', 'UK', 'USA'];
  final List<String> _timezoneOptions = [
    'Asia/Kolkata (IST)',
    'UTC',
    'Asia/Dubai',
  ];

  String? _gender;
  String _country = 'India';
  String _timezone = 'Asia/Kolkata (IST)';
  bool _isLoading = false;
  bool _isSaving = false;
  bool _didInitArgs = false;

  final ImagePicker _picker = ImagePicker();
  XFile? _profileImage;
  String _avatarUrl = '';

  @override
  void initState() {
    super.initState();
    _nameController.addListener(_onNameChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didInitArgs) {
      _didInitArgs = true;
      final arg = ModalRoute.of(context)?.settings.arguments;
      if (arg is UserProfileModel) {
        _applyProfile(arg);
      }
      _fetchProfile();
    }
  }

  /// Handles user action: on name changed.
  void _onNameChanged() {
    if (mounted) setState(() {});
  }

  String get _initials {
    final name = _nameController.text.trim();
    if (name.isEmpty) return 'Z';
    final parts = name.split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String? _mapGender(String? raw) {
    final v = (raw ?? '').trim().toUpperCase();
    if (v.isEmpty) return null;
    if (v == 'FEMALE' || v == 'F') return 'Female';
    if (v == 'MALE' || v == 'M') return 'Male';
    if (v == 'OTHER') return 'Other';
    final formatted = v[0] + v.substring(1).toLowerCase();
    if (!_genderOptions.contains(formatted)) {
      _genderOptions.add(formatted);
    }
    return formatted;
  }

  String _mapCountry(String raw) {
    final v = raw.trim().toUpperCase();
    String label;
    switch (v) {
      case 'IN':
      case 'INDIA':
        label = 'India';
        break;
      case 'AE':
      case 'UAE':
        label = 'UAE';
        break;
      case 'GB':
      case 'UK':
      case 'UNITED KINGDOM':
        label = 'UK';
        break;
      case 'US':
      case 'USA':
      case 'UNITED STATES':
        label = 'USA';
        break;
      default:
        label = raw.trim().isEmpty ? 'India' : raw.trim();
    }
    if (!_countryOptions.contains(label)) {
      _countryOptions.add(label);
    }
    return label;
  }

  String _mapTimezone(String raw) {
    final v = raw.trim();
    String label;
    if (v.isEmpty || v == 'Asia/Kolkata') {
      label = 'Asia/Kolkata (IST)';
    } else if (v == 'UTC') {
      label = 'UTC';
    } else if (v == 'Asia/Dubai') {
      label = 'Asia/Dubai';
    } else {
      label = v;
    }
    if (!_timezoneOptions.contains(label)) {
      _timezoneOptions.add(label);
    }
    return label;
  }

  String _countryToCode(String label) {
    switch (label) {
      case 'India':
        return 'IN';
      case 'UAE':
        return 'AE';
      case 'UK':
        return 'GB';
      case 'USA':
        return 'US';
      default:
        return label;
    }
  }

  String _timezoneToIana(String label) {
    if (label == 'Asia/Kolkata (IST)') return 'Asia/Kolkata';
    return label;
  }

  /// Handles saveChanges by calling PATCH /api/v1/accounts/me/.
  Future<void> _saveChanges() async {
    if (_isSaving) return;
    final fullName = _nameController.text.trim();
    if (fullName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(duration: const Duration(seconds: 1), content: Text('Please enter your full name')),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final payload = <String, dynamic>{
        'full_name': fullName,
        'country': _countryToCode(_country),
        'timezone': _timezoneToIana(_timezone),
      };
      final email = _emailController.text.trim();
      if (email.isNotEmpty) {
        payload['email'] = email;
      }
      final dob = _dobController.text.trim();
      if (dob.isNotEmpty) {
        payload['date_of_birth'] = dob;
      }
      if (_gender != null && _gender!.isNotEmpty) {
        payload['gender'] = _gender!.toUpperCase();
      }

      final updated = await _repo.updateProfile(payload);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF233B2C),
            duration: const Duration(seconds: 1),
            content: Row(
              children: [
                Icon(
                  Icons.check_circle_rounded,
                  color: const Color(0xFFB7E4C7),
                  size: 20.sp,
                ),
                SizedBox(width: 10.w),
                const Expanded(
                  child: Text(
                    'Profile updated successfully',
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
        fallback: 'Unable to update profile.',
      );
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF9E2A2B),
            duration: const Duration(seconds: 1),
            content: Row(
              children: [
                Icon(
                  Icons.error_outline_rounded,
                  color: Colors.white,
                  size: 20.sp,
                ),
                SizedBox(width: 10.w),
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

  void _applyProfile(UserProfileModel profile) {
    final pp = profile.patientProfile;
    final fullName = profile.fullName.isNotEmpty
        ? profile.fullName
        : (pp?.fullName ?? '');
    _nameController.text = fullName;
    _phoneController.text = profile.phoneE164;
    _dobController.text = (pp?.dateOfBirth ?? '').trim();
    _emailController.text = profile.email;
    _gender = _mapGender(pp?.gender);
    _country = _mapCountry(profile.country);
    _timezone = _mapTimezone(profile.timezone);
    _avatarUrl = profile.avatarUrl;
  }

  /// Handles fetchProfile by calling GET /api/v1/accounts/me/.
  Future<void> _fetchProfile() async {
    setState(() => _isLoading = true);
    try {
      final profile = await _repo.getProfile();
      if (!mounted) return;
      setState(() {
        _applyProfile(profile);
      });
    } catch (_) {
      // Keep any pre-populated data on error.
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  /// Updates user selection (pick dob).
  Future<void> _pickDob() async {
    final parsed = DateTime.tryParse(_dobController.text.trim());
    final picked = await showDatePicker(
      context: context,
      initialDate: parsed ?? DateTime(1998, 1, 1),
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: ZemyoraColors.forestGreen,
              onPrimary: Colors.white,
              surface: Color(0xFFFAF9F4),
              onSurface: ZemyoraColors.headingDark,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && mounted) {
      final yyyy = picked.year.toString().padLeft(4, '0');
      final mm = picked.month.toString().padLeft(2, '0');
      final dd = picked.day.toString().padLeft(2, '0');
      setState(() {
        _dobController.text = '$yyyy-$mm-$dd';
      });
    }
  }

  /// Picks a photo from camera/gallery and uploads it via PATCH /api/v1/accounts/me/ (form-data `photo`).
  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1024,
      );
      if (file == null || !mounted) return;
      setState(() {
        _profileImage = file;
        _isSaving = true;
      });
      final updated = await _repo.uploadProfilePhoto(file.path);
      if (!mounted) return;
      setState(() {
        _avatarUrl = updated.avatarUrl;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF233B2C),
            duration: const Duration(seconds: 1),
            content: Row(
              children: [
                Icon(
                  Icons.check_circle_rounded,
                  color: const Color(0xFFB7E4C7),
                  size: 20.sp,
                ),
                SizedBox(width: 10.w),
                const Expanded(
                  child: Text(
                    'Profile photo updated',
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
    } catch (e) {
      if (mounted) {
        final msg = ApiHelper.extractError(
          e,
          fallback: 'Unable to upload profile photo.',
        );
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              backgroundColor: const Color(0xFF9E2A2B),
              duration: const Duration(seconds: 1),
              content: Text(
                msg,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showPhotoOptions() {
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
                'Change profile photo',
                style: TextStyle(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w800,
                  color: ZemyoraColors.headingDark,
                ),
              ),
              SizedBox(height: 12.h),
              ListTile(
                leading: const Icon(
                  Icons.camera_alt_outlined,
                  color: ZemyoraColors.forestGreen,
                ),
                title: Text(
                  'Take photo',
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    color: ZemyoraColors.headingDark,
                  ),
                ),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickPhoto(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.photo_library_outlined,
                  color: ZemyoraColors.forestGreen,
                ),
                title: Text(
                  'Choose from gallery',
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    color: ZemyoraColors.headingDark,
                  ),
                ),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickPhoto(ImageSource.gallery);
                },
              ),
              if (_profileImage != null)
                ListTile(
                  leading: const Icon(
                    Icons.delete_outline_rounded,
                    color: Color(0xFF9E3B3B),
                  ),
                  title: const Text(
                    'Remove photo',
                    style: TextStyle(color: Color(0xFF9E3B3B)),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    setState(() => _profileImage = null);
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _nameController.removeListener(_onNameChanged);
    _nameController.dispose();
    _phoneController.dispose();
    _dobController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ZemyoraLoadingOverlay(
        isLoading: _isLoading || _isSaving,
        child: ZemyoraBackground(
          child: SafeArea(
            child: Column(
              children: [
                const ZemyoraPageHeader(title: 'Edit profile'),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                  children: [
                    Center(
                      child: GestureDetector(
                        onTap: _showPhotoOptions,
                        child: Column(
                          children: [
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                CircleAvatar(
                                  radius: 38.r,
                                  backgroundColor: const Color(0xFFE9EEDF),
                                  backgroundImage: _profileImage != null
                                      ? FileImage(File(_profileImage!.path))
                                      : (_avatarUrl.isNotEmpty
                                          ? NetworkImage(_avatarUrl)
                                              as ImageProvider
                                          : null),
                                  child: (_profileImage == null &&
                                          _avatarUrl.isEmpty)
                                      ? Text(
                                          _initials,
                                          style: TextStyle(
                                            fontSize: 20.sp,
                                            fontWeight: FontWeight.w800,
                                            color: ZemyoraColors.forestGreen,
                                          ),
                                        )
                                      : null,
                                ),
                                Positioned(
                                  right: -2.w,
                                  bottom: -2.h,
                                  child: Container(
                                    width: 28.w,
                                    height: 28.w,
                                    decoration: BoxDecoration(
                                      color: ZemyoraColors.forestGreen,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 2,
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.camera_alt_outlined,
                                      size: 14.sp,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              'Change photo',
                              style: TextStyle(
                                fontSize: 12.5.sp,
                                fontWeight: FontWeight.w700,
                                color: ZemyoraColors.forestGreen,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 16.h),
                    _LabeledInput(
                      label: 'Full name',
                      hint: 'Enter full name',
                      controller: _nameController,
                    ),
                    if (_phoneController.text.isNotEmpty)
                      _LabeledInput(
                        label: 'Phone number',
                        controller: _phoneController,
                        readOnly: true,
                      ),
                    _LabeledInput(
                      label: 'Date of birth',
                      hint: 'YYYY-MM-DD',
                      controller: _dobController,
                      readOnly: true,
                      onTap: _pickDob,
                      suffixIcon: Icon(
                        Icons.calendar_today_outlined,
                        size: 18.sp,
                        color: ZemyoraColors.mutedText,
                      ),
                    ),
                    _LabeledDropdown(
                      label: 'Gender',
                      hint: 'Select gender',
                      value: _gender,
                      items: _genderOptions,
                      onChanged: (v) => setState(() => _gender = v),
                    ),
                    _LabeledInput(
                      label: 'Email (optional)',
                      hint: 'Enter email',
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    _LabeledDropdown(
                      label: 'Country / region',
                      value: _country,
                      items: _countryOptions,
                      onChanged: (v) {
                        if (v != null) setState(() => _country = v);
                      },
                    ),
                    _LabeledDropdown(
                      label: 'Time zone',
                      value: _timezone,
                      items: _timezoneOptions,
                      onChanged: (v) {
                        if (v != null) setState(() => _timezone = v);
                      },
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                child: ZemyoraPrimaryButton(
                  label: _isSaving ? 'Saving...' : 'Save changes',
                  onPressed: _isSaving ? () {} : _saveChanges,
                ),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}

class _LabeledInput extends StatelessWidget {
  final String label;
  final String? hint;
  final TextEditingController controller;
  final bool readOnly;
  final VoidCallback? onTap;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;

  const _LabeledInput({
    required this.label,
    required this.controller,
    this.hint,
    this.readOnly = false,
    this.onTap,
    this.suffixIcon,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5.sp,
              fontWeight: FontWeight.w700,
              color: ZemyoraColors.headingDark,
            ),
          ),
          SizedBox(height: 6.h),
          TextField(
            controller: controller,
            readOnly: readOnly,
            onTap: onTap,
            keyboardType: keyboardType,
            style: TextStyle(
              fontSize: 14.sp,
              color: readOnly && onTap == null
                  ? ZemyoraColors.mutedText
                  : ZemyoraColors.headingDark,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(
                fontSize: 13.5.sp,
                color: ZemyoraColors.mutedText.withValues(alpha: 0.7),
              ),
              suffixIcon: suffixIcon,
              filled: true,
              fillColor: readOnly && onTap == null
                  ? const Color(0xFFF3F4EE)
                  : Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14.r),
                borderSide: const BorderSide(color: Color(0xFFE3E8DC)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14.r),
                borderSide: const BorderSide(color: Color(0xFFE3E8DC)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14.r),
                borderSide: const BorderSide(
                  color: ZemyoraColors.forestGreen,
                  width: 1.2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LabeledDropdown extends StatelessWidget {
  final String label;
  final String? hint;
  final String? value;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  const _LabeledDropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5.sp,
              fontWeight: FontWeight.w700,
              color: ZemyoraColors.headingDark,
            ),
          ),
          SizedBox(height: 6.h),
          ZemyoraCard(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 2.h),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: value,
                isExpanded: true,
                dropdownColor: const Color(0xFFFAF9F4),
                borderRadius: BorderRadius.circular(16.r),
                icon: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: ZemyoraColors.mutedText,
                  size: 20.sp,
                ),
                hint: hint != null
                    ? Text(
                        hint!,
                        style: TextStyle(
                          fontSize: 13.5.sp,
                          color: ZemyoraColors.mutedText.withValues(alpha: 0.7),
                        ),
                      )
                    : null,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: ZemyoraColors.headingDark,
                ),
                items: items
                    .map(
                      (e) => DropdownMenuItem(
                        value: e,
                        child: Text(
                          e,
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: ZemyoraColors.headingDark,
                          ),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
