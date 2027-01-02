import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:zemyora/features/wellness/repo/wellness_repo.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/widgets/app_custom_text_field.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Log Weight Screen in the Wellness & Prakriti feature.
/// Uses APIs: POST /api/v1/wellness/progress-logs/.
class LogWeightScreen extends StatefulWidget {
  static const String routeName = '/log-weight';

  const LogWeightScreen({super.key});

  @override
  State<LogWeightScreen> createState() => _LogWeightScreenState();
}

class _LogWeightScreenState extends State<LogWeightScreen> {
  final WellnessRepo _repo = WellnessRepo();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _weightController =
      TextEditingController(text: '62.1');
  DateTime _selectedDate = DateTime.now();
  bool _isSaving = false;

  String get _dateLabel => DateFormat('d MMMM yyyy').format(_selectedDate);

  /// Updates user selection (pick date).
  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(now.year - 2),
      lastDate: now.add(const Duration(days: 365)),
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
      setState(() => _selectedDate = picked);
    }
  }

  /// Handles onSave by calling POST /api/v1/wellness/progress-logs/.
  Future<void> _onSave() async {
    if (_isSaving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final parsed = double.tryParse(_weightController.text.trim());
    if (parsed == null) return;

    FocusScope.of(context).unfocus();
    setState(() => _isSaving = true);
    try {
      final loggedDate = DateFormat('yyyy-MM-dd').format(_selectedDate);
      final saved = await _repo.logWeight(
        weightKg: parsed,
        loggedDate: loggedDate,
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
                    'Weight entry saved',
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
      Navigator.of(context).pop(saved);
    } catch (e) {
      if (!mounted) return;
      final msg = ApiHelper.extractError(
        e,
        fallback: 'Unable to save weight entry.',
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
    _weightController.dispose();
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
                                  'Log weight',
                                  style: TextStyle(
                                    fontSize: 17.sp,
                                    fontWeight: FontWeight.w700,
                                    color: ZemyoraColors.headingDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 26.h),

                          // Concentric scale badge
                          Center(
                            child: Container(
                              width: 122.w,
                              height: 122.w,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: ZemyoraColors.sageRing
                                    .withValues(alpha: 0.72),
                              ),
                              alignment: Alignment.center,
                              child: Container(
                                width: 92.w,
                                height: 92.w,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: ZemyoraColors.outerBadgeRing,
                                ),
                                alignment: Alignment.center,
                                child: Icon(
                                  Icons.monitor_weight_outlined,
                                  size: 42.sp,
                                  color: ZemyoraColors.forestGreen,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 18.h),

                          Center(
                            child: Text(
                              'Add a weight entry',
                              style: TextStyle(
                                fontSize: 20.sp,
                                fontWeight: FontWeight.w800,
                                color: ZemyoraColors.headingDark,
                                letterSpacing: -0.3,
                              ),
                            ),
                          ),
                          SizedBox(height: 6.h),
                          Center(
                            child: Text(
                              'Keep a record for your wellness history.',
                              style: TextStyle(
                                fontSize: 11.5.sp,
                                color: ZemyoraColors.mutedText,
                              ),
                            ),
                          ),
                          SizedBox(height: 28.h),

                          // Weight (kg)
                          Text(
                            'Weight (kg)',
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w700,
                              color: ZemyoraColors.headingDark,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          CustomTextField(
                            controller: _weightController,
                            hint: '62.1',
                            padding: EdgeInsets.zero,
                            kbType: TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            fillColor: Colors.white.withValues(alpha: 0.96),
                            enableRoundedBorder: true,
                            borderRadius: 16.r,
                            enabledBorderColor: ZemyoraColors.forestGreen
                                .withValues(alpha: 0.65),
                            borderColor: ZemyoraColors.forestGreen,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 16.h,
                            ),
                            textStyle: TextStyle(
                              fontSize: 17.sp,
                              fontWeight: FontWeight.w800,
                              color: ZemyoraColors.headingDark,
                            ),
                            suffixWidget: Padding(
                              padding: EdgeInsets.only(right: 16.w),
                              child: Text(
                                'kg',
                                style: TextStyle(
                                  fontSize: 12.5.sp,
                                  fontWeight: FontWeight.w500,
                                  color: ZemyoraColors.mutedText,
                                ),
                              ),
                            ),
                            validator: (v) {
                              final numVal = double.tryParse((v ?? '').trim());
                              if (numVal == null ||
                                  numVal <= 0 ||
                                  numVal > 350) {
                                return 'Please enter a valid weight.';
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 18.h),

                          // Date
                          Text(
                            'Date',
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
                              onTap: _pickDate,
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
                                    color: Colors.white.withValues(alpha: 0.9),
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.calendar_today_outlined,
                                      size: 18.sp,
                                      color: ZemyoraColors.forestGreen,
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: Text(
                                        _dateLabel,
                                        style: TextStyle(
                                          fontSize: 13.sp,
                                          fontWeight: FontWeight.w600,
                                          color: ZemyoraColors.headingDark,
                                        ),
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
                          SizedBox(height: 18.h),

                          // Privacy note card
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(16.w),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFAF9F4)
                                  .withValues(alpha: 0.90),
                              borderRadius: BorderRadius.circular(20.r),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.92),
                                width: 1.1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.verified_user_outlined,
                                  size: 22.sp,
                                  color: ZemyoraColors.forestGreen,
                                ),
                                SizedBox(width: 14.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Your weight is private',
                                        style: TextStyle(
                                          fontSize: 13.sp,
                                          fontWeight: FontWeight.w700,
                                          color: ZemyoraColors.headingDark,
                                        ),
                                      ),
                                      SizedBox(height: 3.h),
                                      Text(
                                        'Recorded for your own wellness history.',
                                        style: TextStyle(
                                          fontSize: 11.sp,
                                          color: ZemyoraColors.mutedText,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Save entry CTA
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
                                _isSaving ? 'Saving...' : 'Save entry',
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
