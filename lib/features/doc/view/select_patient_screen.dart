import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora/features/doc/view_model/select_patient_view_model.dart';
import 'package:zemyora/widgets/app_custom_text_field.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Select Patient Screen in the Doctor Consultation & Booking feature.
class SelectPatientScreen extends StatefulWidget {
  static const routeName = '/SelectPatientScreen';

  final SelectPatientParams params;

  const SelectPatientScreen({
    super.key,
    required this.params,
  });

  @override
  State<SelectPatientScreen> createState() => _SelectPatientScreenState();
}

class _SelectPatientScreenState extends State<SelectPatientScreen> {
  late final SelectPatientViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = SelectPatientViewModel(params: widget.params);
  }

  @override
  void dispose() {
    _viewModel.dispose();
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
      child: ChangeNotifierProvider.value(
        value: _viewModel,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: ZemyoraBackground(
            child: Consumer<SelectPatientViewModel>(
              builder: (context, vm, _) {
                return Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(20.w, 30.spMin, 20.w, 24.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _HeaderBar(
                              title: 'Select patient',
                              onBack: () => Navigator.maybePop(context),
                            ),
                            SizedBox(height: 18.h),
                            Text(
                              'Who is this consultation for?',
                              style: TextStyle(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w500,
                                color: ZemyoraColors.mutedText,
                              ),
                            ),
                            SizedBox(height: 12.h),

                            // Patient cards
                            if (vm.isLoadingPatients && vm.patients.isEmpty)
                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 20.h),
                                child: const Center(
                                  child: CircularProgressIndicator(
                                    color: ZemyoraColors.forestGreen,
                                  ),
                                ),
                              )
                            else
                              ...List.generate(vm.patients.length, (index) {
                                final patient = vm.patients[index];
                                final isSelected = index == vm.selectedIndex;
                                return Padding(
                                  padding: EdgeInsets.only(bottom: 10.h),
                                  child: _PatientCard(
                                    patient: patient,
                                    isSelected: isSelected,
                                    onTap: () => vm.selectPatient(index),
                                  ),
                                );
                              }),
                            SizedBox(height: 4.h),

                            // + Add family member button
                            SizedBox(
                              width: double.infinity,
                              height: 46.h,
                              child: OutlinedButton(
                                onPressed: () => vm.onAddFamilyMember(context),
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(
                                    color: ZemyoraColors.forestGreen
                                        .withValues(alpha: 0.7),
                                    width: 1.1,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(24.r),
                                  ),
                                  foregroundColor: ZemyoraColors.headingDark,
                                ),
                                child: Text(
                                  '+ Add family member',
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w700,
                                    color: ZemyoraColors.headingDark,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 22.h),

                            // Reason for consultation
                            Text(
                              'Reason for consultation',
                              style: TextStyle(
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w700,
                                color: ZemyoraColors.headingDark,
                              ),
                            ),
                            SizedBox(height: 10.h),
                            CustomTextField(
                              controller: vm.reasonController,
                              hint: 'Describe your concern (optional)',
                              numberOfLines: 4,
                              minLines: 4,
                              padding: EdgeInsets.zero,
                              fillColor: Colors.white.withValues(alpha: 0.94),
                              enableRoundedBorder: true,
                              borderRadius: 16.r,
                              enabledBorderColor: const Color(0xFFE5E8DF),
                              borderColor: ZemyoraColors.forestGreen,
                              textStyle: TextStyle(
                                fontSize: 13.5.sp,
                                fontWeight: FontWeight.w500,
                                color: ZemyoraColors.headingDark,
                              ),
                              hintStyle: TextStyle(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w400,
                                color: ZemyoraColors.mutedText
                                    .withValues(alpha: 0.8),
                              ),
                              contentPadding: EdgeInsets.all(14.w),
                            ),
                            SizedBox(height: 22.h),

                            // Medical reports
                            Text(
                              'Medical reports',
                              style: TextStyle(
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w700,
                                color: ZemyoraColors.headingDark,
                              ),
                            ),
                            SizedBox(height: 3.h),
                            Text(
                              'Share documents if you wish.',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: ZemyoraColors.mutedText,
                              ),
                            ),
                            SizedBox(height: 10.h),
                            Material(
                              color: const Color(0xFFFAF9F4)
                                  .withValues(alpha: 0.88),
                              borderRadius: BorderRadius.circular(18.r),
                              child: InkWell(
                                onTap: vm.onUploadReports,
                                borderRadius: BorderRadius.circular(18.r),
                                child: Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 16.w,
                                    vertical: 16.h,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(18.r),
                                    border: Border.all(
                                      color: Colors.white.withValues(alpha: 0.9),
                                      width: 1.1,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.description_outlined,
                                        size: 22.sp,
                                        color: ZemyoraColors.forestGreen,
                                      ),
                                      SizedBox(width: 12.w),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Upload reports',
                                              style: TextStyle(
                                                fontSize: 13.5.sp,
                                                fontWeight: FontWeight.w700,
                                                color:
                                                    ZemyoraColors.headingDark,
                                              ),
                                            ),
                                            SizedBox(height: 2.h),
                                            Text(
                                              vm.uploadedReports.isEmpty
                                                  ? 'PDF or image'
                                                  : '${vm.uploadedReports.length} file(s) attached',
                                              style: TextStyle(
                                                fontSize: 11.5.sp,
                                                color: ZemyoraColors.mutedText,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Icon(
                                        Icons.chevron_right_rounded,
                                        size: 20.sp,
                                        color: ZemyoraColors.mutedText,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            if (vm.uploadedReports.isNotEmpty) ...[
                              SizedBox(height: 10.h),
                              Wrap(
                                spacing: 8.w,
                                runSpacing: 8.h,
                                children: vm.uploadedReports.map((name) {
                                  return Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 10.w,
                                      vertical: 6.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE4ECDA),
                                      borderRadius: BorderRadius.circular(14.r),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.attach_file_rounded,
                                          size: 14.sp,
                                          color: ZemyoraColors.forestGreen,
                                        ),
                                        SizedBox(width: 4.w),
                                        ConstrainedBox(
                                          constraints:
                                              BoxConstraints(maxWidth: 180.w),
                                          child: Text(
                                            name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 11.5.sp,
                                              fontWeight: FontWeight.w600,
                                              color: ZemyoraColors.headingDark,
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: 6.w),
                                        GestureDetector(
                                          onTap: () => vm.removeReport(name),
                                          child: Icon(
                                            Icons.close_rounded,
                                            size: 14.sp,
                                            color: ZemyoraColors.bodyDark,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),

                    // Bottom CTA button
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
                            onTap: () => vm.onContinueToPayment(context),
                            borderRadius: BorderRadius.circular(28.r),
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 24.w),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Text(
                                    'Continue to payment',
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
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _HeaderBar extends StatelessWidget {
  final String title;
  final VoidCallback onBack;

  const _HeaderBar({
    required this.title,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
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
                onTap: onBack,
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
            title,
            style: TextStyle(
              fontSize: 17.sp,
              fontWeight: FontWeight.w700,
              color: ZemyoraColors.headingDark,
            ),
          ),
        ],
      ),
    );
  }
}

class _PatientCard extends StatelessWidget {
  final PatientProfile patient;
  final bool isSelected;
  final VoidCallback onTap;

  const _PatientCard({
    required this.patient,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: const Color(0xFFFAF9F4).withValues(alpha: 0.88),
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(
            color: isSelected
                ? ZemyoraColors.forestGreen.withValues(alpha: 0.45)
                : Colors.white.withValues(alpha: 0.9),
            width: 1.1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 42.w,
              height: 42.w,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFFE2EAD5),
              ),
              alignment: Alignment.center,
              child: Text(
                patient.initials,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                  color: ZemyoraColors.forestGreen,
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    patient.name,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      color: ZemyoraColors.headingDark,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    patient.relationship,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: ZemyoraColors.mutedText,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 20.w,
              height: 20.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? ZemyoraColors.forestGreen
                      : ZemyoraColors.inactiveDot,
                  width: 1.5,
                ),
              ),
              alignment: Alignment.center,
              child: isSelected
                  ? Container(
                      width: 10.w,
                      height: 10.w,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: ZemyoraColors.forestGreen,
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
