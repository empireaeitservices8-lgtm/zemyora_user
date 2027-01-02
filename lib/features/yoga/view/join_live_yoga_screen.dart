import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/yoga/model/yoga_booking_models.dart';
import 'package:zemyora/features/yoga/repo/yoga_repo.dart';
import 'package:zemyora/features/yoga/view/yoga_waiting_room_screen.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Join Live Yoga Screen in the Yoga feature.
/// Uses APIs: POST /api/v1/yoga/bookings/{id}/join/.
class JoinLiveYogaScreen extends StatefulWidget {
  static const String routeName = '/join-live-yoga';

  final YogaBookingItem booking;

  const JoinLiveYogaScreen({
    super.key,
    required this.booking,
  });

  @override
  State<JoinLiveYogaScreen> createState() => _JoinLiveYogaScreenState();
}

class _JoinLiveYogaScreenState extends State<JoinLiveYogaScreen> {
  final YogaRepo _repo = YogaRepo();
  bool _micOn = false;
  bool _cameraOn = false;
  bool _allowRecording = false;
  bool _isJoining = false;

  /// Joins the live yoga session via POST /api/v1/yoga/bookings/{id}/join/.
  Future<void> _onJoinLiveClass() async {
    if (_isJoining) return;
    final id = widget.booking.apiId.isNotEmpty
        ? widget.booking.apiId
        : widget.booking.bookingId;

    setState(() => _isJoining = true);
    try {
      final join = await _repo.joinYogaBooking(
        bookingId: id,
        recordingConsent: _allowRecording,
      );
      if (!mounted) return;
      final b = widget.booking;
      Navigator.of(context).pushNamed(
        YogaWaitingRoomScreen.routeName,
        arguments: YogaBookingItem(
          apiId: b.apiId,
          bookingId: b.bookingId,
          yogaClass: b.yogaClass,
          sessionType: b.sessionType,
          participant: b.participant,
          patientProfileId: b.patientProfileId,
          status: b.status,
          isReadyToJoin: b.isReadyToJoin,
          hasRecording: b.hasRecording,
          agoraSession: join,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      final msg = ApiHelper.extractError(
        e,
        fallback: 'Unable to join live class.',
      );
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF9E2A2B),
            duration: const Duration(seconds: 1),
            content: Row(
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    msg,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
    } finally {
      if (mounted) setState(() => _isJoining = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ZemyoraLoadingOverlay(
        isLoading: _isJoining,
        child: ZemyoraBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ZemyoraPageHeader(title: 'Join live class'),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                  children: [
                    ZemyoraCard(
                      child: Row(
                        children: [
                          Container(
                            width: 48.w,
                            height: 48.w,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE9EEDF),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Icon(
                              Icons.self_improvement_rounded,
                              color: ZemyoraColors.forestGreen,
                              size: 24.sp,
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.booking.yogaClass.title,
                                  style: TextStyle(
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w700,
                                    color: ZemyoraColors.headingDark,
                                  ),
                                ),
                                Text(
                                  '${widget.booking.yogaClass.dateLabel} • ${widget.booking.yogaClass.timeLabel}',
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
                    ),
                    SizedBox(height: 14.h),
                    const ZemyoraSectionTitle(title: 'Before you join'),
                    SizedBox(height: 10.h),
                    Container(
                      height: 190.h,
                      decoration: BoxDecoration(
                        color: ZemyoraColors.forestGreen,
                        borderRadius: BorderRadius.circular(22.r),
                      ),
                      padding: EdgeInsets.all(16.w),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircleAvatar(
                            radius: 30.r,
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.2),
                            child: Icon(
                              Icons.person_outline_rounded,
                              size: 30.sp,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            widget.booking.participant,
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 12.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _DeviceToggleButton(
                                icon: _micOn
                                    ? Icons.mic_rounded
                                    : Icons.mic_off_rounded,
                                label: _micOn ? 'Mic on' : 'Mic off',
                                onTap: () => setState(() => _micOn = !_micOn),
                              ),
                              SizedBox(width: 14.w),
                              _DeviceToggleButton(
                                icon: _cameraOn
                                    ? Icons.videocam_rounded
                                    : Icons.videocam_off_rounded,
                                label: _cameraOn ? 'Cam on' : 'Cam off',
                                onTap: () =>
                                    setState(() => _cameraOn = !_cameraOn),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 12.h),
                    ZemyoraCard(
                      child: Column(
                        children: [
                          _ChecklistLine(
                            text: 'Find a quiet, spacious mat area',
                          ),
                          SizedBox(height: 8.h),
                          _ChecklistLine(
                            text: 'Check your internet connection',
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 12.h),
                    ZemyoraCard(
                      child: Material(
                        type: MaterialType.transparency,
                        child: CheckboxListTile(
                          value: _allowRecording,
                          onChanged: (v) =>
                              setState(() => _allowRecording = v ?? false),
                          activeColor: ZemyoraColors.forestGreen,
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          title: Text(
                            'Recording preference (optional)',
                            style: TextStyle(
                              fontSize: 13.5.sp,
                              fontWeight: FontWeight.w700,
                              color: ZemyoraColors.headingDark,
                            ),
                          ),
                          subtitle: Text(
                            'I agree to be included in class replay.',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: ZemyoraColors.mutedText,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                child: ZemyoraPrimaryButton(
                  label: _isJoining ? 'Joining...' : 'Join live class',
                  onPressed: _isJoining ? () {} : _onJoinLiveClass,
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

class _DeviceToggleButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _DeviceToggleButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20.r),
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 16.sp),
            SizedBox(width: 6.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChecklistLine extends StatelessWidget {
  final String text;

  const _ChecklistLine({required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.check_circle_outline_rounded,
          size: 18.sp,
          color: ZemyoraColors.forestGreen,
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 13.sp,
              color: ZemyoraColors.bodyDark,
            ),
          ),
        ),
      ],
    );
  }
}
