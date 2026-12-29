import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora/features/otp_verification/view_model/otp_verification_view_model.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Otp Verification Screen in the OTP Verification feature.
class OtpVerificationScreen extends StatefulWidget {
  static const routeName = '/OtpVerificationScreen';

  final OtpVerificationParams params;

  const OtpVerificationScreen({
    super.key,
    required this.params,
  });

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  late final OtpVerificationViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = OtpVerificationViewModel(params: widget.params);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _viewModel.focusNodes.first.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
      ),
      child: ChangeNotifierProvider.value(
        value: _viewModel,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: ZemyoraBackground(
            child: SafeArea(
              top: false,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 24.w),
                        child: Consumer<OtpVerificationViewModel>(
                          builder: (context, vm, _) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                SizedBox(height: 30.spMin),
                                _TopBar(
                                  onBack: () => Navigator.maybePop(context),
                                ),
                                SizedBox(height: 28.h),
                                // Concentric shield icon badge
                                Container(
                                  width: 82.w,
                                  height: 82.w,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: ZemyoraColors.sageRing
                                        .withValues(alpha: 0.65),
                                  ),
                                  alignment: Alignment.center,
                                  child: Container(
                                    width: 66.w,
                                    height: 66.w,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: ZemyoraColors.outerBadgeRing,
                                    ),
                                    alignment: Alignment.center,
                                    child: Icon(
                                      Icons.verified_user_outlined,
                                      size: 28.sp,
                                      color: ZemyoraColors.forestGreen,
                                    ),
                                  ),
                                ),
                                SizedBox(height: 20.h),
                                Text(
                                  vm.isEmail
                                      ? 'Verify your email'
                                      : 'Verify your mobile',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 25.sp,
                                    fontWeight: FontWeight.w800,
                                    color: ZemyoraColors.headingDark,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                SizedBox(height: 8.h),
                                Text(
                                  'Enter the 4-digit code sent to',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w400,
                                    color: ZemyoraColors.mutedText,
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  vm.maskedTarget,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13.5.sp,
                                    fontWeight: FontWeight.w700,
                                    color: ZemyoraColors.headingDark,
                                  ),
                                ),
                                SizedBox(height: 8.h),
                                GestureDetector(
                                  onTap: () => Navigator.maybePop(context),
                                  behavior: HitTestBehavior.opaque,
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 10.w,
                                      vertical: 4.h,
                                    ),
                                    child: Text(
                                      vm.isEmail
                                          ? 'Change email'
                                          : 'Change number',
                                      style: TextStyle(
                                        fontSize: 12.5.sp,
                                        fontWeight: FontWeight.w600,
                                        color: ZemyoraColors.forestGreen,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 22.h),
                                // Frosted OTP Input Card
                                _OtpCard(vm: vm),
                                SizedBox(height: 24.h),
                                // Primary "Verify and continue" CTA
                                SizedBox(
                                  width: double.infinity,
                                  height: 54.h,
                                  child: Material(
                                    color: ZemyoraColors.forestGreen,
                                    borderRadius: BorderRadius.circular(28.r),
                                    child: InkWell(
                                      onTap: vm.isVerifying
                                          ? null
                                          : () => vm.onVerify(context),
                                      borderRadius: BorderRadius.circular(28.r),
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 24.w,
                                        ),
                                        child: vm.isVerifying
                                            ? Center(
                                                child: SizedBox(
                                                  width: 22.w,
                                                  height: 22.w,
                                                  child:
                                                      const CircularProgressIndicator(
                                                    strokeWidth: 2.4,
                                                    valueColor:
                                                        AlwaysStoppedAnimation<
                                                            Color>(
                                                      Colors.white,
                                                    ),
                                                  ),
                                                ),
                                              )
                                            : Stack(
                                                alignment: Alignment.center,
                                                children: [
                                                  Text(
                                                    'Verify and continue',
                                                    style: TextStyle(
                                                      fontSize: 15.sp,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: Colors.white,
                                                      letterSpacing: 0.2,
                                                    ),
                                                  ),
                                                  Align(
                                                    alignment:
                                                        Alignment.centerRight,
                                                    child: Icon(
                                                      Icons
                                                          .arrow_forward_rounded,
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
                                SizedBox(height: 22.h),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    SizedBox(width: 24.w),
                                    Icon(
                                      Icons.verified_user_outlined,
                                      size: 17.sp,
                                      color: ZemyoraColors.mutedText,
                                    ),
                                    SizedBox(width: 8.w),
                                    Text(
                                      'Secure, one-time authentication',
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        fontWeight: FontWeight.w400,
                                        color: ZemyoraColors.mutedText,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 28.h),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final VoidCallback onBack;

  const _TopBar({required this.onBack});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44.h,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Material(
              color: Colors.white,
              shape: const CircleBorder(),
              elevation: 0,
              child: InkWell(
                onTap: onBack,
                customBorder: const CircleBorder(),
                child: Container(
                  width: 42.w,
                  height: 42.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.arrow_back_rounded,
                    size: 20.sp,
                    color: ZemyoraColors.headingDark,
                  ),
                ),
              ),
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ZemyoraLogoMark(size: 28.w),
              SizedBox(width: 8.w),
              Text(
                'Zemyora',
                style: TextStyle(
                  fontSize: 19.sp,
                  fontWeight: FontWeight.w700,
                  color: ZemyoraColors.forestGreen,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OtpCard extends StatelessWidget {
  final OtpVerificationViewModel vm;

  const _OtpCard({required this.vm});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(14.w, 22.h, 14.w, 22.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F6F0).withValues(alpha: 0.86),
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.85),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: ZemyoraColors.forestGreen.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(
              OtpVerificationViewModel.otpLength,
              (index) => _OtpDigitBox(
                controller: vm.controllers[index],
                focusNode: vm.focusNodes[index],
                hasError: vm.errorMessage != null,
                onChanged: (value) => vm.onDigitChanged(index, value),
                onBackspaceOnEmpty: () => vm.onBackspaceOnEmpty(index),
              ),
            ),
          ),
          if (vm.errorMessage != null) ...[
            SizedBox(height: 12.h),
            Text(
              vm.errorMessage!,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                color: const Color(0xFFC62828),
              ),
            ),
          ],
          SizedBox(height: 22.h),
          Text(
            "Didn't receive the code?",
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w400,
              color: ZemyoraColors.mutedText,
            ),
          ),
          SizedBox(height: 6.h),
          GestureDetector(
            onTap: vm.canResend ? vm.onResendCode : null,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
              child: Text(
                vm.canResend
                    ? 'Resend code'
                    : 'Resend code in ${vm.formattedTimer}',
                style: TextStyle(
                  fontSize: 13.5.sp,
                  fontWeight: FontWeight.w700,
                  color: vm.canResend
                      ? ZemyoraColors.forestGreen
                      : ZemyoraColors.headingDark,
                ),
              ),
            ),
          ),
          SizedBox(height: 16.h),
          Text(
            'The code expires after 5 minutes.',
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w400,
              color: ZemyoraColors.mutedText,
            ),
          ),
        ],
      ),
    );
  }
}

