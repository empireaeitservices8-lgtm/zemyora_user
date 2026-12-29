import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora/features/my_appointments/view_model/cancellation_details_view_model.dart';
import 'package:zemyora/features/my_appointments/view_model/my_appointments_view_model.dart';
import 'package:zemyora/widgets/doctor_network_image.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Cancellation Details Screen in the My Appointments & Care Plans feature.
class CancellationDetailsScreen extends StatefulWidget {
  static const routeName = '/CancellationDetailsScreen';

  final AppointmentItem appointment;

  const CancellationDetailsScreen({
    super.key,
    required this.appointment,
  });

  @override
  State<CancellationDetailsScreen> createState() =>
      _CancellationDetailsScreenState();
}

class _CancellationDetailsScreenState extends State<CancellationDetailsScreen> {
  late final CancellationDetailsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = CancellationDetailsViewModel(appointment: widget.appointment);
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
            child: Consumer<CancellationDetailsViewModel>(
              builder: (context, vm, _) {
                final item = vm.appointment;

                return Column(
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
                                    'Cancellation details',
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
                            _DetailCard(
                              padding: EdgeInsets.all(14.w),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(18.r),
                                    child: DoctorNetworkImage(
                                      imageUrl: item.doctor.imageUrl,
                                      width: 60.w,
                                      height: 60.w,
                                    ),
                                  ),
                                  SizedBox(width: 14.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.doctor.name,
                                          style: TextStyle(
                                            fontSize: 15.sp,
                                            fontWeight: FontWeight.w700,
                                            color: ZemyoraColors.headingDark,
                                          ),
                                        ),
                                        SizedBox(height: 2.h),
                                        Text(
                                          '${item.doctor.qualification} · ${item.doctor.specialisation}',
                                          style: TextStyle(
                                            fontSize: 11.5.sp,
                                            color: ZemyoraColors.mutedText,
                                          ),
                                        ),
                                        SizedBox(height: 2.h),
                                        Text(
                                          item.consultationType,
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
                            SizedBox(height: 12.h),

                            // Appointment cancelled status card
                            _DetailCard(
                              padding: EdgeInsets.all(14.w),
                              child: Row(
                                children: [
                                  Container(
                                    width: 40.w,
                                    height: 40.w,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Color(0xFFF6E2E0),
                                    ),
                                    alignment: Alignment.center,
                                    child: Icon(
                                      Icons.close_rounded,
                                      size: 20.sp,
                                      color: const Color(0xFFA83B33),
                                    ),
                                  ),
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Appointment cancelled',
                                          style: TextStyle(
                                            fontSize: 14.sp,
                                            fontWeight: FontWeight.w700,
                                            color: ZemyoraColors.headingDark,
                                          ),
                                        ),
                                        SizedBox(height: 2.h),
                                        Text(
                                          'This booking is no longer active.',
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            color: ZemyoraColors.mutedText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 18.h),

                            // Booking information
                            Text(
                              'Booking information',
                              style: TextStyle(
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w700,
                                color: ZemyoraColors.headingDark,
                              ),
                            ),
                            SizedBox(height: 10.h),
                            _DetailCard(
                              padding: EdgeInsets.all(16.w),
                              child: Column(
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Icon(
                                        Icons.calendar_today_outlined,
                                        size: 17.sp,
                                        color: ZemyoraColors.headingDark,
                                      ),
                                      SizedBox(width: 10.w),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item.longDateLabel,
                                              style: TextStyle(
                                                fontSize: 13.5.sp,
                                                fontWeight: FontWeight.w700,
                                                color:
                                                    ZemyoraColors.headingDark,
                                              ),
                                            ),
                                            SizedBox(height: 2.h),
                                            Text(
                                              item.timeOnlyLabel,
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
                                  Padding(
                                    padding:
                                        EdgeInsets.symmetric(vertical: 12.h),
                                    child: Divider(
                                      color: ZemyoraColors.inactiveDot
                                          .withValues(alpha: 0.65),
                                      height: 1,
                                    ),
                                  ),
                                  _KeyValueRow(
                                    label: 'Patient',
                                    value: item.patientName,
                                  ),
                                  SizedBox(height: 8.h),
                                  _KeyValueRow(
                                    label: 'Appointment ID',
                                    value: item.id,
                                  ),
                                  SizedBox(height: 8.h),
                                  _KeyValueRow(
                                    label: 'Consultation fee',
                                    value: item.doctor.feeLabel,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 18.h),

                            // Cancellation information
                            Text(
                              'Cancellation information',
                              style: TextStyle(
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w700,
                                color: ZemyoraColors.headingDark,
                              ),
                            ),
                            SizedBox(height: 10.h),
                            _DetailCard(
                              padding: EdgeInsets.all(16.w),
                              child: Column(
                                children: [
                                  _KeyValueRow(
                                    label: 'Cancelled on',
                                    value: item.cancelledOn ?? '-',
                                  ),
                                  SizedBox(height: 8.h),
                                  _KeyValueRow(
                                    label: 'Cancellation time',
                                    value: item.cancellationTime.isEmpty
                                        ? '-'
                                        : item.cancellationTime,
                                  ),
                                  SizedBox(height: 8.h),
                                  _KeyValueRow(
                                    label: 'Cancelled by',
                                    value: item.cancelledBy,
                                  ),
                                  SizedBox(height: 8.h),
                                  _KeyValueRow(
                                    label: 'Reason',
                                    value: item.cancellationReason.isEmpty
                                        ? '-'
                                        : item.cancellationReason,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 18.h),

                            // Refund details
                            Text(
                              'Refund details',
                              style: TextStyle(
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w700,
                                color: ZemyoraColors.headingDark,
                              ),
                            ),
                            SizedBox(height: 10.h),
                            _DetailCard(
                              padding: EdgeInsets.all(16.w),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Refund amount',
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          color: ZemyoraColors.mutedText,
                                        ),
                                      ),
                                      SizedBox(height: 4.h),
                                      Text(
                                        item.doctor.feeLabel,
                                        style: TextStyle(
                                          fontSize: 17.sp,
                                          fontWeight: FontWeight.w800,
                                          color: ZemyoraColors.headingDark,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 14.w,
                                      vertical: 7.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFDFEAD4),
                                      borderRadius: BorderRadius.circular(16.r),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.check_rounded,
                                          size: 15.sp,
                                          color: ZemyoraColors.forestGreen,
                                        ),
                                        SizedBox(width: 6.w),
                                        Text(
                                          item.refundStatus,
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w700,
                                            color: ZemyoraColors.forestGreen,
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

                    // Book again CTA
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
                            onTap: () => vm.onBookAgain(context),
                            borderRadius: BorderRadius.circular(28.r),
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 24.w),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Text(
                                    'Book again',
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
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _DetailCard({
    required this.child,
    required this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: const Color(0xFFFAF9F4).withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.9),
          width: 1.1,
        ),
      ),
      child: child,
    );
  }
}

class _KeyValueRow extends StatelessWidget {
  final String label;
  final String value;

  const _KeyValueRow({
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
