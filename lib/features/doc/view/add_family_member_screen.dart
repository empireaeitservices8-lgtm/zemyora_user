import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora/features/doc/view_model/add_family_member_view_model.dart';
import 'package:zemyora/widgets/app_custom_text_field.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Add Family Member Screen in the Doctor Consultation & Booking feature.
class AddFamilyMemberScreen extends StatefulWidget {
  static const routeName = '/AddFamilyMemberScreen';

  const AddFamilyMemberScreen({super.key});

  @override
  State<AddFamilyMemberScreen> createState() => _AddFamilyMemberScreenState();
}

class _AddFamilyMemberScreenState extends State<AddFamilyMemberScreen> {
  late final AddFamilyMemberViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = AddFamilyMemberViewModel();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  /// Updates user selection (pick dob).
  Future<void> _pickDob(
    BuildContext context,
    AddFamilyMemberViewModel vm,
  ) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: vm.dateOfBirth ?? DateTime(1980, 1, 1),
      firstDate: DateTime(1920),
      lastDate: now,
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
    if (picked != null) {
      vm.setDateOfBirth(picked);
    }
  }

  void _showPickerSheet(
    BuildContext context, {
    required List<String> options,
    required String selected,
    required ValueChanged<String> onSelect,
  }) {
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
              SizedBox(height: 10.h),
              ...options.map(
                (item) => ListTile(
                  title: Text(
                    item,
                    style: TextStyle(
                      fontSize: 14.5.sp,
                      fontWeight:
                          item == selected ? FontWeight.w700 : FontWeight.w500,
                      color: ZemyoraColors.headingDark,
                    ),
                  ),
                  trailing: item == selected
                      ? Icon(
                          Icons.check_rounded,
                          color: ZemyoraColors.forestGreen,
                          size: 20.sp,
                        )
                      : null,
                  onTap: () {
                    onSelect(item);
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

  TextStyle get _labelStyle => TextStyle(
        fontSize: 12.5.sp,
        fontWeight: FontWeight.w700,
        color: ZemyoraColors.headingDark,
      );

  TextStyle get _inputStyle => TextStyle(
        fontSize: 14.sp,
        fontWeight: FontWeight.w500,
        color: ZemyoraColors.headingDark,
      );

  TextStyle get _hintStyle => TextStyle(
        fontSize: 13.5.sp,
        fontWeight: FontWeight.w400,
        color: ZemyoraColors.mutedText.withValues(alpha: 0.8),
      );

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
      ),
      child: ChangeNotifierProvider.value(
        value: _viewModel,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Consumer<AddFamilyMemberViewModel>(
            builder: (context, vm, _) {
              return ZemyoraLoadingOverlay(
                isLoading: vm.isSaving,
                child: ZemyoraBackground(
                  child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(20.w, 30.spMin, 20.w, 20.h),
                        child: Column(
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
                                        onTap: () =>
                                            Navigator.maybePop(context),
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
                                    'Add family member',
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

                            // Avatar + plus badge
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  width: 64.w,
                                  height: 64.w,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: const Color(0xFFF4F6EE),
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 2,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Icon(
                                    Icons.person_outline_rounded,
                                    size: 28.sp,
                                    color: ZemyoraColors.headingDark,
                                  ),
                                ),
                                Positioned(
                                  right: -2.w,
                                  bottom: -2.h,
                                  child: Container(
                                    width: 24.w,
                                    height: 24.w,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: ZemyoraColors.forestGreen,
                                      border: Border.all(
                                        color: const Color(0xFFF4F6EE),
                                        width: 2,
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: Icon(
                                      Icons.add_rounded,
                                      size: 14.sp,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 14.h),
                            Text(
                              'Create a family profile',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 21.sp,
                                fontWeight: FontWeight.w800,
                                color: ZemyoraColors.headingDark,
                                letterSpacing: -0.4,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              'Book consultations for your loved ones.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: ZemyoraColors.mutedText,
                              ),
                            ),
                            SizedBox(height: 18.h),

                            // Frosted form card
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(16.w),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFAF9F4)
                                    .withValues(alpha: 0.86),
                                borderRadius: BorderRadius.circular(22.r),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  width: 1.1,
                                ),
                              ),
                              child: Form(
                                key: vm.formKey,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Full name *', style: _labelStyle),
                                    SizedBox(height: 8.h),
                                    CustomTextField(
                                      controller: vm.nameController,
                                      kbType: TextInputType.name,
                                      textCapitalization:
                                          TextCapitalization.words,
                                      hint: 'Lakshmi Menon',
                                      padding: EdgeInsets.zero,
                                      fillColor: Colors.white,
                                      enableRoundedBorder: true,
                                      borderRadius: 14.r,
                                      enabledBorderColor:
                                          const Color(0xFFE5E8DF),
                                      borderColor: ZemyoraColors.forestGreen,
                                      validator: vm.validateName,
                                      autovalidateMode: vm.autovalidateMode,
                                      textStyle: _inputStyle,
                                      hintStyle: _hintStyle,
                                      contentPadding: EdgeInsets.symmetric(
                                        horizontal: 14.w,
                                        vertical: 13.h,
                                      ),
                                      prefixIconConstraints:
                                          const BoxConstraints(
                                        minWidth: 0,
                                        minHeight: 0,
                                      ),
                                      prefixPadding: EdgeInsets.only(
                                        left: 14.w,
                                        right: 10.w,
                                      ),
                                      prefixWidget: Icon(
                                        Icons.person_outline_rounded,
                                        size: 19.sp,
                                        color: ZemyoraColors.mutedText,
                                      ),
                                    ),
                                    SizedBox(height: 14.h),

                                    Text('Relationship *', style: _labelStyle),
                                    SizedBox(height: 8.h),
                                    _DropdownPill(
                                      value: vm.relationship,
                                      onTap: () => _showPickerSheet(
                                        context,
                                        options: AddFamilyMemberViewModel
                                            .relationships,
                                        selected: vm.relationship,
                                        onSelect: vm.setRelationship,
                                      ),
                                    ),
                                    SizedBox(height: 14.h),

                                    Text('Date of birth *', style: _labelStyle),
                                    SizedBox(height: 8.h),
                                    _DropdownPill(
                                      value: vm.formattedDob,
                                      leadingIcon:
                                          Icons.calendar_today_outlined,
                                      showArrow: false,
                                      onTap: () => _pickDob(context, vm),
                                    ),
                                    if (vm.dobError != null) ...[
                                      SizedBox(height: 6.h),
                                      Text(
                                        vm.dobError!,
                                        style: TextStyle(
                                          fontSize: 11.5.sp,
                                          fontWeight: FontWeight.w500,
                                          color: const Color(0xFFC62828),
                                        ),
                                      ),
                                    ],
                                    SizedBox(height: 14.h),

                                    Text('Gender', style: _labelStyle),
                                    SizedBox(height: 8.h),
                                    _DropdownPill(
                                      value: vm.gender,
                                      onTap: () => _showPickerSheet(
                                        context,
                                        options:
                                            AddFamilyMemberViewModel.genders,
                                        selected: vm.gender,
                                        onSelect: vm.setGender,
                                      ),
                                    ),
                                    SizedBox(height: 14.h),

                                    Text(
                                      'Mobile number (optional)',
                                      style: _labelStyle,
                                    ),
                                    SizedBox(height: 8.h),
                                    CustomTextField(
                                      controller: vm.mobileController,
                                      kbType: TextInputType.phone,
                                      hint: 'Enter mobile number',
                                      padding: EdgeInsets.zero,
                                      fillColor: Colors.white,
                                      enableRoundedBorder: true,
                                      borderRadius: 14.r,
                                      enabledBorderColor:
                                          const Color(0xFFE5E8DF),
                                      borderColor: ZemyoraColors.forestGreen,
                                      validator: vm.validateOptionalMobile,
                                      autovalidateMode: vm.autovalidateMode,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                        LengthLimitingTextInputFormatter(15),
                                      ],
                                      textStyle: _inputStyle,
                                      hintStyle: _hintStyle,
                                      contentPadding: EdgeInsets.symmetric(
                                        horizontal: 14.w,
                                        vertical: 13.h,
                                      ),
                                      prefixIconConstraints:
                                          const BoxConstraints(
                                        minWidth: 0,
                                        minHeight: 0,
                                      ),
                                      prefixPadding: EdgeInsets.only(
                                        left: 14.w,
                                        right: 10.w,
                                      ),
                                      prefixWidget: Icon(
                                        Icons.call_outlined,
                                        size: 19.sp,
                                        color: ZemyoraColors.mutedText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(height: 16.h),

                            // Authorisation checkbox
                            GestureDetector(
                              onTap: vm.toggleAuthorised,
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
                                      color: vm.isAuthorised
                                          ? ZemyoraColors.forestGreen
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(5.r),
                                      border: Border.all(
                                        color: vm.isAuthorised
                                            ? ZemyoraColors.forestGreen
                                            : ZemyoraColors.mutedText,
                                        width: 1.3,
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: vm.isAuthorised
                                        ? Icon(
                                            Icons.check_rounded,
                                            size: 14.sp,
                                            color: Colors.white,
                                          )
                                        : null,
                                  ),
                                  SizedBox(width: 10.w),
                                  Expanded(
                                    child: Text(
                                      "I am authorised to manage this family member's health profile.",
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: ZemyoraColors.bodyDark,
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (vm.authError != null) ...[
                              SizedBox(height: 6.h),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  vm.authError!,
                                  style: TextStyle(
                                    fontSize: 11.5.sp,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFFC62828),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),

                    // Save family member CTA
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        20.w,
                        8.h,
                        20.w,
                        bottomInset > 0 ? bottomInset + 12.h : 18.h,
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        height: 54.h,
                        child: Material(
                          color: ZemyoraColors.forestGreen,
                          borderRadius: BorderRadius.circular(28.r),
                          child: InkWell(
                            onTap: vm.isSaving ? null : () => vm.onSave(context),
                            borderRadius: BorderRadius.circular(28.r),
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 24.w),
                              child: vm.isSaving
                                  ? Center(
                                      child: SizedBox(
                                        width: 22.w,
                                        height: 22.w,
                                        child: const CircularProgressIndicator(
                                          strokeWidth: 2.4,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                            Colors.white,
                                          ),
                                        ),
                                      ),
                                    )
                                  : Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        Text(
                                          'Save family member',
                                          style: TextStyle(
                                            fontSize: 15.sp,
                                            fontWeight: FontWeight.w600,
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
              );
            },
          ),
        ),
      ),
    );
  }
}

class _DropdownPill extends StatelessWidget {
  final String value;
  final IconData? leadingIcon;
  final bool showArrow;
  final VoidCallback onTap;

  const _DropdownPill({
    required this.value,
    required this.onTap,
    this.leadingIcon,
    this.showArrow = true,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14.r),
      child: Container(
        height: 48.h,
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
            if (leadingIcon != null) ...[
              Icon(
                leadingIcon,
                size: 18.sp,
                color: ZemyoraColors.mutedText,
              ),
              SizedBox(width: 10.w),
            ],
            Expanded(
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: ZemyoraColors.headingDark,
                ),
              ),
            ),
            if (showArrow)
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 20.sp,
                color: ZemyoraColors.mutedText,
              ),
          ],
        ),
      ),
    );
  }
}
