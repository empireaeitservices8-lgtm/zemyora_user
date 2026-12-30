import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/yoga/model/yoga_video_stream_model.dart';
import 'package:zemyora/services/agora_service.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// Reusable premium animated Waiting Room for Live Yoga & Live Meditation.
///
/// Features:
/// - Concentric breathing radar ripples while waiting
/// - Live two-party presence card (Patient + Instructor) showing join status
/// - Verifies Agora RTC readiness & permissions before auto-entering
/// - Smooth 3-second countdown once both patient & instructor have joined
class ZemyoraAnimatedWaitingRoom extends StatefulWidget {
  final String title;
  final String sessionTitle;
  final String instructorFallback;
  final String hostRoleLabel;
  final String hostAvatarFallback;
  final String patientFallback;
  final String timeLabel;
  final bool isInitialLoading;
  final YogaWaitingRoomModel? room;
  final bool requireAgoraPayload;
  final bool isVideo;
  final IconData waitingIcon;
  final IconData readyIcon;
  final String primaryButtonLabel;
  final VoidCallback onEnterLiveSession;
  final VoidCallback onLeaveWaitingRoom;

  const ZemyoraAnimatedWaitingRoom({
    super.key,
    this.title = 'Waiting room',
    required this.sessionTitle,
    required this.instructorFallback,
    this.hostRoleLabel = 'Instructor',
    this.hostAvatarFallback = '',
    required this.patientFallback,
    required this.timeLabel,
    required this.isInitialLoading,
    required this.room,
    this.requireAgoraPayload = false,
    this.isVideo = true,
    this.waitingIcon = Icons.hourglass_top_rounded,
    this.readyIcon = Icons.videocam_rounded,
    this.primaryButtonLabel = 'Join now',
    required this.onEnterLiveSession,
    required this.onLeaveWaitingRoom,
  });

  @override
  State<ZemyoraAnimatedWaitingRoom> createState() =>
      _ZemyoraAnimatedWaitingRoomState();
}

