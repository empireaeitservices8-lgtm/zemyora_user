import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/meditation/model/meditation_models.dart';
import 'package:zemyora/features/meditation/repo/meditation_repo.dart';
import 'package:zemyora/features/meditation/view/meditation_session_completed_screen.dart';
import 'package:zemyora/services/agora_service.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Live Meditation Session Screen in the Meditation feature.
/// Uses APIs: POST /api/v1/yoga/bookings/{id}/join/ + Agora RTC.
class LiveMeditationSessionScreen extends StatefulWidget {
  static const String routeName = '/live-meditation-session';

  final MeditationBookingItem booking;

  const LiveMeditationSessionScreen({
    super.key,
    required this.booking,
  });

  @override
  State<LiveMeditationSessionScreen> createState() =>
      _LiveMeditationSessionScreenState();
}

class _LiveMeditationSessionScreenState
    extends State<LiveMeditationSessionScreen> {
  final MeditationRepo _repo = MeditationRepo();
  final AgoraCallService _agora = AgoraCallService();

  bool _micMuted = true;
  bool _camOff = true;
  bool _isConnecting = true;
  bool _isEnding = false;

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

  /// Joins Agora using the waiting-room `agora` payload (or falls back to POST /join/).
  Future<void> _connectAgora() async {
    try {
      final preset = widget.booking.agoraSession;
      final join = (preset != null && preset.roomId.isNotEmpty)
          ? preset
          : await _repo.joinMeditationBooking(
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

  void _showParticipantsSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFFFAF9F4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (sheetContext) {
        final people = [
          '${widget.booking.session.instructor} (Instructor)',
          '${widget.booking.participant} (You)',
          ..._agora.remoteUids.map((uid) => 'Participant #$uid'),
        ];
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20.w,
            18.h,
            20.w,
            MediaQuery.of(sheetContext).padding.bottom + 20.h,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Participants',
                style: TextStyle(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w800,
                  color: ZemyoraColors.headingDark,
                ),
              ),
              SizedBox(height: 12.h),
              ...people.map(
                (p) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFE9EEDF),
                    child: Icon(
                      Icons.person_rounded,
                      color: ZemyoraColors.forestGreen,
                    ),
                  ),
                  title: Text(
                    p,
                    style: TextStyle(
                      fontSize: 13.5.sp,
                      fontWeight: FontWeight.w600,
                      color: ZemyoraColors.headingDark,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showChatSheet() {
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
            18.h,
            20.w,
            MediaQuery.of(sheetContext).padding.bottom + 20.h,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Class chat',
                style: TextStyle(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w800,
                  color: ZemyoraColors.headingDark,
                ),
              ),
              SizedBox(height: 10.h),
              const ZemyoraCard(
                child: Text(
                  'Welcome everyone! Keep your mic muted and practice at your own pace.',
                  style: TextStyle(color: ZemyoraColors.bodyDark),
                ),
              ),
              SizedBox(height: 12.h),
              TextField(
                style: const TextStyle(color: ZemyoraColors.headingDark),
                decoration: InputDecoration(
                  hintText: 'Type a message...',
                  suffixIcon: const Icon(
                    Icons.send_rounded,
                    color: ZemyoraColors.forestGreen,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Ends the Agora call and notifies POST /api/v1/yoga/bookings/{id}/end/.
  Future<void> _endAndLeaveSession() async {
    if (_isEnding) return;
    setState(() => _isEnding = true);
    await _agora.leaveAndDispose();

    final b = widget.booking;
    final id = b.apiId.isNotEmpty ? b.apiId : b.bookingId;
    Map<String, dynamic> res = const {};
    if (int.tryParse(id) != null) {
      try {
        res = await _repo.endMeditationSession(id);
      } catch (_) {
        // Proceed to completed screen even if end call request fails.
      }
    }

    if (!mounted) return;
    final sessionLen = int.tryParse('${res['session_length_minutes'] ?? ''}');
    final attendanceMin = int.tryParse('${res['attendance_minutes'] ?? ''}');
    final updatedSession = MeditationLiveSessionItem(
      id: (res['session_id'] ?? b.session.id).toString(),
      bookingId: (res['booking_id'] ?? b.session.bookingId).toString(),
      title: (res['title'] ?? b.session.title).toString(),
      instructor: (res['instructor_name'] ?? b.session.instructor).toString(),
      dateLabel: b.session.dateLabel,
      timeLabel: b.session.timeLabel,
      durationLabel:
          sessionLen != null ? '$sessionLen min' : b.session.durationLabel,
      level: b.session.level,
      feeInr: b.session.feeInr,
      description: b.session.description,
      thumbnailUrl: b.session.thumbnailUrl,
    );
    final completedBooking = MeditationBookingItem(
      apiId: b.apiId,
      bookingId: b.bookingId,
      session: updatedSession,
      sessionType: b.sessionType,
      participant: (res['patient_name'] ?? b.participant).toString(),
      patientProfileId: b.patientProfileId,
      status: MeditationBookingStatus.completed,
      amountPaidInr: b.amountPaidInr,
      formattedAmountPaid: b.formattedAmountPaid,
      paymentStatusLabel: b.paymentStatusLabel,
      sessionLengthMinutes: sessionLen,
      attendanceMinutes: attendanceMin,
    );

    Navigator.of(context).pushReplacementNamed(
      MeditationSessionCompletedScreen.routeName,
      arguments: completedBooking,
    );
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
              Text(
                'Leave this class?',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w800,
                  color: ZemyoraColors.headingDark,
                ),
              ),
              SizedBox(height: 16.h),
              ZemyoraDestructiveButton(
                label: 'Leave session',
                onPressed: () {
                  Navigator.pop(sheetContext);
                  _endAndLeaveSession();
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
        isLoading: _isConnecting || _isEnding,
        child: ZemyoraBackground(
          child: SafeArea(
            child: Column(
              children: [
                ZemyoraPageHeader(
                  title: 'Live meditation',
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
                                        Icons.spa_rounded,
                                        size: 90.sp,
                                        color: Colors.white,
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
                                ],
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 12.h),
                        ZemyoraCard(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              IconButton(
                                onPressed: _toggleMic,
                                icon: Icon(
                                  _micMuted
                                      ? Icons.mic_off_rounded
                                      : Icons.mic_rounded,
                                  color: ZemyoraColors.headingDark,
                                ),
                              ),
                              IconButton(
                                onPressed: _toggleCam,
                                icon: Icon(
                                  _camOff
                                      ? Icons.videocam_off_rounded
                                      : Icons.videocam_rounded,
                                  color: ZemyoraColors.headingDark,
                                ),
                              ),
                              IconButton(
                                onPressed: _showChatSheet,
                                icon: const Icon(
                                  Icons.chat_bubble_outline_rounded,
                                  color: ZemyoraColors.headingDark,
                                ),
                              ),
                              IconButton(
                                onPressed: _showParticipantsSheet,
                                icon: const Icon(
                                  Icons.group_outlined,
                                  color: ZemyoraColors.headingDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 12.h),
                        ZemyoraDestructiveButton(
                          label: 'Leave session',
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
