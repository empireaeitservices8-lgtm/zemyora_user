import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora/features/my_appointments/view_model/my_appointments_view_model.dart';
import 'package:zemyora/features/my_appointments/view_model/prescription_view_model.dart';
import 'package:zemyora/widgets/doctor_network_image.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Prescription Screen in the My Appointments & Care Plans feature.
class PrescriptionScreen extends StatefulWidget {
  static const routeName = '/PrescriptionScreen';

  final AppointmentItem? appointment;
  final String? prescriptionId;

  const PrescriptionScreen({
    super.key,
    this.appointment,
    this.prescriptionId,
  });

  @override
  State<PrescriptionScreen> createState() => _PrescriptionScreenState();
}

class _PrescriptionScreenState extends State<PrescriptionScreen> {
  late final PrescriptionViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = PrescriptionViewModel(
      appointment: widget.appointment,
      prescriptionId: widget.prescriptionId,
    );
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
          body: Consumer<PrescriptionViewModel>(
            builder: (context, vm, _) {
              return ZemyoraLoadingOverlay(
                isLoading: vm.isDownloading,
                child: ZemyoraBackground(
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
                                    'Digital prescription',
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

                            // Doctor summary card
                            if (vm.isLoading)
                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 48.h),
                                child: const Center(
                                  child: CircularProgressIndicator(
                                    color: ZemyoraColors.forestGreen,
                                  ),
                                ),
                              )
                            else ...[
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(14.w),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFAF9F4)
                                    .withValues(alpha: 0.90),
                                borderRadius: BorderRadius.circular(20.r),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  width: 1.1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(18.r),
                                    child: DoctorNetworkImage(
                                      imageUrl: vm.doctorImageUrl,
                                      width: 62.w,
                                      height: 62.w,
                                    ),
                                  ),
                                  SizedBox(width: 14.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          vm.doctorName.isEmpty
                                              ? 'Doctor'
                                              : vm.doctorName,
                                          style: TextStyle(
                                            fontSize: 15.sp,
                                            fontWeight: FontWeight.w700,
                                            color: ZemyoraColors.headingDark,
                                          ),
                                        ),
                                        SizedBox(height: 3.h),
                                        if (vm.doctorSubtitle.isNotEmpty)
                                          Text(
                                            vm.doctorSubtitle,
                                            style: TextStyle(
                                              fontSize: 11.5.sp,
                                              color: ZemyoraColors.mutedText,
                                            ),
                                          ),
                                        SizedBox(height: 3.h),
                                        Text(
                                          '${vm.shortDateLabel}${vm.consultationType.isNotEmpty ? ' · ${vm.consultationType}' : ''}',
                                          style: TextStyle(
                                            fontSize: 11.5.sp,
                                            color: ZemyoraColors.mutedText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 20.h),

                            // Prescription details
                            Text(
                              'Prescription details',
                              style: TextStyle(
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w700,
                                color: ZemyoraColors.headingDark,
                              ),
                            ),
                            SizedBox(height: 10.h),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(22.r),
                              child: Container(
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.95),
                                  borderRadius: BorderRadius.circular(22.r),
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 1.1,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Sage header strip with Zemyora logo & RX pill
                                    Container(
                                      width: double.infinity,
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 16.w,
                                        vertical: 14.h,
                                      ),
                                      color: const Color(0xFFE4ECD8),
                                      child: Row(
                                        children: [
                                          ZemyoraLogoMark(size: 32.w),
                                          SizedBox(width: 10.w),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Zemyora',
                                                  style: TextStyle(
                                                    fontSize: 17.sp,
                                                    fontWeight: FontWeight.w700,
                                                    color: ZemyoraColors
                                                        .forestGreen,
                                                    letterSpacing: -0.3,
                                                  ),
                                                ),
                                                Text(
                                                  'Ayurveda & wellness',
                                                  style: TextStyle(
                                                    fontSize: 11.sp,
                                                    color:
                                                        ZemyoraColors.mutedText,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Container(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 18.w,
                                              vertical: 6.h,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(16.r),
                                            ),
                                            child: Text(
                                              'RX',
                                              style: TextStyle(
                                                fontSize: 12.5.sp,
                                                fontWeight: FontWeight.w800,
                                                color:
                                                    ZemyoraColors.headingDark,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    // White body
                                    Padding(
                                      padding: EdgeInsets.all(16.w),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          _RxRow(
                                            label: 'Patient name',
                                            value: vm.patientName.isEmpty
                                                ? '-'
                                                : vm.patientName,
                                          ),
                                          SizedBox(height: 8.h),
                                          _RxRow(
                                            label: 'Prescription date',
                                            value: vm.shortDateLabel.isEmpty
                                                ? '-'
                                                : vm.shortDateLabel,
                                          ),
                                          if (vm.medicines.isNotEmpty) ...[
                                            Padding(
                                              padding: EdgeInsets.symmetric(
                                                vertical: 14.h,
                                              ),
                                              child: Divider(
                                                color: ZemyoraColors.inactiveDot
                                                    .withValues(alpha: 0.65),
                                                height: 1,
                                              ),
                                            ),
                                            Text(
                                              'Prescribed medicines',
                                              style: TextStyle(
                                                fontSize: 14.sp,
                                                fontWeight: FontWeight.w700,
                                                color:
                                                    ZemyoraColors.headingDark,
                                              ),
                                            ),
                                            SizedBox(height: 10.h),
                                            ...vm.medicines.map(
                                              (med) => Container(
                                                width: double.infinity,
                                                margin: EdgeInsets.only(
                                                  bottom: 8.h,
                                                ),
                                                padding: EdgeInsets.all(12.w),
                                                decoration: BoxDecoration(
                                                  color:
                                                      const Color(0xFFF6F6EF),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                    14.r,
                                                  ),
                                                  border: Border.all(
                                                    color:
                                                        const Color(0xFFE5E8DF),
                                                  ),
                                                ),
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      med.name,
                                                      style: TextStyle(
                                                        fontSize: 13.sp,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: ZemyoraColors
                                                            .headingDark,
                                                      ),
                                                    ),
                                                    if (med.details.isNotEmpty)
                                                      Padding(
                                                        padding:
                                                            EdgeInsets.only(
                                                          top: 3.h,
                                                        ),
                                                        child: Text(
                                                          med.details,
                                                          style: TextStyle(
                                                            fontSize: 11.5.sp,
                                                            color: ZemyoraColors
                                                                .mutedText,
                                                          ),
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                          if (vm.instructions.isNotEmpty) ...[
                                            SizedBox(height: 10.h),
                                            Text(
                                              "Doctor's instructions",
                                              style: TextStyle(
                                                fontSize: 13.5.sp,
                                                fontWeight: FontWeight.w700,
                                                color:
                                                    ZemyoraColors.headingDark,
                                              ),
                                            ),
                                            SizedBox(height: 4.h),
                                            Text(
                                              vm.instructions,
                                              style: TextStyle(
                                                fontSize: 12.sp,
                                                color: ZemyoraColors.mutedText,
                                              ),
                                            ),
                                          ],
                                          Padding(
                                            padding: EdgeInsets.symmetric(
                                              vertical: 14.h,
                                            ),
                                            child: Divider(
                                              color: ZemyoraColors.inactiveDot
                                                  .withValues(alpha: 0.65),
                                              height: 1,
                                            ),
                                          ),
                                          Text(
                                            'Prescription document',
                                            style: TextStyle(
                                              fontSize: 14.sp,
                                              fontWeight: FontWeight.w700,
                                              color: ZemyoraColors.headingDark,
                                            ),
                                          ),
                                          SizedBox(height: 12.h),

                                          // Prescription PDF item
                                          Material(
                                            color: const Color(0xFFF6F6EF),
                                            borderRadius:
                                                BorderRadius.circular(16.r),
                                            child: InkWell(
                                              onTap: () =>
                                                  vm.onPreviewPdf(context),
                                              borderRadius:
                                                  BorderRadius.circular(16.r),
                                              child: Container(
                                                width: double.infinity,
                                                padding: EdgeInsets.all(12.w),
                                                decoration: BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                    16.r,
                                                  ),
                                                  border: Border.all(
                                                    color:
                                                        const Color(0xFFE5E8DF),
                                                    width: 1,
                                                  ),
                                                ),
                                                child: Row(
                                                  children: [
                                                    Container(
                                                      width: 40.w,
                                                      height: 40.w,
                                                      decoration: BoxDecoration(
                                                        color: const Color(
                                                          0xFFE2EAD5,
                                                        ),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(12.r),
                                                      ),
                                                      alignment:
                                                          Alignment.center,
                                                      child: Icon(
                                                        Icons
                                                            .description_outlined,
                                                        size: 20.sp,
                                                        color: ZemyoraColors
                                                            .forestGreen,
                                                      ),
                                                    ),
                                                    SizedBox(width: 12.w),
                                                    Expanded(
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Text(
                                                            vm.pdfFileName,
                                                            style: TextStyle(
                                                              fontSize: 13.sp,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
                                                              color: ZemyoraColors
                                                                  .headingDark,
                                                            ),
                                                          ),
                                                          SizedBox(height: 2.h),
                                                          Text(
                                                            'Tap to preview PDF',
                                                            style: TextStyle(
                                                              fontSize: 11.5.sp,
                                                              color: ZemyoraColors
                                                                  .mutedText,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    Container(
                                                      width: 34.w,
                                                      height: 34.w,
                                                      decoration:
                                                          const BoxDecoration(
                                                        shape: BoxShape.circle,
                                                        color:
                                                            Color(0xFFE9EFE0),
                                                      ),
                                                      alignment:
                                                          Alignment.center,
                                                      child: Icon(
                                                        Icons
                                                            .visibility_outlined,
                                                        size: 19.sp,
                                                        color: ZemyoraColors
                                                            .forestGreen,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                          SizedBox(height: 12.h),

                                          // Treatment plan item
                                          Material(
                                            color: const Color(0xFFF6F6EF),
                                            borderRadius:
                                                BorderRadius.circular(16.r),
                                            child: InkWell(
                                              onTap: () => vm
                                                  .onViewTreatmentPlan(context),
                                              borderRadius:
                                                  BorderRadius.circular(16.r),
                                              child: Container(
                                                width: double.infinity,
                                                padding: EdgeInsets.all(12.w),
                                                decoration: BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                    16.r,
                                                  ),
                                                  border: Border.all(
                                                    color:
                                                        const Color(0xFFE5E8DF),
                                                    width: 1,
                                                  ),
                                                ),
                                                child: Row(
                                                  children: [
                                                    Container(
                                                      width: 40.w,
                                                      height: 40.w,
                                                      decoration: BoxDecoration(
                                                        color: const Color(
                                                          0xFFE2EAD5,
                                                        ),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(12.r),
                                                      ),
                                                      alignment:
                                                          Alignment.center,
                                                      child: Icon(
                                                        Icons
                                                            .favorite_border_rounded,
                                                        size: 20.sp,
                                                        color: ZemyoraColors
                                                            .forestGreen,
                                                      ),
                                                    ),
                                                    SizedBox(width: 12.w),
                                                    Expanded(
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Text(
                                                            'Treatment plan',
                                                            style: TextStyle(
                                                              fontSize: 13.sp,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
                                                              color: ZemyoraColors
                                                                  .headingDark,
                                                            ),
                                                          ),
                                                          SizedBox(height: 2.h),
                                                          Text(
                                                            'View personalised care plan',
                                                            style: TextStyle(
                                                              fontSize: 11.5.sp,
                                                              color: ZemyoraColors
                                                                  .mutedText,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    Icon(
                                                      Icons
                                                          .chevron_right_rounded,
                                                      size: 20.sp,
                                                      color: ZemyoraColors
                                                          .mutedText,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            ],
                          ],
                        ),
                      ),
                    ),

                    // Download prescription CTA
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
                            onTap: () => vm.onDownloadPrescription(context),
                            borderRadius: BorderRadius.circular(28.r),
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 24.w),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Text(
                                    'Download prescription',
                                    style: TextStyle(
                                      fontSize: 15.sp,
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
              );
            },
          ),
        ),
      ),
    );
  }
}

class _RxRow extends StatelessWidget {
  final String label;
  final String value;

  const _RxRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            color: ZemyoraColors.mutedText,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 12.5.sp,
            fontWeight: FontWeight.w700,
            color: ZemyoraColors.headingDark,
          ),
        ),
      ],
    );
  }
}
