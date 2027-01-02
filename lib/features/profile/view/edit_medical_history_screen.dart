import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/profile/model/medical_history_model.dart';
import 'package:zemyora/features/profile/repo/profile_repo.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/widgets/app_custom_text_field.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Edit Medical History Screen in the Profile & Account Settings feature.
/// Uses APIs: PATCH /api/v1/health-records/medical-history/.
class EditMedicalHistoryScreen extends StatefulWidget {
  static const String routeName = '/edit-medical-history';

  final String patientName;

  const EditMedicalHistoryScreen({
    super.key,
    this.patientName = 'Myself',
  });

  @override
  State<EditMedicalHistoryScreen> createState() =>
      _EditMedicalHistoryScreenState();
}

class _EditMedicalHistoryScreenState extends State<EditMedicalHistoryScreen> {
  final ProfileRepo _repo = ProfileRepo();
  final _conditionsCtrl = TextEditingController();
  final _allergiesCtrl = TextEditingController();
  final _medicationsCtrl = TextEditingController();
  final _surgeriesCtrl = TextEditingController();

  late String _patientName;
  String? _patientProfileId;
  bool _isSaving = false;
  bool _didInitArgs = false;

  @override
  void initState() {
    super.initState();
    _patientName = widget.patientName;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didInitArgs) {
      _didInitArgs = true;
      final arg = ModalRoute.of(context)?.settings.arguments;
      if (arg is EditMedicalHistoryArgs) {
        _patientName = arg.patientName;
        _patientProfileId = arg.patientProfileId;
        final h = arg.history;
        if (h != null) {
          _conditionsCtrl.text = h.chronicConditions;
          _allergiesCtrl.text = h.allergies;
          _medicationsCtrl.text = h.currentMedications;
          _surgeriesCtrl.text = h.surgicalHistory;
        }
      }
    }
  }

  /// Handles saveHistory by calling PATCH /api/v1/health-records/medical-history/.
  Future<void> _saveHistory() async {
    if (_isSaving) return;
    FocusScope.of(context).unfocus();
    setState(() => _isSaving = true);

    try {
      final payload = <String, dynamic>{
        'chronic_conditions': _conditionsCtrl.text.trim(),
        'allergies': _allergiesCtrl.text.trim(),
        'current_medications': _medicationsCtrl.text.trim(),
        'surgical_history': _surgeriesCtrl.text.trim(),
      };
      final updated = await _repo.updateMedicalHistory(
        payload,
        patientProfileId: _patientProfileId,
      );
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
                    'Medical history saved',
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
        fallback: 'Unable to save medical history.',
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
  void dispose() {
    _conditionsCtrl.dispose();
    _allergiesCtrl.dispose();
    _medicationsCtrl.dispose();
    _surgeriesCtrl.dispose();
    super.dispose();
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
                                  'Edit medical history',
                                  style: TextStyle(
                                    fontSize: 17.sp,
                                    fontWeight: FontWeight.w700,
                                    color: ZemyoraColors.headingDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 16.h),

                          Text(
                            'Patient: $_patientName',
                            style: TextStyle(
                              fontSize: 11.5.sp,
                              color: ZemyoraColors.mutedText,
                            ),
                          ),
                          SizedBox(height: 16.h),

                          _AreaField(
                            label: 'Existing conditions',
                            hint: 'Enter known conditions',
                            controller: _conditionsCtrl,
                          ),
                          _AreaField(
                            label: 'Allergies',
                            hint: 'Enter known allergies',
                            controller: _allergiesCtrl,
                          ),
                          _AreaField(
                            label: 'Current medications',
                            hint: 'Enter current medicines',
                            controller: _medicationsCtrl,
                          ),
                          _AreaField(
                            label: 'Past surgeries',
                            hint: 'Enter relevant medical history',
                            controller: _surgeriesCtrl,
                            isLast: true,
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Save history CTA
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
                          onTap: _isSaving ? null : _saveHistory,
                          borderRadius: BorderRadius.circular(28.r),
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 24.w),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Text(
                                  _isSaving ? 'Saving...' : 'Save history',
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

class _AreaField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final bool isLast;

  const _AreaField({
    required this.label,
    required this.hint,
    required this.controller,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
              color: ZemyoraColors.headingDark,
            ),
          ),
          SizedBox(height: 8.h),
          CustomTextField(
            controller: controller,
            hint: hint,
            numberOfLines: 3,
            padding: EdgeInsets.zero,
            fillColor: Colors.white.withValues(alpha: 0.96),
            enableRoundedBorder: true,
            borderRadius: 18.r,
            enabledBorderColor: const Color(0xFFE5E8DF),
            borderColor: ZemyoraColors.forestGreen,
            contentPadding: EdgeInsets.all(14.w),
            textStyle: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w500,
              color: ZemyoraColors.headingDark,
            ),
            hintStyle: TextStyle(
              fontSize: 12.sp,
              color: ZemyoraColors.mutedText.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }
}
