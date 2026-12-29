import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora/features/my_appointments/view_model/reschedule_success_view_model.dart';
import 'package:zemyora/widgets/doctor_network_image.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Reschedule Success Screen in the My Appointments & Care Plans feature.
class RescheduleSuccessScreen extends StatefulWidget {
  static const routeName = '/RescheduleSuccessScreen';

  final RescheduleSuccessParams params;

  const RescheduleSuccessScreen({
    super.key,
    required this.params,
  });

  @override
  State<RescheduleSuccessScreen> createState() =>
      _RescheduleSuccessScreenState();
}

class _RescheduleSuccessScreenState extends State<RescheduleSuccessScreen>
    with SingleTickerProviderStateMixin {
  late final RescheduleSuccessViewModel _viewModel;
  late final AnimationController _badgeController;
  late final Animation<double> _badgeScale;

  @override
  void initState() {
    super.initState();
    _viewModel = RescheduleSuccessViewModel(params: widget.params);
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
            child: Consumer<RescheduleSuccessViewModel>(
              builder: (context, vm, _) {
                final item = vm.params.appointment;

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
                            width: 112.w,
                            height: 112.w,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: ZemyoraColors.sageRing
                                  .withValues(alpha: 0.72),
                            ),
                            alignment: Alignment.center,
                            child: Container(
                              width: 84.w,
                              height: 84.w,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: ZemyoraColors.outerBadgeRing,
                              ),
                              alignment: Alignment.center,
                              child: Icon(
                                Icons.check_rounded,
                                size: 40.sp,
                                color: ZemyoraColors.forestGreen,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 20.h),

                        Text(
                          'Appointment\nrescheduled!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 25.sp,
                            fontWeight: FontWeight.w800,
                            color: ZemyoraColors.headingDark,
                            height: 1.18,
                            letterSpacing: -0.5,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          'Your new appointment is confirmed.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: ZemyoraColors.mutedText,
                          ),
                        ),
                        SizedBox(height: 24.h),

                        // Updated booking details card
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
                                'Updated booking details',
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
                                      imageUrl: item.doctor.imageUrl,
                                      width: 56.w,
                                      height: 56.w,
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
                                          item.consultationType,
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            color: ZemyoraColors.mutedText,
                                          ),
                                        ),
                                        SizedBox(height: 2.h),
                                        Text(
                                          item.patientName,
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
                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 14.h),
                                child: Divider(
                                  color: ZemyoraColors.inactiveDot
                                      .withValues(alpha: 0.65),
                                  height: 1,
                                ),
                              ),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: EdgeInsets.only(top: 2.h),
                                    child: Icon(
                                      Icons.calendar_today_outlined,
                                      size: 18.sp,
                                      color: ZemyoraColors.headingDark,
                                    ),
                                  ),
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'New date & time',
                                          style: TextStyle(
                                            fontSize: 11.5.sp,
                                            color: ZemyoraColors.mutedText,
                                          ),
                                        ),
                                        SizedBox(height: 3.h),
                                        Text(
                                          vm.params.newDateLabel,
                                          style: TextStyle(
                                            fontSize: 14.5.sp,
                                            fontWeight: FontWeight.w700,
                                            color: ZemyoraColors.headingDark,
                                          ),
                                        ),
                                        SizedBox(height: 2.h),
                                        Text(
                                          vm.params.newTimeLabel,
                                          style: TextStyle(
                                            fontSize: 12.5.sp,
                                            fontWeight: FontWeight.w700,
                                            color: ZemyoraColors.headingDark,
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
                              Text(
                                'Previous appointment',
                                style: TextStyle(
                                  fontSize: 11.5.sp,
                                  color: ZemyoraColors.mutedText,
                                ),
                              ),
                              SizedBox(height: 3.h),
                              Text(
                                vm.params.previousDateTimeLabel,
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: ZemyoraColors.bodyDark,
                                ),
                              ),
                              SizedBox(height: 10.h),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Booking ID',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      color: ZemyoraColors.mutedText,
                                    ),
                                  ),
                                  Text(
                                    item.id,
                                    style: TextStyle(
                                      fontSize: 12.5.sp,
                                      fontWeight: FontWeight.w700,
                                      color: ZemyoraColors.headingDark,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 18.h),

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
                              "We'll remind you before your new appointment.",
                              style: TextStyle(
                                fontSize: 11.5.sp,
                                color: ZemyoraColors.mutedText,
                              ),
                            ),
                          ],
                        ),

                        const Spacer(flex: 2),

                        // View my appointments CTA
                        SizedBox(
                          width: double.infinity,
                          height: 54.h,
                          child: Material(
                            color: ZemyoraColors.forestGreen,
                            borderRadius: BorderRadius.circular(28.r),
                            child: InkWell(
                              onTap: () => vm.onViewMyAppointments(context),
                              borderRadius: BorderRadius.circular(28.r),
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 24.w),
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Text(
                                      'View my appointments',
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
                        SizedBox(height: 14.h),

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
