import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora/features/login/view_model/login_view_model.dart';
import 'package:zemyora/widgets/app_custom_text_field.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Login Screen in the Login & Authentication feature.
class LoginScreen extends StatefulWidget {
  static const routeName = '/LoginScreen';

  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late final LoginViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = LoginViewModel();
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
                      child: IntrinsicHeight(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 24.w),
                          child: Consumer<LoginViewModel>(
                            builder: (context, vm, _) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(height: 30.spMin),
                                  _TopBar(
                                    onBack: () => Navigator.maybePop(context),
                                  ),
                                  const Spacer(),
                                  SizedBox(height: 16.h),
                                  Text(
                                    'Welcome back.',
                                    style: TextStyle(
                                      fontSize: 30.sp,
                                      fontWeight: FontWeight.w800,
                                      color: ZemyoraColors.headingDark,
                                      letterSpacing: -0.6,
                                      height: 1.15,
                                    ),
                                  ),
                                  SizedBox(height: 6.h),
                                  Text(
                                    'Enter your mobile number to continue your wellness journey.',
                                    style: TextStyle(
                                      fontSize: 13.5.sp,
                                      fontWeight: FontWeight.w400,
                                      color: ZemyoraColors.mutedText,
                                    ),
                                  ),
                                  SizedBox(height: 24.h),
                                  _LoginFormCard(
                                    vm: vm,
                                    onPickCountryCode: () =>
                                        _showCountryCodeSheet(context, vm),
                                  ),
                                  SizedBox(height: 18.h),
                                  Row(
                                    children: [
                                      SizedBox(width: 4.w),
                                      Icon(
                                        Icons.verified_user_outlined,
                                        size: 17.sp,
                                        color: ZemyoraColors.mutedText,
                                      ),
                                      SizedBox(width: 8.w),
                                      Expanded(
                                        child: Text(
                                          'Your health information stays protected.',
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w400,
                                            color: ZemyoraColors.mutedText,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Spacer(),
                                  SizedBox(height: 24.h),
                                  Center(
                                    child: InkWell(
                                      onTap: () =>
                                          _showLanguageSheet(context, vm),
                                      borderRadius: BorderRadius.circular(16.r),
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 12.w,
                                          vertical: 6.h,
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.language_rounded,
                                              size: 17.sp,
                                              color: ZemyoraColors.bodyDark,
                                            ),
                                            SizedBox(width: 6.w),
                                            Text(
                                              vm.selectedLanguage,
                                              style: TextStyle(
                                                fontSize: 13.sp,
                                                fontWeight: FontWeight.w500,
                                                color: ZemyoraColors.bodyDark,
                                              ),
                                            ),
                                            SizedBox(width: 4.w),
                                            Icon(
                                              Icons.keyboard_arrow_down_rounded,
                                              size: 18.sp,
                                              color: ZemyoraColors.bodyDark,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 20.h),
                                ],
                              );
                            },
                          ),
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

  void _showCountryCodeSheet(BuildContext context, LoginViewModel vm) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: ZemyoraColors.creamBadge,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 12.h),
              Container(
                width: 36.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: ZemyoraColors.inactiveDot,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
              SizedBox(height: 12.h),
              ...LoginViewModel.countryCodes.map(
                (code) => ListTile(
                  title: Text(
                    code,
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: code == vm.countryCode
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: ZemyoraColors.headingDark,
                    ),
                  ),
                  trailing: code == vm.countryCode
                      ? Icon(
                          Icons.check_rounded,
                          color: ZemyoraColors.forestGreen,
                          size: 20.sp,
                        )
                      : null,
                  onTap: () {
                    vm.setCountryCode(code);
                    Navigator.pop(ctx);
                  },
                ),
              ),
              SizedBox(height: 8.h),
            ],
          ),
        );
      },
    );
  }

  void _showLanguageSheet(BuildContext context, LoginViewModel vm) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: ZemyoraColors.creamBadge,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 12.h),
              Container(
                width: 36.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: ZemyoraColors.inactiveDot,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
              SizedBox(height: 12.h),
              ...LoginViewModel.languages.map(
                (lang) => ListTile(
                  title: Text(
                    lang,
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: lang == vm.selectedLanguage
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: ZemyoraColors.headingDark,
                    ),
                  ),
                  trailing: lang == vm.selectedLanguage
                      ? Icon(
                          Icons.check_rounded,
                          color: ZemyoraColors.forestGreen,
                          size: 20.sp,
                        )
                      : null,
                  onTap: () {
                    vm.setLanguage(lang);
                    Navigator.pop(ctx);
                  },
                ),
              ),
              SizedBox(height: 8.h),
            ],
          ),
        );
      },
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
          if (Navigator.canPop(context))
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

class _LoginFormCard extends StatelessWidget {
  final LoginViewModel vm;
  final VoidCallback onPickCountryCode;

  const _LoginFormCard({
    required this.vm,
    required this.onPickCountryCode,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(18.w, 22.h, 18.w, 22.h),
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
      child: Form(
        key: vm.formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Mobile number',
              style: TextStyle(
                fontSize: 13.5.sp,
                fontWeight: FontWeight.w700,
                color: ZemyoraColors.headingDark,
              ),
            ),
            SizedBox(height: 10.h),
            CustomTextField(
              controller: vm.mobileController,
              kbType: TextInputType.phone,
              hint: 'Enter mobile number',
              padding: EdgeInsets.zero,
              fillColor: Colors.white,
              enableRoundedBorder: true,
              borderRadius: 14.r,
              enabledBorderColor: const Color(0xFFE5E8DF),
              borderColor: ZemyoraColors.forestGreen,
              validator: vm.validateMobile,
              autovalidateMode: vm.autovalidateMode,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
              ],
              textStyle: TextStyle(
                fontSize: 14.5.sp,
                fontWeight: FontWeight.w500,
                color: ZemyoraColors.headingDark,
              ),
              hintStyle: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w400,
                color: ZemyoraColors.mutedText.withValues(alpha: 0.8),
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 14.w,
                vertical: 15.h,
              ),
              prefixIconConstraints: const BoxConstraints(
                minWidth: 0,
                minHeight: 0,
              ),
              prefixPadding: EdgeInsets.only(left: 14.w, right: 10.w),
              prefixWidget: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: onPickCountryCode,
                    behavior: HitTestBehavior.opaque,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          vm.countryCode,
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w700,
                            color: ZemyoraColors.headingDark,
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 18.sp,
                          color: ZemyoraColors.mutedText,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Container(
                    width: 1,
                    height: 22.h,
                    color: const Color(0xFFE3E6DF),
                  ),
                ],
              ),
            ),
            SizedBox(height: 10.h),
            Text(
              "We'll send a one-time verification code.",
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w400,
                color: ZemyoraColors.mutedText,
              ),
            ),
            SizedBox(height: 22.h),
            // Primary "Send OTP" CTA button
            SizedBox(
              width: double.infinity,
              height: 52.h,
              child: Material(
                color: ZemyoraColors.forestGreen,
                borderRadius: BorderRadius.circular(26.r),
                child: InkWell(
                  onTap: vm.isSendingOtp ? null : () => vm.onSendOtp(context),
                  borderRadius: BorderRadius.circular(26.r),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 22.w),
                    child: vm.isSendingOtp
                        ? Center(
                            child: SizedBox(
                              width: 22.w,
                              height: 22.w,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2.4,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            ),
                          )
                        : Stack(
                            alignment: Alignment.center,
                            children: [
                              Text(
                                'Send OTP',
                                style: TextStyle(
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                  letterSpacing: 0.2,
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
          ],
        ),
      ),
    );
  }
}
