import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora/features/my_appointments/view_model/reschedule_success_view_model.dart';
import 'package:zemyora/widgets/doctor_network_image.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_premium_success_layout.dart';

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

class _RescheduleSuccessScreenState extends State<RescheduleSuccessScreen> {
  late final RescheduleSuccessViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = RescheduleSuccessViewModel(params: widget.params);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: Consumer<RescheduleSuccessViewModel>(
        builder: (context, vm, _) {
          final item = vm.params.appointment;

          return ZemyoraPremiumSuccessLayout(
            showBackButton: false,
            scrollable: true,
            title: 'Appointment\nrescheduled!',
            subtitle: 'Your new appointment is confirmed.',
            summaryCard: Column(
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
                        crossAxisAlignment: CrossAxisAlignment.start,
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
                    color: ZemyoraColors.inactiveDot.withValues(alpha: 0.65),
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
                        crossAxisAlignment: CrossAxisAlignment.start,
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
                    color: ZemyoraColors.inactiveDot.withValues(alpha: 0.65),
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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
            belowCard: Row(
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
            primaryButtonLabel: 'View my appointments',
            onPrimaryPressed: () => vm.onViewMyAppointments(context),
            secondaryButtonLabel: 'Back to home',
            onSecondaryPressed: () => vm.onBackToHome(context),
            secondaryAsTextLink: true,
          );
        },
      ),
    );
  }
}
