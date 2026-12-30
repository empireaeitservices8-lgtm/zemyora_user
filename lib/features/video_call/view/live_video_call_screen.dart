import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora/features/video_call/view_model/live_video_call_view_model.dart';
import 'package:zemyora/widgets/doctor_network_image.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Live Video Call Screen in the Video Call feature.
class LiveVideoCallScreen extends StatefulWidget {
  static const routeName = '/LiveVideoCallScreen';

  final LiveVideoCallParams params;

  const LiveVideoCallScreen({
    super.key,
    required this.params,
  });

  @override
  State<LiveVideoCallScreen> createState() => _LiveVideoCallScreenState();
}

class _LiveVideoCallScreenState extends State<LiveVideoCallScreen> {
  late final LiveVideoCallViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = LiveVideoCallViewModel(params: widget.params);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _showEndCallSheet(BuildContext context, LiveVideoCallViewModel vm) {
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
                  'End video call?',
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
              child: Consumer<LiveVideoCallViewModel>(
                builder: (context, vm, _) {
                  final item = vm.params.appointment;

                  return SafeArea(
                    top: false,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        16.w,
                        30.spMin,
                        16.w,
                        bottomInset > 0 ? 10.h : 16.h,
                      ),
                      child: Column(
                        children: [
                          // Top bar
                          SizedBox(
                            height: 42.h,
                            child: Row(
                              children: [
                                _TopCircleButton(
                                  icon: Icons.arrow_back_rounded,
                                  onTap: () => _showEndCallSheet(context, vm),
                                ),
                                Expanded(
                                  child: Text(
                                    'Video consultation',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 17.sp,
                                      fontWeight: FontWeight.w700,
                                      color: ZemyoraColors.headingDark,
                                    ),
                                  ),
                                ),
                                _TopCircleButton(
                                  icon: Icons.verified_user_outlined,
                                  onTap: () {},
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 14.h),

                          // Live doctor video feed card
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(22.r),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  vm.remoteVideoWidget ??
                                      DoctorNetworkImage(
                                        imageUrl: item.doctor.imageUrl,
                                        fit: BoxFit.cover,
                                        alignment: Alignment.topCenter,
                                        iconSize: 72.sp,
                                      ),

                                  // Subtle bottom gradient for doctor name
                                  Positioned(
                                    left: 0,
                                    right: 0,
                                    bottom: 0,
                                    height: 110.h,
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Colors.transparent,
                                            Colors.black.withValues(alpha: 0.6),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),

                                  // Top-left Connected pill
                                  Positioned(
                                    top: 14.h,
                                    left: 14.w,
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 12.w,
                                        vertical: 6.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF284233)
                                            .withValues(alpha: 0.85),
                                        borderRadius:
                                            BorderRadius.circular(16.r),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                            width: 7.w,
                                            height: 7.w,
                                            decoration: const BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: Color(0xFF66C77A),
                                            ),
                                          ),
                                          SizedBox(width: 6.w),
                                          Text(
                                            'Connected',
                                            style: TextStyle(
                                              fontSize: 11.sp,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),

                                  // Top-right Call timer pill
                                  Positioned(
                                    top: 14.h,
                                    right: 14.w,
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 12.w,
                                        vertical: 6.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF284233)
                                            .withValues(alpha: 0.85),
                                        borderRadius:
                                            BorderRadius.circular(16.r),
                                      ),
                                      child: Text(
                                        vm.formattedDuration,
                                        style: TextStyle(
                                          fontSize: 11.5.sp,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),

                                  // Bottom-left Doctor name & specialisation
                                  Positioned(
                                    left: 16.w,
                                    bottom: 16.h,
                                    right: 120.w,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          item.doctor.name,
                                          style: TextStyle(
                                            fontSize: 16.5.sp,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                        ),
                                        SizedBox(height: 2.h),
                                        Text(
                                          item.doctor.specialisation,
                                          style: TextStyle(
                                            fontSize: 11.5.sp,
                                            color: Colors.white
                                                .withValues(alpha: 0.85),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // Bottom-right Self PiP card
                                  Positioned(
                                    right: 12.w,
                                    bottom: 12.h,
                                    child: ClipRRect(
                                      borderRadius:
                                          BorderRadius.circular(16.r),
                                      child: Container(
                                        width: 96.w,
                                        height: 126.h,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF2B4635),
                                          borderRadius:
                                              BorderRadius.circular(16.r),
                                          border: Border.all(
                                            color: Colors.white
                                                .withValues(alpha: 0.6),
                                            width: 1.2,
                                          ),
                                        ),
                                        child: vm.localVideoWidget ??
                                            Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Container(
                                                  width: 42.w,
                                                  height: 42.w,
                                                  decoration:
                                                      const BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    color: Color(0xFFDCE6CE),
                                                  ),
                                                  alignment: Alignment.center,
                                                  child: Icon(
                                                    vm.isVideoOn
                                                        ? Icons
                                                            .person_outline_rounded
                                                        : Icons
                                                            .videocam_off_outlined,
                                                    size: 22.sp,
                                                    color: ZemyoraColors
                                                        .forestGreen,
                                                  ),
                                                ),
                                                SizedBox(height: 8.h),
                                                Text(
                                                  'You',
                                                  style: TextStyle(
                                                    fontSize: 12.sp,
                                                    fontWeight: FontWeight.w700,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                                SizedBox(height: 2.h),
                                                Text(
                                                  vm.isVideoOn
                                                      ? 'Camera on'
                                                      : 'Camera off',
                                                  style: TextStyle(
                                                    fontSize: 10.sp,
                                                    color: Colors.white
                                                        .withValues(
                                                            alpha: 0.78),
                                                  ),
                                                ),
                                              ],
                                            ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: 14.h),

                          // Bottom controls card
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.fromLTRB(
                              14.w,
                              16.h,
                              14.w,
                              12.h,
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
                                      MainAxisAlignment.spaceAround,
                                  children: [
                                    _CallControlButton(
                                      icon: vm.isMuted
                                          ? Icons.mic_off_outlined
                                          : Icons.mic_none_rounded,
                                      label: vm.isMuted ? 'Unmute' : 'Mute',
                                      isHighlighted: vm.isMuted,
                                      onTap: vm.toggleMute,
                                    ),
                                    _CallControlButton(
                                      icon: vm.isVideoOn
                                          ? Icons.videocam_outlined
                                          : Icons.videocam_off_outlined,
                                      label: vm.isVideoOn
                                          ? 'Stop video'
                                          : 'Start video',
                                      isHighlighted: vm.isVideoOn,
                                      onTap: vm.toggleVideo,
                                    ),
                                    _CallControlButton(
                                      icon: vm.isSpeakerOn
                                          ? Icons.volume_up_outlined
                                          : Icons.volume_off_outlined,
                                      label: 'Speaker',
                                      isHighlighted: !vm.isSpeakerOn,
                                      onTap: vm.toggleSpeaker,
                                    ),
                                    _CallControlButton(
                                      icon: Icons.call_end_rounded,
                                      label: 'End call',
                                      isDestructive: true,
                                      onTap: () =>
                                          _showEndCallSheet(context, vm),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 12.h),
                                Text(
                                  'Private consultation',
                                  style: TextStyle(
                                    fontSize: 11.sp,
                                    color: ZemyoraColors.mutedText,
                                  ),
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

class _TopCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _TopCircleButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.94),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 40.w,
          height: 40.w,
          child: Icon(
            icon,
            size: 20.sp,
            color: ZemyoraColors.headingDark,
          ),
        ),
      ),
    );
  }
}

class _CallControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isHighlighted;
  final bool isDestructive;
  final VoidCallback onTap;

  const _CallControlButton({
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
            width: 50.w,
            height: 50.w,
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
              fontSize: 11.sp,
              fontWeight: FontWeight.w600,
              color: ZemyoraColors.headingDark,
            ),
          ),
        ],
      ),
    );
  }
}
