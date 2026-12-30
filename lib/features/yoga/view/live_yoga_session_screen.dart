import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/yoga/model/yoga_booking_models.dart';
import 'package:zemyora/features/yoga/repo/yoga_repo.dart';
import 'package:zemyora/features/yoga/view/yoga_class_completed_screen.dart';
import 'package:zemyora/services/agora_service.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Live Yoga Session Screen in the Yoga feature.
/// Uses APIs: POST /api/v1/yoga/bookings/{id}/join/ + Agora RTC.
class LiveYogaSessionScreen extends StatefulWidget {
  static const String routeName = '/live-yoga-session';

  final YogaBookingItem booking;

  const LiveYogaSessionScreen({
    super.key,
    required this.booking,
  });

  @override
  State<LiveYogaSessionScreen> createState() => _LiveYogaSessionScreenState();
}

class _LiveYogaSessionScreenState extends State<LiveYogaSessionScreen> {
  final YogaRepo _repo = YogaRepo();
  final AgoraCallService _agora = AgoraCallService();

  bool _micMuted = true;
  bool _camOff = true;
  bool _isConnecting = true;

  @override
  void initState() {
    super.initState();
    _agora.addListener(_onAgoraUpdate);
    _connectAgora();
  }

  @override
  void dispose() {
    _agora.removeListener(_onAgoraUpdate);
    _agora.dispose();
    super.dispose();
  }

  void _onAgoraUpdate() {
    if (mounted) setState(() {});
  }

  /// Joins Agora using the pre-fetched room credentials (avoiding a duplicate POST /join/ call).
  Future<void> _connectAgora() async {
    try {
      final preset = widget.booking.agoraSession;
      final join = (preset != null && preset.roomId.isNotEmpty)
          ? preset
          : await _repo.joinYogaBooking(
              bookingId: widget.booking.apiId.isNotEmpty
                  ? widget.booking.apiId
                  : widget.booking.bookingId,
              recordingConsent: true,
            );
      if (join.roomId.isNotEmpty) {
        await _agora.joinChannel(
          appId: join.appId,
          channelId: join.roomId,
          token: join.token,
          uid: join.uid,
          isVideo: true,
          startMuted: _micMuted,
          startCameraOff: _camOff,
        );
      }
    } catch (_) {
      // Keep UI usable if Agora token fetch fails.
    } finally {
      if (mounted) setState(() => _isConnecting = false);
    }
  }

  Future<void> _toggleMic() async {
    setState(() => _micMuted = !_micMuted);
    await _agora.toggleMute();
  }

  Future<void> _toggleCam() async {
    setState(() => _camOff = !_camOff);
    await _agora.toggleCamera();
  }

