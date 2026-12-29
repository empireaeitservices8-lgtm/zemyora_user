import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora/features/audio_call/view_model/audio_waiting_view_model.dart';
import 'package:zemyora/widgets/doctor_network_image.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Audio Waiting Screen in the Audio Call feature.
class AudioWaitingScreen extends StatefulWidget {
  static const routeName = '/AudioWaitingScreen';

  final AudioWaitingParams params;

  const AudioWaitingScreen({
    super.key,
    required this.params,
  });

  @override
  State<AudioWaitingScreen> createState() => _AudioWaitingScreenState();
}

class _AudioWaitingScreenState extends State<AudioWaitingScreen>
    with SingleTickerProviderStateMixin {
  late final AudioWaitingViewModel _viewModel;
  late final AnimationController _ringController;

  @override
  void initState() {
    super.initState();
    _viewModel = AudioWaitingViewModel(params: widget.params);
    _ringController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _ringController.dispose();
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
            child: Consumer<AudioWaitingViewModel>(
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
                                    onTap: () => vm.onLeaveWaitingRoom(context),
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
                                'Audio consultation',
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

                        // Doctor card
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
                                borderRadius: BorderRadius.circular(16.r),
                                child: DoctorNetworkImage(
                                  imageUrl: item.doctor.imageUrl,
                                  width: 54.w,
                                  height: 54.w,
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
                                      '${item.doctor.qualification} · ${item.doctor.specialisation}',
                                      style: TextStyle(
                                        fontSize: 11.5.sp,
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

                        const Spacer(flex: 2),

                        // Animated waiting ring + phone icon
                        SizedBox(
                          width: 134.w,
                          height: 134.w,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                width: 134.w,
                                height: 134.w,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: ZemyoraColors.sageRing
                                      .withValues(alpha: 0.68),
                                ),
                              ),
                              RotationTransition(
                                turns: _ringController,
                                child: CustomPaint(
                                  size: Size(118.w, 118.w),
                                  painter: _AudioWaitingArcPainter(
                                    color: ZemyoraColors.forestGreen,
                                  ),
                                ),
                              ),
                              Container(
                                width: 96.w,
                                height: 96.w,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: ZemyoraColors.outerBadgeRing,
                                ),
                                alignment: Alignment.center,
                                child: Icon(
                                  Icons.call_outlined,
                                  size: 36.sp,
                                  color: ZemyoraColors.forestGreen,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 22.h),

                        Text(
                          'Waiting for your doctor',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 22.sp,
                            fontWeight: FontWeight.w800,
                            color: ZemyoraColors.headingDark,
                            letterSpacing: -0.4,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          "You have joined the consultation room.\nWe'll connect you when the doctor joins.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.5.sp,
                            color: ZemyoraColors.mutedText,
                            height: 1.45,
                          ),
                        ),
                        SizedBox(height: 24.h),

                        // Microphone ready card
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
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 28.w,
                                    height: 28.w,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Color(0xFFE2EAD5),
                                    ),
                                    alignment: Alignment.center,
                                    child: Icon(
                                      Icons.check_rounded,
                                      size: 16.sp,
                                      color: ZemyoraColors.forestGreen,
                                    ),
                                  ),
                                  SizedBox(width: 10.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Microphone is ready',
                                          style: TextStyle(
                                            fontSize: 13.5.sp,
                                            fontWeight: FontWeight.w700,
                                            color: ZemyoraColors.headingDark,
                                          ),
                                        ),
                                        SizedBox(height: 2.h),
                                        Text(
                                          'Keep your phone nearby.',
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
                                padding: EdgeInsets.symmetric(vertical: 12.h),
                                child: Divider(
                                  color: ZemyoraColors.inactiveDot
                                      .withValues(alpha: 0.65),
                                  height: 1,
                                ),
                              ),
                              Text(
                                'Please keep this screen open.',
                                style: TextStyle(
                                  fontSize: 11.5.sp,
                                  color: ZemyoraColors.mutedText,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const Spacer(flex: 2),

                        // Continue button
                        SizedBox(
                          width: double.infinity,
                          height: 50.h,
                          child: Material(
                            color: ZemyoraColors.forestGreen,
                            borderRadius: BorderRadius.circular(26.r),
                            child: InkWell(
                              onTap: () => vm.onContinueToCall(context),
                              borderRadius: BorderRadius.circular(26.r),
                              child: Center(
                                child: Text(
                                  'Continue',
                                  style: TextStyle(
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 10.h),

                        // Leave waiting room button
                        SizedBox(
                          width: double.infinity,
                          height: 48.h,
                          child: OutlinedButton(
                            onPressed: () => vm.onLeaveWaitingRoom(context),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                color: ZemyoraColors.forestGreen,
                                width: 1.1,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24.r),
                              ),
                            ),
                            child: Text(
                              'Leave waiting room',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w700,
                                color: ZemyoraColors.headingDark,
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

class _AudioWaitingArcPainter extends CustomPainter {
  final Color color;

  const _AudioWaitingArcPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final rect = Rect.fromLTWH(2, 2, size.width - 4, size.height - 4);
    canvas.drawArc(rect, -math.pi / 2, math.pi * 0.55, false, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
