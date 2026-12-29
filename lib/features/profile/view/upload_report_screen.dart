import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:zemyora/features/profile/model/profile_sub_models.dart';
import 'package:zemyora/features/profile/repo/profile_repo.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/widgets/app_custom_text_field.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Upload Report Screen in the Profile & Account Settings feature.
/// Uses APIs: GET /api/v1/accounts/me/, GET /api/v1/accounts/family-members/, POST /api/v1/health-records/documents/.
class UploadReportScreen extends StatefulWidget {
  static const String routeName = '/upload-report';

  const UploadReportScreen({super.key});

  @override
  State<UploadReportScreen> createState() => _UploadReportScreenState();
}

class _UploadReportScreenState extends State<UploadReportScreen> {
  final ProfileRepo _repo = ProfileRepo();
  final _nameController = TextEditingController();
  final _notesController = TextEditingController();
  late final TextEditingController _dateController;

  List<ProfileFamilyMember> _members = [];
  ProfileFamilyMember? _selectedMember;
  String _reportType = 'Lab report';
  DateTime _selectedDate = DateTime.now();
  String? _selectedFilePath;
  String? _selectedFileName;
  bool _isLoadingMembers = true;
  bool _isUploading = false;
  bool _didInitArgs = false;

  static const Map<String, String> _categoryMap = {
    'Lab report': 'LAB_REPORT',
    'Prescription': 'PRESCRIPTION',
    'Imaging': 'IMAGING',
    'Discharge summary': 'DISCHARGE_SUMMARY',
    'Other': 'OTHER',
  };

  @override
  void initState() {
    super.initState();
    _dateController = TextEditingController(
      text: DateFormat('yyyy-MM-dd').format(_selectedDate),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didInitArgs) {
      _didInitArgs = true;
      final arg = ModalRoute.of(context)?.settings.arguments;
      final initialMember = arg is ProfileFamilyMember ? arg : null;
      _loadMembers(initialMember: initialMember);
    }
  }

