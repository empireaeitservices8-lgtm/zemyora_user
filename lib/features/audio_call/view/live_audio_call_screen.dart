import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora/features/audio_call/view_model/live_audio_call_view_model.dart';
import 'package:zemyora/widgets/doctor_network_image.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Live Audio Call Screen in the Audio Call feature.
class LiveAudioCallScreen extends StatefulWidget {
  static const routeName = '/LiveAudioCallScreen';

  final LiveAudioCallParams params;

  const LiveAudioCallScreen({
    super.key,
    required this.params,
  });

  @override
  State<LiveAudioCallScreen> createState() => _LiveAudioCallScreenState();
}

class _LiveAudioCallScreenState extends State<LiveAudioCallScreen>
    with SingleTickerProviderStateMixin {
  late final LiveAudioCallViewModel _viewModel;
  late final AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    _viewModel = LiveAudioCallViewModel(params: widget.params);
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _waveController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  void _showEndCallSheet(BuildContext context, LiveAudioCallViewModel vm) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (ctx) {
        final bottomInset = MediaQuery.of(ctx).padding.bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(
            16.w,
            0,
            16.w,
            bottomInset > 0 ? bottomInset + 12.h : 20.h,
          ),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(22.w, 12.h, 22.w, 22.h),
            decoration: BoxDecoration(
              color: const Color(0xFFF6F5EE),
              borderRadius: BorderRadius.circular(28.r),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 36.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: ZemyoraColors.inactiveDot,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
                SizedBox(height: 20.h),
                Container(
                  width: 54.w,
                  height: 54.w,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFFF3D8D6),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.call_end_rounded,
                    size: 24.sp,
                    color: const Color(0xFFA34842),
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  'End audio call?',
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w800,
                    color: ZemyoraColors.headingDark,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  'Are you sure you want to leave\nthis consultation?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5.sp,
                    color: ZemyoraColors.mutedText,
                    height: 1.4,
                  ),
                ),
                SizedBox(height: 22.h),
                SizedBox(
                  width: double.infinity,
                  height: 50.h,
                  child: Material(
                    color: const Color(0xFFA34842),
                    borderRadius: BorderRadius.circular(26.r),
                    child: InkWell(
                      onTap: () => vm.onEndCallConfirmed(ctx),
                      borderRadius: BorderRadius.circular(26.r),
                      child: Center(
                        child: Text(
                          'End call',
                          style: TextStyle(
                            fontSize: 14.5.sp,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 14.h),
                GestureDetector(
                  onTap: () => Navigator.pop(ctx),
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 6.h,
                    ),
                    child: Text(
                      'Continue consultation',
                      style: TextStyle(
                        fontSize: 13.5.sp,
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
    );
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
        child: PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) {
              _showEndCallSheet(context, _viewModel);
            }
          },
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: ZemyoraBackground(
              child: Consumer<LiveAudioCallViewModel>(
                builder: (context, vm, _) {
                  final item = vm.params.appointment;

                  return SafeArea(
                    top: false,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        18.w,
                        30.spMin,
                        18.w,
                        bottomInset > 0 ? 10.h : 18.h,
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
                                      onTap: () =>
                                          _showEndCallSheet(context, vm),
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

                          // Main audio call card
                          Expanded(
                            child: Container(
                              width: double.infinity,
                              padding: EdgeInsets.symmetric(
                                horizontal: 20.w,
                                vertical: 24.h,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFAF9F4)
                                    .withValues(alpha: 0.90),
                                borderRadius: BorderRadius.circular(26.r),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  width: 1.1,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  // Connected pill
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 14.w,
                                      vertical: 6.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFDFEAD4),
                                      borderRadius: BorderRadius.circular(16.r),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          width: 7.w,
                                          height: 7.w,
                                          decoration: const BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: Color(0xFF4A7C59),
                                          ),
                                        ),
                                        SizedBox(width: 6.w),
                                        Text(
                                          'Connected',
                                          style: TextStyle(
                                            fontSize: 11.5.sp,
                                            fontWeight: FontWeight.w700,
                                            color: ZemyoraColors.forestGreen,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Spacer(),

                                  // Circular framed doctor avatar
                                  Container(
                                    width: 166.w,
                                    height: 166.w,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: ZemyoraColors.sageRing
                                          .withValues(alpha: 0.72),
                                    ),
                                    alignment: Alignment.center,
                                    child: Container(
                                      width: 148.w,
                                      height: 148.w,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 3,
                                        ),
                                      ),
                                      child: ClipOval(
                                        child: DoctorNetworkImage(
                                          imageUrl: item.doctor.imageUrl,
                                          fit: BoxFit.cover,
                                          alignment: Alignment.topCenter,
                                          iconSize: 56.sp,
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 20.h),

                                  Text(
                                    item.doctor.name,
                                    style: TextStyle(
                                      fontSize: 21.sp,
                                      fontWeight: FontWeight.w800,
                                      color: ZemyoraColors.headingDark,
                                      letterSpacing: -0.4,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    item.doctor.specialisation,
                                    style: TextStyle(
                                      fontSize: 12.5.sp,
                                      color: ZemyoraColors.mutedText,
                                    ),
                                  ),
                                  SizedBox(height: 18.h),

                                  // Animated waveform bars
                                  AnimatedBuilder(
                                    animation: _waveController,
                                    builder: (context, _) {
                                      return _AudioWaveform(
                                        phase: _waveController.value,
                                        isMuted: vm.isMuted,
                                      );
                                    },
                                  ),
                                  SizedBox(height: 14.h),

                                  Text(
                                    vm.formattedDuration,
                                    style: TextStyle(
                                      fontSize: 25.sp,
                                      fontWeight: FontWeight.w800,
                                      color: ZemyoraColors.forestGreen,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    vm.isMuted
                                        ? 'Microphone muted'
                                        : 'Audio call in progress',
                                    style: TextStyle(
                                      fontSize: 11.5.sp,
                                      color: ZemyoraColors.mutedText,
                                    ),
                                  ),
                                  const Spacer(),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: 14.h),

                          // Bottom controls card
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.fromLTRB(
                              18.w,
                              18.h,
                              18.w,
                              14.h,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFAF9F4)
                                  .withValues(alpha: 0.94),
                              borderRadius: BorderRadius.circular(24.r),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.9),
                                width: 1.1,
                              ),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    _AudioControlButton(
                                      icon: vm.isMuted
                                          ? Icons.mic_off_outlined
                                          : Icons.mic_none_rounded,
                                      label: vm.isMuted ? 'Unmute' : 'Mute',
                                      isHighlighted: vm.isMuted,
                                      onTap: vm.toggleMute,
                                    ),
                                    _AudioControlButton(
                                      icon: vm.isSpeakerOn
                                          ? Icons.volume_up_outlined
                                          : Icons.volume_off_outlined,
                                      label: 'Speaker',
                                      isHighlighted: !vm.isSpeakerOn,
                                      onTap: vm.toggleSpeaker,
                                    ),
                                    _AudioControlButton(
                                      icon: Icons.call_end_rounded,
                                      label: 'End call',
                                      isDestructive: true,
                                      onTap: () =>
                                          _showEndCallSheet(context, vm),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 14.h),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.verified_user_outlined,
                                      size: 14.sp,
                                      color: ZemyoraColors.mutedText,
                                    ),
                                    SizedBox(width: 6.w),
                                    Text(
                                      'Private consultation',
                                      style: TextStyle(
                                        fontSize: 11.sp,
                                        color: ZemyoraColors.mutedText,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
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
      ),
    );
  }
}

class _AudioWaveform extends StatelessWidget {
  final double phase;
  final bool isMuted;

  const _AudioWaveform({
    required this.phase,
    required this.isMuted,
  });

  static const List<double> _baseHeights = [
    6,
    10,
    16,
    12,
    22,
    14,
    28,
    18,
    24,
    12,
    16,
    10,
    6,
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 32.h,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: List.generate(_baseHeights.length, (i) {
          final wave = isMuted
              ? 0.25
              : 0.55 + 0.45 * math.sin((phase * 2 * math.pi) + i * 0.65).abs();
          final barHeight = (_baseHeights[i] * wave).clamp(4.0, 30.0);
          return Container(
            width: 3.w,
            height: barHeight.h,
            margin: EdgeInsets.symmetric(horizontal: 2.5.w),
            decoration: BoxDecoration(
              color: ZemyoraColors.forestGreen.withValues(
                alpha: isMuted ? 0.35 : 0.85,
              ),
              borderRadius: BorderRadius.circular(2.r),
            ),
          );
        }),
      ),
    );
  }
}

class _AudioControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isHighlighted;
  final bool isDestructive;
  final VoidCallback onTap;

  const _AudioControlButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isHighlighted = false,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = isDestructive
        ? const Color(0xFFA34842)
        : isHighlighted
            ? ZemyoraColors.forestGreen
            : const Color(0xFFE2EAD5);
    final iconColor = (isDestructive || isHighlighted)
        ? Colors.white
        : ZemyoraColors.forestGreen;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 52.w,
            height: 52.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: bgColor,
            ),
            alignment: Alignment.center,
            child: Icon(
              icon,
              size: 22.sp,
              color: iconColor,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5.sp,
              fontWeight: FontWeight.w600,
              color: ZemyoraColors.headingDark,
            ),
          ),
        ],
      ),
    );
  }
}
