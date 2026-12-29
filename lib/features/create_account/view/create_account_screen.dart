import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora/features/create_account/view_model/create_account_view_model.dart';
import 'package:zemyora/widgets/app_custom_text_field.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Create Account Screen in the Account Registration feature.
class CreateAccountScreen extends StatefulWidget {
  static const routeName = '/CreateAccountScreen';

  final CreateAccountParams? params;

  const CreateAccountScreen({
    super.key,
    this.params,
  });

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  late final CreateAccountViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = CreateAccountViewModel(params: widget.params);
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
                          child: Consumer<CreateAccountViewModel>(
                            builder: (context, vm, _) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(height: 30.spMin),
                                  _TopBar(
                                    onBack: () => Navigator.maybePop(context),
                                  ),
                                  SizedBox(height: 24.h),
                                  Text(
                                    'Create your account',
                                    style: TextStyle(
                                      fontSize: 28.sp,
                                      fontWeight: FontWeight.w800,
                                      color: ZemyoraColors.headingDark,
                                      letterSpacing: -0.6,
                                      height: 1.15,
                                    ),
                                  ),
                                  SizedBox(height: 6.h),
                                  Text(
                                    'Start your personalised wellness journey.',
                                    style: TextStyle(
                                      fontSize: 13.5.sp,
                                      fontWeight: FontWeight.w400,
                                      color: ZemyoraColors.mutedText,
                                    ),
                                  ),
                                  SizedBox(height: 20.h),
                                  _CreateAccountCard(
                                    vm: vm,
                                    onPickCountry: () =>
                                        _showCountrySheet(context, vm),
                                    onPickDialCode: () =>
                                        _showDialCodeSheet(context, vm),
                                  ),
                                  SizedBox(height: 22.h),
                                  // Primary "Create account" CTA
                                  SizedBox(
                                    width: double.infinity,
                                    height: 54.h,
                                    child: Material(
                                      color: ZemyoraColors.forestGreen,
                                      borderRadius: BorderRadius.circular(28.r),
                                      child: InkWell(
                                        onTap: vm.isSubmitting
                                            ? null
                                            : () => vm.onCreateAccount(context),
                                        borderRadius:
                                            BorderRadius.circular(28.r),
                                        child: Padding(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 24.w,
                                          ),
                                          child: vm.isSubmitting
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
                                                      'Create account',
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
                                  SizedBox(height: 18.h),
                                  Center(
                                    child: GestureDetector(
                                      onTap: () => vm.onSignIn(context),
                                      behavior: HitTestBehavior.opaque,
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 12.w,
                                          vertical: 4.h,
                                        ),
                                        child: Text(
                                          'Already registered? Sign in',
                                          style: TextStyle(
                                            fontSize: 13.5.sp,
                                            fontWeight: FontWeight.w700,
                                            color: ZemyoraColors.forestGreen,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 14.h),
                                  Center(
                                    child: Text(
                                      'International patients are welcome.',
                                      style: TextStyle(
                                        fontSize: 11.5.sp,
                                        fontWeight: FontWeight.w400,
                                        color: ZemyoraColors.mutedText,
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

  void _showCountrySheet(BuildContext context, CreateAccountViewModel vm) {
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
              ...CreateAccountViewModel.countries.map(
                (country) => ListTile(
                  title: Text(
                    '${country.name} (${country.dialCode})',
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: country.name == vm.selectedCountry.name
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: ZemyoraColors.headingDark,
                    ),
                  ),
                  trailing: country.name == vm.selectedCountry.name
                      ? Icon(
                          Icons.check_rounded,
                          color: ZemyoraColors.forestGreen,
                          size: 20.sp,
                        )
                      : null,
                  onTap: () {
                    vm.setCountry(country);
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

  void _showDialCodeSheet(BuildContext context, CreateAccountViewModel vm) {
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
              ...CreateAccountViewModel.countries.map(
                (country) => ListTile(
                  title: Text(
                    '${country.dialCode}  ${country.name}',
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: country.dialCode == vm.dialCode
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: ZemyoraColors.headingDark,
                    ),
                  ),
                  trailing: country.dialCode == vm.dialCode
                      ? Icon(
                          Icons.check_rounded,
                          color: ZemyoraColors.forestGreen,
                          size: 20.sp,
                        )
                      : null,
                  onTap: () {
                    vm.setDialCode(country.dialCode);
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

class _CreateAccountCard extends StatelessWidget {
  final CreateAccountViewModel vm;
  final VoidCallback onPickCountry;
  final VoidCallback onPickDialCode;

  const _CreateAccountCard({
    required this.vm,
    required this.onPickCountry,
    required this.onPickDialCode,
  });

  TextStyle get _labelStyle => TextStyle(
        fontSize: 13.sp,
        fontWeight: FontWeight.w700,
        color: ZemyoraColors.headingDark,
      );

  TextStyle get _inputStyle => TextStyle(
        fontSize: 14.5.sp,
        fontWeight: FontWeight.w500,
        color: ZemyoraColors.headingDark,
      );

  TextStyle get _hintStyle => TextStyle(
        fontSize: 14.sp,
        fontWeight: FontWeight.w400,
        color: ZemyoraColors.mutedText.withValues(alpha: 0.8),
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(18.w, 18.h, 18.w, 20.h),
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
            // Full name
            Text('Full name', style: _labelStyle),
            SizedBox(height: 8.h),
            CustomTextField(
              controller: vm.nameController,
              kbType: TextInputType.name,
              textCapitalization: TextCapitalization.words,
              hint: 'Enter your name',
              padding: EdgeInsets.zero,
              fillColor: Colors.white,
              enableRoundedBorder: true,
              borderRadius: 14.r,
              enabledBorderColor: const Color(0xFFE5E8DF),
              borderColor: ZemyoraColors.forestGreen,
              validator: vm.validateName,
              autovalidateMode: vm.autovalidateMode,
              textStyle: _inputStyle,
              hintStyle: _hintStyle,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 14.w,
                vertical: 14.h,
              ),
              prefixIconConstraints:
                  const BoxConstraints(minWidth: 0, minHeight: 0),
              prefixPadding: EdgeInsets.only(left: 14.w, right: 10.w),
              prefixWidget: Icon(
                Icons.person_outline_rounded,
                size: 20.sp,
                color: ZemyoraColors.mutedText,
              ),
            ),
            SizedBox(height: 16.h),

            // Country / region
            Text('Country / region', style: _labelStyle),
            SizedBox(height: 8.h),
            InkWell(
              onTap: onPickCountry,
              borderRadius: BorderRadius.circular(14.r),
              child: Container(
                height: 50.h,
                padding: EdgeInsets.symmetric(horizontal: 14.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(
                    color: const Color(0xFFE5E8DF),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.language_rounded,
                      size: 20.sp,
                      color: ZemyoraColors.mutedText,
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Text(
                        vm.selectedCountry.name,
                        style: _inputStyle,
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
            SizedBox(height: 16.h),

            // Mobile number
            Text('Mobile number', style: _labelStyle),
            SizedBox(height: 8.h),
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
                LengthLimitingTextInputFormatter(15),
              ],
              textStyle: _inputStyle,
              hintStyle: _hintStyle,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 14.w,
                vertical: 14.h,
              ),
              prefixIconConstraints:
                  const BoxConstraints(minWidth: 0, minHeight: 0),
              prefixPadding: EdgeInsets.only(left: 14.w, right: 10.w),
              prefixWidget: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: onPickDialCode,
                    behavior: HitTestBehavior.opaque,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          vm.dialCode,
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
            SizedBox(height: 16.h),

            // Email address
            Text('Email address', style: _labelStyle),
            SizedBox(height: 8.h),
            CustomTextField(
              controller: vm.emailController,
              kbType: TextInputType.emailAddress,
              hint: 'name@example.com',
              padding: EdgeInsets.zero,
              fillColor: Colors.white,
              enableRoundedBorder: true,
              borderRadius: 14.r,
              enabledBorderColor: const Color(0xFFE5E8DF),
              borderColor: ZemyoraColors.forestGreen,
              validator: vm.validateEmail,
              autovalidateMode: vm.autovalidateMode,
              textStyle: _inputStyle,
              hintStyle: _hintStyle,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 14.w,
                vertical: 14.h,
              ),
              prefixIconConstraints:
                  const BoxConstraints(minWidth: 0, minHeight: 0),
              prefixPadding: EdgeInsets.only(left: 14.w, right: 10.w),
              prefixWidget: Icon(
                Icons.mail_outline_rounded,
                size: 20.sp,
                color: ZemyoraColors.mutedText,
              ),
            ),
            SizedBox(height: 18.h),

            // Terms of Service & Privacy Policy checkbox
            GestureDetector(
              onTap: vm.toggleAcceptedTerms,
              behavior: HitTestBehavior.opaque,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 20.w,
                    height: 20.w,
                    margin: EdgeInsets.only(top: 1.h),
                    decoration: BoxDecoration(
                      color: vm.acceptedTerms
                          ? ZemyoraColors.forestGreen
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(5.r),
                      border: Border.all(
                        color: vm.acceptedTerms
                            ? ZemyoraColors.forestGreen
                            : ZemyoraColors.mutedText,
                        width: 1.3,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: vm.acceptedTerms
                        ? Icon(
                            Icons.check_rounded,
                            size: 14.sp,
                            color: Colors.white,
                          )
                        : null,
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: ZemyoraColors.bodyDark,
                          height: 1.45,
                        ),
                        children: const [
                          TextSpan(text: 'I agree to the Terms of Service\n'),
                          TextSpan(
                            text: 'and Privacy Policy.',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: ZemyoraColors.headingDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (vm.termsError != null) ...[
              SizedBox(height: 8.h),
              Text(
                vm.termsError!,
                style: TextStyle(
                  fontSize: 11.5.sp,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFFC62828),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