class _OtpDigitBox extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool hasError;
  final ValueChanged<String> onChanged;
  final VoidCallback onBackspaceOnEmpty;

  const _OtpDigitBox({
    required this.controller,
    required this.focusNode,
    required this.hasError,
    required this.onChanged,
    required this.onBackspaceOnEmpty,
  });

  @override
  Widget build(BuildContext context) {
    final isFocused = focusNode.hasFocus;
    final borderColor = hasError
        ? const Color(0xFFC62828)
        : isFocused
            ? ZemyoraColors.headingDark
            : const Color(0xFFE5E8DF);

    return SizedBox(
      width: 58.w,
      height: 60.h,
      child: KeyboardListener(
        focusNode: FocusNode(skipTraversal: true),
        onKeyEvent: (event) {
          if (event is KeyDownEvent &&
              event.logicalKey == LogicalKeyboardKey.backspace &&
              controller.text.isEmpty) {
            onBackspaceOnEmpty();
          }
        },
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(
              color: borderColor,
              width: isFocused ? 1.4 : 1.0,
            ),
          ),
          alignment: Alignment.center,
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            maxLength: 4,
            cursorColor: ZemyoraColors.headingDark,
            cursorHeight: 20.h,
            onChanged: onChanged,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
            ],
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.w700,
              color: ZemyoraColors.headingDark,
            ),
            decoration: InputDecoration(
              counterText: '',
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
              hintText: isFocused ? '' : '-',
              hintStyle: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w400,
                color: ZemyoraColors.inactiveDot,
              ),
              contentPadding: EdgeInsets.zero,
              isDense: true,
            ),
          ),
        ),
      ),
    );
  }
}