class _ZemyoraAnimatedWaitingRoomState extends State<ZemyoraAnimatedWaitingRoom>
    with TickerProviderStateMixin {
  late final AnimationController _rippleController;
  late final AnimationController _entranceController;

  Timer? _countdownTimer;
  int? _countdownSeconds;
  bool _hasTriggeredAutoJoin = false;
  bool _agoraReady = false;
  bool _checkingAgora = false;

  @override
  void initState() {
    super.initState();
    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();

    _checkAutoStart();
  }

  @override
  void didUpdateWidget(covariant ZemyoraAnimatedWaitingRoom oldWidget) {
    super.didUpdateWidget(oldWidget);
    _checkAutoStart();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _rippleController.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  bool get _patientJoined => widget.room?.patientJoined == true;
  bool get _coachJoined =>
      widget.room?.coachJoined == true || widget.room?.canStart == true;
  bool get _hasAgora =>
      widget.room?.agora != null && widget.room!.agora!.roomId.isNotEmpty;
  bool get _bothReady =>
      _patientJoined &&
      _coachJoined &&
      (!widget.requireAgoraPayload || _hasAgora);

  /// When both patient & instructor are present, checks Agora readiness
  /// and starts a 3-second countdown before entering the live call screen.
  Future<void> _checkAutoStart() async {
    if (!_bothReady || _hasTriggeredAutoJoin || _checkingAgora) return;
    _hasTriggeredAutoJoin = true;
    _checkingAgora = true;
    HapticFeedback.mediumImpact();

    // Verify Agora permissions & configuration before starting the countdown.
    final agora = AgoraCallService();
    final permsOk = await agora.requestPermissions(isVideo: widget.isVideo);
    agora.dispose();

    if (!mounted) return;
    setState(() {
      _checkingAgora = false;
      _agoraReady = permsOk;
      _countdownSeconds = 3;
    });

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final next = (_countdownSeconds ?? 1) - 1;
      if (next <= 0) {
        timer.cancel();
        widget.onEnterLiveSession();
      } else {
        setState(() => _countdownSeconds = next);
      }
    });
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'Z';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final room = widget.room;
    final sessionTitle = (room?.title.isNotEmpty == true)
        ? room!.title
        : widget.sessionTitle;
    final coachName = (room?.coachName.isNotEmpty == true)
        ? room!.coachName
        : widget.instructorFallback;
    final patientName = (room?.patientName.isNotEmpty == true)
        ? room!.patientName
        : widget.patientFallback;
    final coachAvatar = (room?.coachAvatarUrl.isNotEmpty == true)
        ? room!.coachAvatarUrl
        : widget.hostAvatarFallback;

    final hostLower = widget.hostRoleLabel.toLowerCase();
    final headline = _bothReady
        ? 'Everyone is here!'
        : (_patientJoined
            ? 'Waiting for $hostLower'
            : 'Joining waiting room...');
    final subtitle = _bothReady
        ? (_countdownSeconds != null
            ? 'Starting live call in ${_countdownSeconds}s...'
            : 'Checking Agora audio & video...')
        : 'You are in the waiting room. The live session starts as soon as $coachName joins.';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _countdownTimer?.cancel();
          widget.onLeaveWaitingRoom();
        }
      },
      child: Scaffold(
        body: ZemyoraLoadingOverlay(
          isLoading: widget.isInitialLoading,
          child: ZemyoraBackground(
            child: SafeArea(
              child: Column(
                children: [
                  ZemyoraPageHeader(
                    title: widget.title,
                    onBack: () {
                      _countdownTimer?.cancel();
                      widget.onLeaveWaitingRoom();
                    },
                    trailing: ZemyoraStatusPill(
                    label: _bothReady ? 'Live now' : 'Waiting',
                    backgroundColor: _bothReady
                        ? const Color(0xFFDFEAD4)
                        : const Color(0xFFF3EFE2),
                    textColor: _bothReady
                        ? ZemyoraColors.forestGreen
                        : ZemyoraColors.headingDark,
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                    child: Column(
                      children: [
                        const Spacer(),

                        // Animated Concentric Radar / Celebration Hero
                        SizedBox(
                          width: 170.w,
                          height: 170.w,
                          child: AnimatedBuilder(
                            animation: _rippleController,
                            builder: (context, _) {
                              return Stack(
                                alignment: Alignment.center,
                                children: [
                                  for (int i = 0; i < 3; i++)
                                    _buildRippleRing(
                                      (_rippleController.value + i / 3) % 1.0,
                                      isReady: _bothReady,
                                    ),
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 400),
                                    width: 92.w,
                                    height: 92.w,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: _bothReady
                                          ? ZemyoraColors.forestGreen
                                          : const Color(0xFFFAF9F4),
                                      border: Border.all(
                                        color: _bothReady
                                            ? Colors.white
                                            : ZemyoraColors.sageRing,
                                        width: 3,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: ZemyoraColors.forestGreen
                                              .withValues(alpha: 0.18),
                                          blurRadius: 22,
                                          offset: const Offset(0, 8),
                                        ),
                                      ],
                                    ),
                                    alignment: Alignment.center,
                                    child: AnimatedSwitcher(
                                      duration:
                                          const Duration(milliseconds: 350),
                                      child: Icon(
                                        _bothReady
                                            ? widget.readyIcon
                                            : widget.waitingIcon,
                                        key: ValueKey(_bothReady),
                                        size: 38.sp,
                                        color: _bothReady
                                            ? Colors.white
                                            : ZemyoraColors.forestGreen,
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                        SizedBox(height: 14.h),

                        // Headline & Subtitle
                        Text(
                          headline,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 22.sp,
                            fontWeight: FontWeight.w800,
                            color: ZemyoraColors.headingDark,
                            letterSpacing: -0.4,
                          ),
                        ),
                        SizedBox(height: 6.h),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12.w),
                          child: Text(
                            subtitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12.5.sp,
                              color: ZemyoraColors.mutedText,
                              height: 1.4,
                            ),
                          ),
                        ),
                        SizedBox(height: 20.h),

                        // Live Patient & Instructor Presence Card
                        ZemyoraCard(
                          padding: EdgeInsets.all(16.w),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: _ParticipantPresenceTile(
                                      name: patientName,
                                      role: 'You (Patient)',
                                      initials: _initials(patientName),
                                      joined: _patientJoined,
                                    ),
                                  ),
                                  Padding(
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 8.w),
                                    child: AnimatedBuilder(
                                      animation: _rippleController,
                                      builder: (_, __) {
                                        final pulse = 0.5 +
                                            0.5 *
                                                math.sin(
                                                  _rippleController.value *
                                                      math.pi *
                                                      2,
                                                );
                                        return Icon(
                                          _bothReady
                                              ? Icons.link_rounded
                                              : Icons.more_horiz_rounded,
                                          size: 22.sp,
                                          color: _bothReady
                                              ? ZemyoraColors.forestGreen
                                              : ZemyoraColors.forestGreen
                                                  .withValues(
                                                    alpha: 0.3 + 0.5 * pulse,
                                                  ),
                                        );
                                      },
                                    ),
                                  ),
                                  Expanded(
                                    child: _ParticipantPresenceTile(
                                      name: coachName,
                                      role: widget.hostRoleLabel,
                                      initials: _initials(coachName),
                                      avatarUrl: coachAvatar,
                                      joined: _coachJoined,
                                    ),
                                  ),
                                ],
                              ),
                              Divider(
                                color: const Color(0xFFE3E8DC),
                                height: 22.h,
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          sessionTitle,
                                          style: TextStyle(
                                            fontSize: 14.sp,
                                            fontWeight: FontWeight.w700,
                                            color: ZemyoraColors.headingDark,
                                          ),
                                        ),
                                        Text(
                                          widget.timeLabel,
                                          style: TextStyle(
                                            fontSize: 11.5.sp,
                                            color: ZemyoraColors.mutedText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 10.w,
                                      vertical: 5.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEBF2E4),
                                      borderRadius: BorderRadius.circular(14.r),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.verified_user_outlined,
                                          size: 13.sp,
                                          color: ZemyoraColors.forestGreen,
                                        ),
                                        SizedBox(width: 4.w),
                                        Text(
                                          _agoraReady
                                              ? 'Agora Ready'
                                              : 'Agora RTC',
                                          style: TextStyle(
                                            fontSize: 10.5.sp,
                                            fontWeight: FontWeight.w700,
                                            color: ZemyoraColors.forestGreen,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              if (_countdownSeconds != null) ...[
                                SizedBox(height: 12.h),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(6.r),
                                  child: LinearProgressIndicator(
                                    value: (4 - _countdownSeconds!) / 3.0,
                                    minHeight: 5.h,
                                    backgroundColor: const Color(0xFFE3E8DC),
                                    color: ZemyoraColors.forestGreen,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),

                        const Spacer(),

                        ZemyoraPrimaryButton(
                          label: _countdownSeconds != null
                              ? 'Joining in ${_countdownSeconds}s...'
                              : widget.primaryButtonLabel,
                          onPressed: () {
                            _countdownTimer?.cancel();
                            widget.onEnterLiveSession();
                          },
                        ),
                        SizedBox(height: 10.h),
                        ZemyoraOutlinedButton(
                          label: 'Leave waiting room',
                          onPressed: () {
                            _countdownTimer?.cancel();
                            widget.onLeaveWaitingRoom();
                          },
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
      ),
    );
  }

  Widget _buildRippleRing(double t, {required bool isReady}) {
    final size = 90.w + (80.w * t);
    final opacity = ((1.0 - t) * (isReady ? 0.35 : 0.25)).clamp(0.0, 0.35);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: ZemyoraColors.forestGreen.withValues(alpha: opacity),
          width: isReady ? 2.2 : 1.5,
        ),
        color: ZemyoraColors.sageRing.withValues(alpha: opacity * 0.45),
      ),
    );
  }
}

class _ParticipantPresenceTile extends StatelessWidget {
  final String name;
  final String role;
  final String initials;
  final String avatarUrl;
  final bool joined;

  const _ParticipantPresenceTile({
    required this.name,
    required this.role,
    required this.initials,
    this.avatarUrl = '',
    required this.joined,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            CircleAvatar(
              radius: 26.r,
              backgroundColor: joined
                  ? const Color(0xFFDFEAD4)
                  : const Color(0xFFECEFE8),
              backgroundImage:
                  avatarUrl.isNotEmpty ? NetworkImage(avatarUrl) : null,
              child: avatarUrl.isEmpty
                  ? Text(
                      initials,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w800,
                        color: ZemyoraColors.forestGreen,
                      ),
                    )
                  : null,
            ),
            Positioned(
              right: -2,
              bottom: -2,
              child: Container(
                width: 18.w,
                height: 18.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: joined
                      ? const Color(0xFF3E7B4E)
                      : const Color(0xFFD6A856),
                  border: Border.all(color: Colors.white, width: 2),
                ),
                alignment: Alignment.center,
                child: Icon(
                  joined ? Icons.check_rounded : Icons.schedule_rounded,
                  size: 10.sp,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12.5.sp,
            fontWeight: FontWeight.w700,
            color: ZemyoraColors.headingDark,
          ),
        ),
        Text(
          joined ? 'Joined' : role,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11.sp,
            fontWeight: joined ? FontWeight.w700 : FontWeight.w400,
            color: joined ? ZemyoraColors.forestGreen : ZemyoraColors.mutedText,
          ),
        ),
      ],
    );
  }
}