  /// Handles loadMembers by calling GET /api/v1/accounts/me/, GET /api/v1/accounts/family-members/.
  Future<void> _loadMembers({ProfileFamilyMember? initialMember}) async {
    setState(() => _isLoadingMembers = true);
    try {
      ProfileFamilyMember? owner;
      List<ProfileFamilyMember> familyList = [];

      await Future.wait([
        _repo.getProfile().then((profile) {
          owner = ProfileFamilyMember.fromUserProfile(profile);
        }).catchError((_) {}),
        _repo.getFamilyMembers().then((list) {
          familyList = list;
        }).catchError((_) {}),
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
        if (matched == null) {
          allMembers.add(initialMember);
          matched = initialMember;
        }
      } else if (allMembers.isNotEmpty) {
        matched = allMembers.first;
      }

      setState(() {
        _members = allMembers;
        _selectedMember = matched;
      });
    } finally {
      if (mounted) setState(() => _isLoadingMembers = false);
    }
  }

  /// Updates user selection (pick date).
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      builder: (ctx, child) {
        return Theme(
          data: Theme.of(ctx).copyWith(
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
      setState(() {
        _selectedDate = picked;
        _dateController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  /// Updates user selection (pick file).
  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
      );
      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        if (file.path != null && file.path!.isNotEmpty && mounted) {
          setState(() {
            _selectedFilePath = file.path;
            _selectedFileName = file.name;
            if (_nameController.text.trim().isEmpty) {
              final dot = file.name.lastIndexOf('.');
              _nameController.text =
                  dot > 0 ? file.name.substring(0, dot) : file.name;
            }
          });
        }
      }
    } catch (_) {
      _showToast('Unable to pick file.', isError: true);
    }
  }

  void _showToast(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor:
              isError ? const Color(0xFF9E2A2B) : const Color(0xFF233B2C),
          duration: const Duration(seconds: 3),
          content: Row(
            children: [
              Icon(
                isError
                    ? Icons.error_outline_rounded
                    : Icons.check_circle_rounded,
                color: isError ? Colors.white : const Color(0xFFB7E4C7),
                size: 20.sp,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  message,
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
  }

  /// Handles upload by calling POST /api/v1/health-records/documents/.
  Future<void> _upload() async {
    if (_isUploading) return;
    final title = _nameController.text.trim();
    if (title.isEmpty) {
      _showToast('Please enter a report title.', isError: true);
      return;
    }
    if (_selectedFilePath == null || _selectedFileName == null) {
      _showToast('Please choose a PDF, JPG, or PNG file.', isError: true);
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _isUploading = true);
    try {
      final patientProfileId =
          (_selectedMember != null && !_selectedMember!.isSelf)
              ? _selectedMember!.patientProfileId
              : null;

      final uploaded = await _repo.uploadHealthDocument(
        title: title,
        filePath: _selectedFilePath!,
        fileName: _selectedFileName!,
        category: _categoryMap[_reportType] ?? 'OTHER',
        recordedDate: _dateController.text.trim(),
        patientProfileId: patientProfileId,
        notes: _notesController.text.trim(),
        patientName: _selectedMember?.name ?? '',
      );

      if (!mounted) return;
      _showToast('Report uploaded successfully');
      Navigator.of(context).pop(uploaded);
    } catch (e) {
      final msg = ApiHelper.extractError(
        e,
        fallback: 'Unable to upload report.',
      );
      _showToast(msg, isError: true);
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _notesController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ZemyoraLoadingOverlay(
        isLoading: _isLoadingMembers || _isUploading,
        child: ZemyoraBackground(
          child: SafeArea(
            child: Column(
              children: [
                const ZemyoraPageHeader(title: 'Upload report'),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                    children: [
                      if (_members.isNotEmpty && _selectedMember != null) ...[
                        Text(
                          'Patient',
                          style: TextStyle(
                            fontSize: 12.5.sp,
                            fontWeight: FontWeight.w700,
                            color: ZemyoraColors.headingDark,
                          ),
                        ),
                        SizedBox(height: 6.h),
                        ZemyoraCard(
                          padding: EdgeInsets.symmetric(horizontal: 14.w),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<ProfileFamilyMember>(
                              value: _selectedMember,
                              isExpanded: true,
                              dropdownColor: const Color(0xFFFAF9F4),
                              borderRadius: BorderRadius.circular(16.r),
                              icon: Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: ZemyoraColors.mutedText,
                                size: 20.sp,
                              ),
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: ZemyoraColors.headingDark,
                              ),
                              items: _members
                                  .map(
                                    (m) => DropdownMenuItem(
                                      value: m,
                                      child: Text(
                                        '${m.name} (${m.relationship})',
                                        style: TextStyle(
                                          fontSize: 14.sp,
                                          fontWeight: FontWeight.w600,
                                          color: ZemyoraColors.headingDark,
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) {
                                  setState(() => _selectedMember = v);
                                }
                              },
                            ),
                          ),
                        ),
                        SizedBox(height: 12.h),
                      ],
                      Text(
                        'Report type',
                        style: TextStyle(
                          fontSize: 12.5.sp,
                          fontWeight: FontWeight.w700,
                          color: ZemyoraColors.headingDark,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      ZemyoraCard(
                        padding: EdgeInsets.symmetric(horizontal: 14.w),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _reportType,
                            isExpanded: true,
                            dropdownColor: const Color(0xFFFAF9F4),
                            borderRadius: BorderRadius.circular(16.r),
                            icon: Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: ZemyoraColors.mutedText,
                              size: 20.sp,
                            ),
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              color: ZemyoraColors.headingDark,
                            ),
                            items: _categoryMap.keys
                                .map(
                                  (e) => DropdownMenuItem(
                                    value: e,
                                    child: Text(
                                      e,
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w600,
                                        color: ZemyoraColors.headingDark,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _reportType = v);
                            },
                          ),
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Text(
                        'Report name',
                        style: TextStyle(
                          fontSize: 12.5.sp,
                          fontWeight: FontWeight.w700,
                          color: ZemyoraColors.headingDark,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      CustomTextField(
                        controller: _nameController,
                        hint: 'e.g., Blood test report',
                        padding: EdgeInsets.zero,
                        fillColor: Colors.white,
                        enableRoundedBorder: true,
                        borderRadius: 14.r,
                        enabledBorderColor: const Color(0xFFE3E8DC),
                        borderColor: ZemyoraColors.forestGreen,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 14.h,
                        ),
                        textStyle: TextStyle(
                          fontSize: 14.sp,
                          color: ZemyoraColors.headingDark,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Text(
                        'Report date',
                        style: TextStyle(
                          fontSize: 12.5.sp,
                          fontWeight: FontWeight.w700,
                          color: ZemyoraColors.headingDark,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      GestureDetector(
                        onTap: _pickDate,
                        child: AbsorbPointer(
                          child: CustomTextField(
                            controller: _dateController,
                            hint: 'YYYY-MM-DD',
                            padding: EdgeInsets.zero,
                            fillColor: Colors.white,
                            enableRoundedBorder: true,
                            borderRadius: 14.r,
                            enabledBorderColor: const Color(0xFFE3E8DC),
                            borderColor: ZemyoraColors.forestGreen,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 14.w,
                              vertical: 14.h,
                            ),
                            textStyle: TextStyle(
                              fontSize: 14.sp,
                              color: ZemyoraColors.headingDark,
                            ),
                            suffixWidget: Icon(
                              Icons.calendar_today_outlined,
                              size: 18.sp,
                              color: ZemyoraColors.forestGreen,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Text(
                        'Notes (optional)',
                        style: TextStyle(
                          fontSize: 12.5.sp,
                          fontWeight: FontWeight.w700,
                          color: ZemyoraColors.headingDark,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      CustomTextField(
                        controller: _notesController,
                        hint: 'Add any relevant notes',
                        minLines: 2,
                        numberOfLines: 3,
                        padding: EdgeInsets.zero,
                        fillColor: Colors.white,
                        enableRoundedBorder: true,
                        borderRadius: 14.r,
                        enabledBorderColor: const Color(0xFFE3E8DC),
                        borderColor: ZemyoraColors.forestGreen,
                        contentPadding: EdgeInsets.all(14.w),
                        textStyle: TextStyle(
                          fontSize: 13.5.sp,
                          color: ZemyoraColors.headingDark,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      const ZemyoraSectionTitle(title: 'Attach report'),
                      SizedBox(height: 8.h),
                      ZemyoraCard(
                        onTap: _pickFile,
                        child: Column(
                          children: [
                            Icon(
                              Icons.upload_file_rounded,
                              size: 32.sp,
                              color: ZemyoraColors.forestGreen,
                            ),
                            SizedBox(height: 6.h),
                            Text(
                              'Choose file',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w700,
                                color: ZemyoraColors.headingDark,
                              ),
                            ),
                            Text(
                              'PDF, JPG or PNG',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: ZemyoraColors.mutedText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_selectedFileName != null) ...[
                        SizedBox(height: 10.h),
                        ZemyoraCard(
                          child: Row(
                            children: [
                              Icon(
                                _selectedFileName!
                                        .toLowerCase()
                                        .endsWith('.pdf')
                                    ? Icons.picture_as_pdf_outlined
                                    : Icons.image_outlined,
                                color: ZemyoraColors.forestGreen,
                              ),
                              SizedBox(width: 10.w),
                              Expanded(
                                child: Text(
                                  _selectedFileName!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: ZemyoraColors.headingDark,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () => setState(() {
                                  _selectedFilePath = null;
                                  _selectedFileName = null;
                                }),
                                child: const Text(
                                  'Remove',
                                  style: TextStyle(color: Color(0xFF9E2A2B)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                  child: ZemyoraPrimaryButton(
                    label: _isUploading ? 'Uploading...' : 'Upload document',
                    onPressed: _isUploading ? () {} : _upload,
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
