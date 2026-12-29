import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/my_appointments/model/prescription_model.dart';
import 'package:zemyora/features/my_appointments/repo/my_appointments_repo.dart';
import 'package:zemyora/features/my_appointments/view/prescription_screen.dart';
import 'package:zemyora/features/profile/model/profile_sub_models.dart';
import 'package:zemyora/features/profile/repo/profile_repo.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Prescriptions List Screen in the My Appointments & Care Plans feature.
/// Uses APIs: GET /api/v1/prescriptions/, GET /api/v1/accounts/me/, GET /api/v1/accounts/family-members/.
class PrescriptionsListScreen extends StatefulWidget {
  static const String routeName = '/prescriptions-list';

  const PrescriptionsListScreen({super.key});

  @override
  State<PrescriptionsListScreen> createState() =>
      _PrescriptionsListScreenState();
}

class _PrescriptionsListScreenState extends State<PrescriptionsListScreen> {
  final MyAppointmentsRepo _appointmentsRepo = MyAppointmentsRepo();
  final ProfileRepo _profileRepo = ProfileRepo();
  final TextEditingController _searchController = TextEditingController();

  List<ProfileFamilyMember> _members = [];
  ProfileFamilyMember? _selectedMember;
  List<PrescriptionSummaryModel> _prescriptions = [];
  String _query = '';
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadInitial();
  }

  /// Handles loadInitial by calling GET /api/v1/prescriptions/, GET /api/v1/accounts/me/, GET /api/v1/accounts/family-members/.
  Future<void> _loadInitial() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      ProfileFamilyMember? owner;
      List<ProfileFamilyMember> familyList = [];
      List<Map<String, dynamic>> rawPrescriptions = [];

      await Future.wait([
        _profileRepo.getProfile().then((profile) {
          owner = ProfileFamilyMember.fromUserProfile(profile);
        }).catchError((_) {}),
        _profileRepo.getFamilyMembers().then((list) {
          familyList = list;
        }).catchError((_) {}),
        _appointmentsRepo.getPrescriptions().then((list) {
          rawPrescriptions = list;
        }),
      ]);

      if (!mounted) return;
      final allMembers = [
        if (owner != null) owner!,
        ...familyList,
      ];
      setState(() {
        _members = allMembers;
        _selectedMember = allMembers.isNotEmpty ? allMembers.first : null;
        _prescriptions = rawPrescriptions
            .map(PrescriptionSummaryModel.fromJson)
            .toList();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = ApiHelper.extractError(
          e,
          fallback: 'Unable to load prescriptions.',
        );
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// Handles loadPrescriptionsForSelected by calling GET /api/v1/prescriptions/.
  Future<void> _loadPrescriptionsForSelected() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final profileId =
          (_selectedMember != null && !_selectedMember!.isSelf)
              ? _selectedMember!.patientProfileId
              : null;
      final raw = await _appointmentsRepo.getPrescriptions(
        patientProfileId: profileId,
      );
      if (!mounted) return;
      setState(() {
        _prescriptions =
            raw.map(PrescriptionSummaryModel.fromJson).toList();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = ApiHelper.extractError(
          e,
          fallback: 'Unable to load prescriptions.',
        );
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final filtered = _prescriptions.where((item) {
      if (q.isEmpty) return true;
      return item.doctorName.toLowerCase().contains(q) ||
          item.formattedConsultationType.toLowerCase().contains(q) ||
          item.formattedDate.toLowerCase().contains(q) ||
          item.diagnosis.toLowerCase().contains(q) ||
          item.prescriptionNumber.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      body: ZemyoraLoadingOverlay(
        isLoading: _isLoading,
        child: ZemyoraBackground(
          child: SafeArea(
            child: Column(
              children: [
                const ZemyoraPageHeader(title: 'Prescriptions'),
                Expanded(
                  child: RefreshIndicator(
                    color: ZemyoraColors.forestGreen,
                    onRefresh: _loadPrescriptionsForSelected,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                      children: [
                        Text(
                          'Your prescriptions',
                          style: TextStyle(
                            fontSize: 22.sp,
                            fontWeight: FontWeight.w800,
                            color: ZemyoraColors.headingDark,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'Prescriptions issued after your consultations.',
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: ZemyoraColors.mutedText,
                          ),
                        ),
                        SizedBox(height: 14.h),
                        TextField(
                          controller: _searchController,
                          onChanged: (v) => setState(() => _query = v),
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: ZemyoraColors.headingDark,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Search prescriptions',
                            hintStyle: TextStyle(
                              fontSize: 13.5.sp,
                              color: ZemyoraColors.mutedText,
                            ),
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              color: ZemyoraColors.mutedText,
                            ),
                            filled: true,
                            fillColor: Colors.white.withValues(alpha: 0.9),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16.r),
                              borderSide:
                                  const BorderSide(color: Color(0xFFE3E8DC)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16.r),
                              borderSide:
                                  const BorderSide(color: Color(0xFFE3E8DC)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16.r),
                              borderSide: const BorderSide(
                                color: ZemyoraColors.forestGreen,
                              ),
                            ),
                          ),
                        ),
                        if (_members.isNotEmpty && _selectedMember != null) ...[
                          SizedBox(height: 10.h),
                          ZemyoraCard(
                            padding: EdgeInsets.symmetric(
                              horizontal: 14.w,
                              vertical: 4.h,
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<ProfileFamilyMember>(
                                value: _selectedMember,
                                isExpanded: true,
                                dropdownColor: const Color(0xFFFAF9F4),
                                borderRadius: BorderRadius.circular(16.r),
                                icon: const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: ZemyoraColors.mutedText,
                                ),
                                items: _members
                                    .map(
                                      (m) => DropdownMenuItem(
                                        value: m,
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.person_outline_rounded,
                                              size: 18.sp,
                                              color: ZemyoraColors.forestGreen,
                                            ),
                                            SizedBox(width: 8.w),
                                            Text(
                                              '${m.name} (${m.relationship})',
                                              style: TextStyle(
                                                fontSize: 13.5.sp,
                                                fontWeight: FontWeight.w600,
                                                color:
                                                    ZemyoraColors.headingDark,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (val) {
                                  if (val != null && val != _selectedMember) {
                                    setState(() => _selectedMember = val);
                                    _loadPrescriptionsForSelected();
                                  }
                                },
                              ),
                            ),
                          ),
                        ],
                        SizedBox(height: 16.h),
                        ZemyoraSectionTitle(
                          title: 'Prescription history',
                          trailing: Text(
                            '${filtered.length} records',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: ZemyoraColors.mutedText,
                            ),
                          ),
                        ),
                        SizedBox(height: 10.h),
                        if (_errorMessage != null && _prescriptions.isEmpty)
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
                                  onPressed: _loadPrescriptionsForSelected,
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
                        else if (!_isLoading && filtered.isEmpty)
                          ZemyoraCard(
                            padding: EdgeInsets.symmetric(
                              horizontal: 18.w,
                              vertical: 24.h,
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.description_outlined,
                                  size: 32.sp,
                                  color: ZemyoraColors.mutedText,
                                ),
                                SizedBox(height: 8.h),
                                Text(
                                  'No prescriptions found',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w700,
                                    color: ZemyoraColors.headingDark,
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  'Prescriptions issued after your consultations will appear here.',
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
                          ...filtered.map(
                            (item) => Padding(
                              padding: EdgeInsets.only(bottom: 12.h),
                              child: ZemyoraCard(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 42.w,
                                          height: 42.w,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFE9EEDF),
                                            borderRadius:
                                                BorderRadius.circular(12.r),
                                          ),
                                          child: Icon(
                                            Icons.description_outlined,
                                            color: ZemyoraColors.forestGreen,
                                            size: 20.sp,
                                          ),
                                        ),
                                        SizedBox(width: 12.w),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                item.doctorName,
                                                style: TextStyle(
                                                  fontSize: 14.5.sp,
                                                  fontWeight: FontWeight.w700,
                                                  color:
                                                      ZemyoraColors.headingDark,
                                                ),
                                              ),
                                              SizedBox(height: 2.h),
                                              Text(
                                                '${item.formattedConsultationType} • ${item.formattedDate}',
                                                style: TextStyle(
                                                  fontSize: 12.sp,
                                                  color:
                                                      ZemyoraColors.mutedText,
                                                ),
                                              ),
                                              if (item.diagnosis.isNotEmpty) ...[
                                                SizedBox(height: 3.h),
                                                Text(
                                                  item.diagnosis,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontSize: 11.5.sp,
                                                    fontWeight: FontWeight.w600,
                                                    color: ZemyoraColors
                                                        .forestGreen,
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 12.h),
                                    ZemyoraPrimaryButton(
                                      label: 'View prescription',
                                      onPressed: () {
                                        Navigator.of(context).pushNamed(
                                          PrescriptionScreen.routeName,
                                          arguments: item.id,
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        SizedBox(height: 8.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.lock_outline_rounded,
                              size: 14.sp,
                              color: ZemyoraColors.mutedText,
                            ),
                            SizedBox(width: 6.w),
                            Text(
                              'Your health records are private',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: ZemyoraColors.mutedText,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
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
