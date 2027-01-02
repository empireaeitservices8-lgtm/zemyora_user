import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/meditation/model/meditation_models.dart';
import 'package:zemyora/features/meditation/repo/meditation_repo.dart';
import 'package:zemyora/features/meditation/view/meditation_waiting_room_screen.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Join Live Meditation Screen in the Meditation feature.
/// Uses APIs: POST /api/v1/yoga/bookings/{id}/join/.
class JoinLiveMeditationScreen extends StatefulWidget {
  static const String routeName = '/join-live-meditation';

  final MeditationBookingItem booking;

  const JoinLiveMeditationScreen({
    super.key,
    required this.booking,
  });

  @override
  State<JoinLiveMeditationScreen> createState() =>
      _JoinLiveMeditationScreenState();
}

class _JoinLiveMeditationScreenState extends State<JoinLiveMeditationScreen> {
  final MeditationRepo _repo = MeditationRepo();

  bool _micOn = false;
  bool _cameraOn = false;
  bool _allowRecording = true;
  bool _isJoining = false;

  /// Joins the live meditation room via POST /api/v1/yoga/bookings/{id}/join/.
  Future<void> _handleJoin() async {
    if (_isJoining) return;
    final id = widget.booking.apiId.isNotEmpty
        ? widget.booking.apiId
        : widget.booking.bookingId;

    setState(() => _isJoining = true);
    try {
      final join = await _repo.joinMeditationBooking(
        bookingId: id,
        recordingConsent: _allowRecording,
      );
      if (!mounted) return;
      final b = widget.booking;
      Navigator.of(context).pushNamed(
        MeditationWaitingRoomScreen.routeName,
        arguments: MeditationBookingItem(
          apiId: b.apiId,
          bookingId: b.bookingId,
          session: b.session,
          sessionType: b.sessionType,
          participant: b.participant,
          patientProfileId: b.patientProfileId,
          status: b.status,
          amountPaidInr: b.amountPaidInr,
          formattedAmountPaid: b.formattedAmountPaid,
          paymentStatusLabel: b.paymentStatusLabel,
          agoraSession: join,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      final msg = ApiHelper.extractError(
        e,
        fallback: 'Unable to join live meditation session.',
      );
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF9E2A2B),
            duration: const Duration(seconds: 1),
            content: Text(
              msg,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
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
                const ZemyoraPageHeader(title: 'Join live meditation'),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                    children: [
                      ZemyoraCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.booking.session.title,
                              style: TextStyle(
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w700,
                                color: ZemyoraColors.headingDark,
                              ),
                            ),
                            Text(
                              '${widget.booking.session.dateLabel} • ${widget.booking.session.timeLabel}',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: ZemyoraColors.mutedText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 14.h),
                      const ZemyoraSectionTitle(title: 'Before you join'),
                      SizedBox(height: 10.h),
                      Container(
                        height: 185.h,
                        decoration: BoxDecoration(
                          color: ZemyoraColors.forestGreen,
                          borderRadius: BorderRadius.circular(22.r),
                        ),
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
                                ActionChip(
                                  avatar: Icon(
                                    _micOn
                                        ? Icons.mic_rounded
                                        : Icons.mic_off_rounded,
                                    size: 16,
                                  ),
                                  label: Text(_micOn ? 'Mic on' : 'Mic off'),
                                  onPressed: () =>
                                      setState(() => _micOn = !_micOn),
                                ),
                                SizedBox(width: 10.w),
                                ActionChip(
                                  avatar: Icon(
                                    _cameraOn
                                        ? Icons.videocam_rounded
                                        : Icons.videocam_off_rounded,
                                    size: 16,
                                  ),
                                  label:
                                      Text(_cameraOn ? 'Cam on' : 'Cam off'),
                                  onPressed: () =>
                                      setState(() => _cameraOn = !_cameraOn),
                                ),
                              ],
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
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                  child: ZemyoraPrimaryButton(
                    label: 'Join live session',
                    onPressed: _isJoining ? null : _handleJoin,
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