  void _showLeaveSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFFFAF9F4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20.w,
            20.h,
            20.w,
            MediaQuery.of(sheetContext).padding.bottom + 20.h,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ZemyoraSuccessIconBadge(
                icon: Icons.call_end_rounded,
                iconColor: Color(0xFF9E3B3B),
                size: 64,
              ),
              SizedBox(height: 12.h),
              Text(
                'Leave this class?',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w800,
                  color: ZemyoraColors.headingDark,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                'You can rejoin while the session is live.',
                style: TextStyle(
                  fontSize: 13.sp,
                  color: ZemyoraColors.mutedText,
                ),
              ),
              SizedBox(height: 18.h),
              ZemyoraDestructiveButton(
                label: 'Leave class',
                onPressed: () async {
                  Navigator.pop(sheetContext);
                  await _agora.leaveAndDispose();
                  if (!mounted) return;
                  Navigator.of(context).pushReplacementNamed(
                    YogaClassCompletedScreen.routeName,
                    arguments: widget.booking,
                  );
                },
              ),
              SizedBox(height: 10.h),
              ZemyoraOutlinedButton(
                label: 'Stay in class',
                onPressed: () => Navigator.pop(sheetContext),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final remoteUid = _agora.primaryRemoteUid;
    final remoteVideo =
        remoteUid != null ? _agora.buildRemoteVideoView(remoteUid) : null;
    final localVideo = !_camOff ? _agora.buildLocalVideoView() : null;

    return Scaffold(
      body: ZemyoraLoadingOverlay(
        isLoading: _isConnecting,
        child: ZemyoraBackground(
          child: SafeArea(
            child: Column(
              children: [
                ZemyoraPageHeader(
                  title: 'Live yoga session',
                  trailing: const ZemyoraStatusPill(
                    label: 'LIVE',
                    backgroundColor: Color(0xFF9E3B3B),
                    textColor: Colors.white,
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20.w, 6.h, 20.w, 20.h),
                    child: Column(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(24.r),
                            child: Container(
                              width: double.infinity,
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Color(0xFF425E4A),
                                    Color(0xFF7B9A82),
                                  ],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                              ),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  if (remoteVideo != null)
                                    remoteVideo
                                  else
                                    Center(
                                      child: Icon(
                                        Icons.self_improvement_rounded,
                                        size: 92.sp,
                                        color:
                                            Colors.white.withValues(alpha: 0.9),
                                      ),
                                    ),
                                  if (localVideo != null)
                                    Positioned(
                                      right: 12.w,
                                      bottom: 12.h,
                                      child: ClipRRect(
                                        borderRadius:
                                            BorderRadius.circular(14.r),
                                        child: Container(
                                          width: 88.w,
                                          height: 118.h,
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                              color: Colors.white,
                                              width: 1.5,
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(14.r),
                                          ),
                                          child: localVideo,
                                        ),
                                      ),
                                    ),
                                  Positioned(
                                    left: 16.w,
                                    bottom: 16.h,
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 12.w,
                                        vertical: 6.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color:
                                            Colors.black.withValues(alpha: 0.45),
                                        borderRadius:
                                            BorderRadius.circular(16.r),
                                      ),
                                      child: Text(
                                        '${widget.booking.yogaClass.instructor} • Instructor',
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 12.h),
                        ZemyoraCard(
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 18.r,
                                backgroundColor: ZemyoraColors.forestGreen,
                                child: const Icon(
                                  Icons.person_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                              SizedBox(width: 10.w),
                              Expanded(
                                child: Text(
                                  widget.booking.participant,
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w700,
                                    color: ZemyoraColors.headingDark,
                                  ),
                                ),
                              ),
                              Text(
                                widget.booking.sessionType,
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: ZemyoraColors.mutedText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 12.h),
                        ZemyoraCard(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _ControlIcon(
                                icon: _micMuted
                                    ? Icons.mic_off_rounded
                                    : Icons.mic_rounded,
                                label: _micMuted ? 'Mic off' : 'Mic on',
                                onTap: _toggleMic,
                              ),
                              _ControlIcon(
                                icon: _camOff
                                    ? Icons.videocam_off_rounded
                                    : Icons.videocam_rounded,
                                label: _camOff ? 'Cam off' : 'Cam on',
                                onTap: _toggleCam,
                              ),
                              _ControlIcon(
                                icon: Icons.cameraswitch_outlined,
                                label: 'Flip',
                                onTap: _agora.switchCamera,
                              ),
                              _ControlIcon(
                                icon: _agora.isSpeakerOn
                                    ? Icons.volume_up_outlined
                                    : Icons.volume_off_outlined,
                                label: 'Speaker',
                                onTap: _agora.toggleSpeaker,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 12.h),
                        ZemyoraDestructiveButton(
                          label: 'Leave class',
                          onPressed: _showLeaveSheet,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ControlIcon extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ControlIcon({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
        child: Column(
          children: [
            Icon(icon, color: ZemyoraColors.headingDark, size: 22.sp),
            SizedBox(height: 4.h),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.sp,
                color: ZemyoraColors.mutedText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
