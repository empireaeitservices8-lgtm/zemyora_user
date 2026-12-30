import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora/features/my_appointments/view_model/consultation_ended_view_model.dart';
import 'package:zemyora/widgets/doctor_network_image.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_premium_success_layout.dart';

/// UI screen for Consultation Ended Screen in the My Appointments & Care Plans feature.
class ConsultationEndedScreen extends StatefulWidget {
  static const routeName = '/ConsultationEndedScreen';

  final ConsultationEndedParams params;

  const ConsultationEndedScreen({
    super.key,
    required this.params,
  });

  @override
  State<ConsultationEndedScreen> createState() =>
      _ConsultationEndedScreenState();
}

class _ConsultationEndedScreenState extends State<ConsultationEndedScreen> {
  late final ConsultationEndedViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ConsultationEndedViewModel(params: widget.params);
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
      child: Consumer<ConsultationEndedViewModel>(
        builder: (context, vm, _) {
          final item = vm.params.appointment;

          return ZemyoraPremiumSuccessLayout(
            showBackButton: false,
            scrollable: true,
            title: 'Consultation ended',
            subtitle: vm.endedSubtitle,
            summaryCard: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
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
                          SizedBox(height: 3.h),
                          Text(
                            '${item.doctor.qualification} · ${item.doctor.specialisation}',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: ZemyoraColors.mutedText,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            vm.consultationTypeLabel,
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
                _SummaryRow(label: 'Patient', value: item.patientName),
                SizedBox(height: 10.h),
                _SummaryRow(label: 'Call duration', value: vm.formattedDuration),
                SizedBox(height: 10.h),
                _SummaryRow(label: 'Date', value: vm.formattedDate),
              ],
            ),
            belowCard: Container(
              width: double.infinity,
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: const Color(0xFFFAF9F4).withValues(alpha: 0.90),
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.9),
                  width: 1.1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40.w,
                        height: 40.w,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFFE2EAD5),
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.description_outlined,
                          size: 20.sp,
                          color: ZemyoraColors.forestGreen,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Prescription',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w700,
                                color: ZemyoraColors.headingDark,
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              'Available once issued by your doctor.',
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
                  SizedBox(height: 10.h),
                  Text(
                    'Check My appointments for updates.',
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      color: ZemyoraColors.mutedText,
                    ),
                  ),
                ],
              ),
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

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryRow({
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
