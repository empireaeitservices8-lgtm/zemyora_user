import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora/features/doc/view_model/booking_success_view_model.dart';
import 'package:zemyora/widgets/doctor_network_image.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_premium_success_layout.dart';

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

class _BookingSuccessScreenState extends State<BookingSuccessScreen> {
  late final BookingSuccessViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = BookingSuccessViewModel(params: widget.params);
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
      child: Consumer<BookingSuccessViewModel>(
        builder: (context, vm, _) {
          final doctor = vm.params.doctor;

          return ZemyoraPremiumSuccessLayout(
            showBackButton: false,
            title: 'Appointment confirmed!',
            subtitle: 'Your consultation is booked.',
            summaryCard: Column(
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
                        crossAxisAlignment: CrossAxisAlignment.start,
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
                    color: ZemyoraColors.inactiveDot.withValues(alpha: 0.65),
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
                  "We'll remind you before your appointment.",
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: ZemyoraColors.mutedText,
                  ),
                ),
              ],
            ),
            primaryButtonLabel: 'Go to my Appointments',
            onPrimaryPressed: () => vm.onGoToAppointments(context),
            secondaryButtonLabel: 'Back to home',
            onSecondaryPressed: () => vm.onBackToHome(context),
            secondaryAsTextLink: true,
          );
        },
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
