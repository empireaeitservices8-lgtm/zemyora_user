import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora/features/my_appointments/view_model/join_consultation_view_model.dart';
import 'package:zemyora/features/my_appointments/view_model/my_appointments_view_model.dart';
import 'package:zemyora/widgets/doctor_network_image.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Join Consultation Screen in the My Appointments & Care Plans feature.
class JoinConsultationScreen extends StatefulWidget {
  static const routeName = '/JoinConsultationScreen';

  final AppointmentItem appointment;

  const JoinConsultationScreen({
    super.key,
    required this.appointment,
  });

  @override
  State<JoinConsultationScreen> createState() => _JoinConsultationScreenState();
}

class _JoinConsultationScreenState extends State<JoinConsultationScreen> {
  late final JoinConsultationViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = JoinConsultationViewModel(appointment: widget.appointment);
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
            child: Consumer<JoinConsultationViewModel>(
              builder: (context, vm, _) {
                final item = vm.appointment;

                return SafeArea(
                  top: false,
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(20.w, 30.spMin, 20.w, 28.h),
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
                                  color: Colors.white.withValues(alpha: 0.94),
                                  shape: const CircleBorder(),
                                  child: InkWell(
                                    onTap: () => Navigator.maybePop(context),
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
                                'Join consultation',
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

                        // Compact doctor card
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
                              ClipOval(
                                child: DoctorNetworkImage(
                                  imageUrl: item.doctor.imageUrl,
                                  width: 48.w,
                                  height: 48.w,
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.doctor.name,
                                      style: TextStyle(
                                        fontSize: 14.5.sp,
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
                                      item.dateTimeLabel,
                                      style: TextStyle(
                                        fontSize: 11.5.sp,
                                        fontWeight: FontWeight.w600,
                                        color: ZemyoraColors.headingDark,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 18.h),

                        // Dark green camera preview card
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(14.w),
                          decoration: BoxDecoration(
                            color: const Color(0xFF33503F),
                            borderRadius: BorderRadius.circular(24.r),
                          ),
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.fromLTRB(
                              14.w,
                              14.h,
                              14.w,
                              22.h,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF425F4D),
                              borderRadius: BorderRadius.circular(18.r),
                            ),
                            child: Column(
                              children: [
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 10.w,
                                      vertical: 5.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEEF2E4),
                                      borderRadius: BorderRadius.circular(14.r),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          width: 6.w,
                                          height: 6.w,
                                          decoration: const BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: Color(0xFF4A7C59),
                                          ),
                                        ),
                                        SizedBox(width: 6.w),
                                        Text(
                                          'Device check',
                                          style: TextStyle(
                                            fontSize: 11.sp,
                                            fontWeight: FontWeight.w600,
                                            color: ZemyoraColors.headingDark,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                SizedBox(height: 20.h),
                                Container(
                                  width: 84.w,
                                  height: 84.w,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Color(0xFFDCE6CE),
                                  ),
                                  alignment: Alignment.center,
                                  child: Icon(
                                    vm.isCameraOn
                                        ? Icons.person_outline_rounded
                                        : Icons.videocam_off_outlined,
                                    size: 36.sp,
                                    color: ZemyoraColors.forestGreen,
                                  ),
                                ),
                                SizedBox(height: 14.h),
                                Text(
                                  item.patientName,
                                  style: TextStyle(
                                    fontSize: 15.5.sp,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(height: 3.h),
                                Text(
                                  vm.isCameraOn
                                      ? 'Camera preview'
                                      : 'Camera is off',
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: Colors.white.withValues(alpha: 0.78),
                                  ),
                                ),
                                SizedBox(height: 22.h),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    _DeviceToggleButton(
                                      icon: vm.isMicOn
                                          ? Icons.mic_none_rounded
                                          : Icons.mic_off_outlined,
                                      label: vm.isMicOn ? 'Mic on' : 'Mic off',
                                      isActive: vm.isMicOn,
                                      onTap: vm.toggleMic,
                                    ),
                                    SizedBox(width: 24.w),
                                    _DeviceToggleButton(
                                      icon: vm.isCameraOn
                                          ? Icons.videocam_outlined
                                          : Icons.videocam_off_outlined,
                                      label: vm.isCameraOn
                                          ? 'Camera on'
                                          : 'Camera off',
                                      isActive: vm.isCameraOn,
                                      onTap: vm.toggleCamera,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: 20.h),

                        // Before you join
                        Text(
                          'Before you join',
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w700,
                            color: ZemyoraColors.headingDark,
                          ),
                        ),
                        SizedBox(height: 10.h),
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(16.w),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFAF9F4)
                                .withValues(alpha: 0.90),
                            borderRadius: BorderRadius.circular(18.r),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.9),
                              width: 1.1,
                            ),
                          ),
                          child: Column(
                            children: [
                              const _ChecklistRow(
                                text: 'Allow microphone and camera access',
                              ),
                              SizedBox(height: 12.h),
                              const _ChecklistRow(
                                text: 'Find a quiet, private place',
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 18.h),

                        // Join video call CTA
                        SizedBox(
                          width: double.infinity,
                          height: 52.h,
                          child: Material(
                            color: ZemyoraColors.forestGreen,
                            borderRadius: BorderRadius.circular(26.r),
                            child: InkWell(
                              onTap: () => vm.onJoinVideoCall(context),
                              borderRadius: BorderRadius.circular(26.r),
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 24.w),
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Text(
                                      'Join video call',
                                      style: TextStyle(
                                        fontSize: 14.5.sp,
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
                        SizedBox(height: 12.h),

                        // Join audio call CTA
                        SizedBox(
                          width: double.infinity,
                          height: 52.h,
                          child: Material(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(26.r),
                            elevation: 0,
                            child: InkWell(
                              onTap: () => vm.onJoinAudioCall(context),
                              borderRadius: BorderRadius.circular(26.r),
                              child: Container(
                                padding: EdgeInsets.symmetric(horizontal: 24.w),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(26.r),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black
                                          .withValues(alpha: 0.05),
                                      blurRadius: 10,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Text(
                                      'Join audio call',
                                      style: TextStyle(
                                        fontSize: 14.5.sp,
                                        fontWeight: FontWeight.w700,
                                        color: ZemyoraColors.headingDark,
                                      ),
                                    ),
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: Icon(
                                        Icons.arrow_forward_rounded,
                                        color: ZemyoraColors.headingDark,
                                        size: 20.sp,
                                      ),
                                    ),
                                  ],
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
      ),
    );
  }
}

class _DeviceToggleButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _DeviceToggleButton({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 48.w,
            height: 48.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isActive
                  ? Colors.white
                  : Colors.white.withValues(alpha: 0.18),
            ),
            alignment: Alignment.center,
            child: Icon(
              icon,
              size: 22.sp,
              color: isActive ? ZemyoraColors.forestGreen : Colors.white,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w500,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChecklistRow extends StatelessWidget {
  final String text;

  const _ChecklistRow({required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.check_rounded,
          size: 17.sp,
          color: ZemyoraColors.forestGreen,
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12.5.sp,
              fontWeight: FontWeight.w400,
              color: ZemyoraColors.bodyDark,
            ),
          ),
        ),
      ],
    );
  }
}
