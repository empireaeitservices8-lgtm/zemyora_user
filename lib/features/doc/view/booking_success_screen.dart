import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora/features/doc/view_model/booking_success_view_model.dart';
import 'package:zemyora/widgets/doctor_network_image.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Booking Success Screen in the Doctor Consultation & Booking feature.
class BookingSuccessScreen extends StatefulWidget {
  static const routeName = '/BookingSuccessScreen';

  final BookingSuccessParams params;

  const BookingSuccessScreen({
    super.key,
    required this.params,
  });

  @override
  State<BookingSuccessScreen> createState() => _BookingSuccessScreenState();
}

class _BookingSuccessScreenState extends State<BookingSuccessScreen>
    with SingleTickerProviderStateMixin {
  late final BookingSuccessViewModel _viewModel;
  late final AnimationController _badgeController;
  late final Animation<double> _badgeScale;

  @override
  void initState() {
    super.initState();
    _viewModel = BookingSuccessViewModel(params: widget.params);
    _badgeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );
    _badgeScale = CurvedAnimation(
      parent: _badgeController,
      curve: Curves.easeOutBack,
    );
    _badgeController.forward();
  }

  @override
  void dispose() {
    _badgeController.dispose();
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
            child: Consumer<BookingSuccessViewModel>(
              builder: (context, vm, _) {
                final doctor = vm.params.doctor;

                return SafeArea(
                  top: false,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      20.w,
                      30.spMin,
                      20.w,
                      bottomInset > 0 ? 12.h : 20.h,
                    ),
                    child: Column(
                      children: [
                        const Spacer(flex: 2),

                        // Animated concentric checkmark badge
                        ScaleTransition(
                          scale: _badgeScale,
                          child: Container(
                            width: 118.w,
                            height: 118.w,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: ZemyoraColors.sageRing
                                  .withValues(alpha: 0.72),
                            ),
                            alignment: Alignment.center,
                            child: Container(
                              width: 88.w,
                              height: 88.w,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: ZemyoraColors.outerBadgeRing,
                              ),
                              alignment: Alignment.center,
                              child: Icon(
                                Icons.check_rounded,
                                size: 42.sp,
                                color: ZemyoraColors.forestGreen,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 22.h),

                        // Heading & subtitle
                        Text(
                          'Appointment confirmed!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 25.sp,
                            fontWeight: FontWeight.w800,
                            color: ZemyoraColors.headingDark,
                            letterSpacing: -0.5,
                          ),
                        ),
                        SizedBox(height: 6.h),
                        Text(
                          'Your consultation is booked.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13.5.sp,
                            fontWeight: FontWeight.w400,
                            color: ZemyoraColors.mutedText,
                          ),
                        ),
                        SizedBox(height: 26.h),

                        // Booking details card
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(18.w),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFAF9F4)
                                .withValues(alpha: 0.90),
                            borderRadius: BorderRadius.circular(22.r),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.9),
                              width: 1.1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: ZemyoraColors.forestGreen
                                    .withValues(alpha: 0.05),
                                blurRadius: 18,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Booking details',
                                style: TextStyle(
                                  fontSize: 14.5.sp,
                                  fontWeight: FontWeight.w700,
                                  color: ZemyoraColors.headingDark,
                                ),
                              ),
                              SizedBox(height: 14.h),
                              Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(18.r),
                                    child: DoctorNetworkImage(
                                      imageUrl: doctor.imageUrl,
                                      width: 58.w,
                                      height: 58.w,
                                    ),
                                  ),
                                  SizedBox(width: 14.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          doctor.name,
                                          style: TextStyle(
                                            fontSize: 15.sp,
                                            fontWeight: FontWeight.w700,
                                            color: ZemyoraColors.headingDark,
                                          ),
                                        ),
                                        SizedBox(height: 3.h),
                                        Text(
                                          vm.consultationTypeLabel,
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            color: ZemyoraColors.mutedText,
                                          ),
                                        ),
                                        SizedBox(height: 2.h),
                                        Text(
                                          vm.dateTimeLabel,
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
                                padding: EdgeInsets.symmetric(vertical: 14.h),
                                child: Divider(
                                  color: ZemyoraColors.inactiveDot
                                      .withValues(alpha: 0.65),
                                  height: 1,
                                ),
                              ),
                              _DetailRow(
                                label: 'Appointment ID',
                                value: vm.params.appointmentId,
                              ),
                              SizedBox(height: 10.h),
                              _DetailRow(
                                label: 'Patient',
                                value: vm.params.patient.name,
                              ),
                              SizedBox(height: 10.h),
                              _DetailRow(
                                label: 'Amount paid',
                                value: vm.amountPaidLabel,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 18.h),

                        // Reminder caption
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.notifications_none_rounded,
                              size: 18.sp,
                              color: ZemyoraColors.bodyDark,
                            ),
                            SizedBox(width: 8.w),
                            Text(
                              "We'll remind you before your appointment.",
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w400,
                                color: ZemyoraColors.mutedText,
                              ),
                            ),
                          ],
                        ),

                        const Spacer(flex: 2),

                        // Go to my Appointments CTA
                        SizedBox(
                          width: double.infinity,
                          height: 54.h,
                          child: Material(
                            color: ZemyoraColors.forestGreen,
                            borderRadius: BorderRadius.circular(28.r),
                            child: InkWell(
                              onTap: () => vm.onGoToAppointments(context),
                              borderRadius: BorderRadius.circular(28.r),
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 24.w),
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Text(
                                      'Go to my Appointments',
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
                        SizedBox(height: 16.h),

                        // Back to home link
                        GestureDetector(
                          onTap: () => vm.onBackToHome(context),
                          behavior: HitTestBehavior.opaque,
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 14.w,
                              vertical: 6.h,
                            ),
                            child: Text(
                              'Back to home',
                              style: TextStyle(
                                fontSize: 13.5.sp,
                                fontWeight: FontWeight.w700,
                                color: ZemyoraColors.forestGreen,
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
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({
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
            fontSize: 12.5.sp,
            fontWeight: FontWeight.w400,
            color: ZemyoraColors.mutedText,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w700,
            color: ZemyoraColors.headingDark,
          ),
        ),
      ],
    );
  }
}
