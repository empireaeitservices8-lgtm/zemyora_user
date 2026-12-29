import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/profile/model/profile_sub_models.dart';
import 'package:zemyora/features/profile/repo/profile_repo.dart';
import 'package:zemyora/features/profile/view/report_details_screen.dart';
import 'package:zemyora/features/profile/view/upload_report_screen.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Health Records Screen in the Profile & Account Settings feature.
/// Uses APIs: GET /api/v1/accounts/me/, GET /api/v1/accounts/family-members/, GET /api/v1/health-records/documents/.
class HealthRecordsScreen extends StatefulWidget {
  static const String routeName = '/health-records';

  const HealthRecordsScreen({super.key});

  @override
  State<HealthRecordsScreen> createState() => _HealthRecordsScreenState();
}

class _HealthRecordsScreenState extends State<HealthRecordsScreen> {
  final ProfileRepo _repo = ProfileRepo();
  List<ProfileFamilyMember> _members = [];
  ProfileFamilyMember? _selectedMember;
  List<HealthReportItem> _documents = [];
  bool _isLoading = true;
  String? _errorMessage;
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

  /// Handles loadInitial by calling GET /api/v1/accounts/me/, GET /api/v1/accounts/family-members/, GET /api/v1/health-records/documents/.
  Future<void> _loadInitial({ProfileFamilyMember? initialMember}) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      if (initialMember != null) {
        _selectedMember = initialMember;
      }
    });

    try {
      ProfileFamilyMember? owner;
      List<ProfileFamilyMember> familyList = [];
      List<HealthReportItem> docs = [];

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
            .getHealthDocuments(
              patientProfileId: initialProfileId,
              patientName: initialMember?.name ?? '',
            )
            .then((list) {
          docs = list;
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
        if (matched == null) {
          allMembers.add(initialMember);
          matched = initialMember;
        }
      } else if (allMembers.isNotEmpty) {
        matched = allMembers.first;
      }

      final displayName = matched?.name ?? '';
      if (displayName.isNotEmpty) {
        docs = docs
            .map(
              (d) => HealthReportItem(
                id: d.id,
                patientProfile: d.patientProfile,
                title: d.title,
                date: d.date,
                type: d.type,
                patient: displayName,
                originalFilename: d.originalFilename,
                mimeType: d.mimeType,
                sizeBytes: d.sizeBytes,
                notes: d.notes,
                reportUrl: d.reportUrl,
                createdAt: d.createdAt,
              ),
            )
            .toList();
      }

      setState(() {
        _members = allMembers;
        _selectedMember = matched;
        _documents = docs;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = ApiHelper.extractError(
          e,
          fallback: 'Unable to load health records.',
        );
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// Handles loadDocumentsForSelected by calling GET /api/v1/health-records/documents/.
  Future<void> _loadDocumentsForSelected() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final profileId =
          (_selectedMember != null && !_selectedMember!.isSelf)
              ? _selectedMember!.patientProfileId
              : null;
      final docs = await _repo.getHealthDocuments(
        patientProfileId: profileId,
        patientName: _selectedMember?.name ?? '',
      );
      if (!mounted) return;
      setState(() => _documents = docs);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = ApiHelper.extractError(
          e,
          fallback: 'Unable to load health records.',
        );
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ZemyoraLoadingOverlay(
        isLoading: _isLoading,
        child: ZemyoraBackground(
          child: SafeArea(
            child: Column(
              children: [
                const ZemyoraPageHeader(title: 'Health records'),
                Expanded(
                  child: RefreshIndicator(
                    color: ZemyoraColors.forestGreen,
                    onRefresh: _loadDocumentsForSelected,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                      children: [
                        if (_members.isNotEmpty && _selectedMember != null)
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
                                  if (v != null && v != _selectedMember) {
                                    setState(() => _selectedMember = v);
                                    _loadDocumentsForSelected();
                                  }
                                },
                              ),
                            ),
                          ),
                        SizedBox(height: 16.h),
                        const ZemyoraSectionTitle(title: 'Your documents'),
                        SizedBox(height: 8.h),
                        if (_errorMessage != null && _documents.isEmpty)
                          ZemyoraCard(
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
                                SizedBox(height: 8.h),
                                TextButton(
                                  onPressed: _loadDocumentsForSelected,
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
                        else if (!_isLoading && _documents.isEmpty)
                          ZemyoraCard(
                            padding: EdgeInsets.symmetric(
                              horizontal: 18.w,
                              vertical: 24.h,
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.folder_open_rounded,
                                  size: 32.sp,
                                  color: ZemyoraColors.mutedText,
                                ),
                                SizedBox(height: 8.h),
                                Text(
                                  'No health records uploaded yet',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w700,
                                    color: ZemyoraColors.headingDark,
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  'Upload lab reports or prescriptions to keep them handy.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: ZemyoraColors.mutedText,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          ..._documents.map(
                            (doc) => Padding(
                              padding: EdgeInsets.only(bottom: 10.h),
                              child: ZemyoraCard(
                                onTap: () {
                                  Navigator.of(context).pushNamed(
                                    ReportDetailsScreen.routeName,
                                    arguments: doc,
                                  );
                                },
                                child: Row(
                                  children: [
                                    Container(
                                      width: 42.w,
                                      height: 42.w,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE9EEDF),
                                        borderRadius:
                                            BorderRadius.circular(12.r),
                                      ),
                                      child: const Icon(
                                        Icons.description_outlined,
                                        color: ZemyoraColors.forestGreen,
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            doc.title,
                                            style: TextStyle(
                                              fontSize: 14.5.sp,
                                              fontWeight: FontWeight.w700,
                                              color: ZemyoraColors.headingDark,
                                            ),
                                          ),
                                          SizedBox(height: 2.h),
                                          Text(
                                            '${doc.date} • ${doc.type}',
                                            style: TextStyle(
                                              fontSize: 12.sp,
                                              color: ZemyoraColors.mutedText,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      Icons.chevron_right_rounded,
                                      color: ZemyoraColors.mutedText,
                                      size: 20.sp,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                  child: ZemyoraPrimaryButton(
                    label: 'Upload report',
                    onPressed: () async {
                      await Navigator.of(context).pushNamed(
                        UploadReportScreen.routeName,
                        arguments: _selectedMember,
                      );
                      if (mounted) {
                        _loadDocumentsForSelected();
                      }
                    },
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
