import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/profile/repo/profile_repo.dart';
import 'package:zemyora/features/profile/view/support_request_submitted_screen.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/widgets/app_custom_text_field.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Help And Support Screen in the Profile & Account Settings feature.
/// Uses APIs: POST /api/v1/support/tickets/.
class HelpAndSupportScreen extends StatefulWidget {
  static const String routeName = '/help-and-support';

  const HelpAndSupportScreen({super.key});

  @override
  State<HelpAndSupportScreen> createState() => _HelpAndSupportScreenState();
}

class _HelpAndSupportScreenState extends State<HelpAndSupportScreen> {
  final ProfileRepo _repo = ProfileRepo();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  String? _selectedTopic;
  final TextEditingController _messageCtrl = TextEditingController();
  String? _topicError;
  bool _isSubmitting = false;

  static const _topics = [
    'Bookings & appointments',
    'Payments & refunds',
    'Prescriptions & records',
    'International care',
    'Technical issue',
    'Other',
  ];

  static const Map<String, String> _topicCategoryMap = {
    'Bookings & appointments': 'BOOKING',
    'Payments & refunds': 'PAYMENT',
    'Prescriptions & records': 'PRESCRIPTION',
    'International care': 'INTERNATIONAL',
    'Technical issue': 'TECHNICAL',
    'Other': 'OTHER',
  };

  @override
  void dispose() {
    _messageCtrl.dispose();
    super.dispose();
  }

  /// Handles onSubmit by calling POST /api/v1/support/tickets/.
  Future<void> _onSubmit() async {
    if (_isSubmitting) return;
    final valid = _formKey.currentState?.validate() ?? false;
    setState(() {
      _topicError = _selectedTopic == null ? 'Please select a topic.' : null;
    });
    if (!valid || _selectedTopic == null) return;

    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);

    try {
      final ticket = await _repo.createSupportTicket(
        category: _topicCategoryMap[_selectedTopic!] ?? 'OTHER',
        subject: _selectedTopic!,
        message: _messageCtrl.text.trim(),
      );
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(
        SupportRequestSubmittedScreen.routeName,
        arguments: ticket,
      );
    } catch (e) {
      if (!mounted) return;
      final msg = ApiHelper.extractError(
        e,
        fallback: 'Unable to submit support request.',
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
      if (mounted) setState(() => _isSubmitting = false);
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
          isLoading: _isSubmitting,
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
                                  'Help and support',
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
                            'How can we help?',
                            style: TextStyle(
                              fontSize: 16.5.sp,
                              fontWeight: FontWeight.w800,
                              color: ZemyoraColors.headingDark,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'Get help with bookings, payments and your account.',
                            style: TextStyle(
                              fontSize: 11.5.sp,
                              color: ZemyoraColors.mutedText,
                            ),
                          ),
                          SizedBox(height: 22.h),

                          // Topic dropdown
                          Text(
                            'Topic',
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
                                color: _topicError != null
                                    ? const Color(0xFFC62828)
                                    : const Color(0xFFE5E8DF),
                                width: 1,
                              ),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _selectedTopic,
                                isExpanded: true,
                                dropdownColor: const Color(0xFFFAF9F4),
                                borderRadius: BorderRadius.circular(16.r),
                                hint: Text(
                                  'Select a topic',
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    color: ZemyoraColors.headingDark
                                        .withValues(alpha: 0.8),
                                  ),
                                ),
                                icon: Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 20.sp,
                                  color: ZemyoraColors.mutedText,
                                ),
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w600,
                                  color: ZemyoraColors.headingDark,
                                ),
                                items: _topics
                                    .map(
                                      (e) => DropdownMenuItem(
                                        value: e,
                                        child: Text(e),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) {
                                  setState(() {
                                    _selectedTopic = v;
                                    _topicError = null;
                                  });
                                },
                              ),
                            ),
                          ),
                          if (_topicError != null)
                            Padding(
                              padding: EdgeInsets.only(top: 6.h, left: 4.w),
                              child: Text(
                                _topicError!,
                                style: TextStyle(
                                  fontSize: 11.5.sp,
                                  color: const Color(0xFFC62828),
                                ),
                              ),
                            ),
                          SizedBox(height: 18.h),

                          // Your message
                          Text(
                            'Your message',
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w700,
                              color: ZemyoraColors.headingDark,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          CustomTextField(
                            controller: _messageCtrl,
                            hint: 'Describe your issue',
                            minLines: 5,
                            numberOfLines: 8,
                            kbType: TextInputType.multiline,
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
                              color: ZemyoraColors.mutedText
                                  .withValues(alpha: 0.8),
                            ),
                            validator: (v) {
                              if ((v ?? '').trim().isEmpty) {
                                return 'Please describe your issue.';
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 18.h),

                          // International support info card
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(18.w),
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
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: EdgeInsets.only(top: 1.h),
                                  child: Icon(
                                    Icons.language_rounded,
                                    size: 22.sp,
                                    color: ZemyoraColors.forestGreen,
                                  ),
                                ),
                                SizedBox(width: 14.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'International support',
                                        style: TextStyle(
                                          fontSize: 13.5.sp,
                                          fontWeight: FontWeight.w700,
                                          color: ZemyoraColors.headingDark,
                                        ),
                                      ),
                                      SizedBox(height: 4.h),
                                      Text(
                                        'Include your country and time zone if relevant.',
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

                // Submit request CTA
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
                        onTap: _isSubmitting ? null : _onSubmit,
                        borderRadius: BorderRadius.circular(28.r),
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 24.w),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Text(
                                _isSubmitting
                                    ? 'Submitting...'
                                    : 'Submit request',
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
