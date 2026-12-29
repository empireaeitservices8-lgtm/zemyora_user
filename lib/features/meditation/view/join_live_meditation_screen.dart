import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/meditation/model/meditation_models.dart';
import 'package:zemyora/features/meditation/view/meditation_waiting_room_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Join Live Meditation Screen in the Meditation feature.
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
  bool _micOn = false;
  bool _cameraOn = false;
  bool _allowRecording = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ZemyoraBackground(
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
                                label: Text(_cameraOn ? 'Cam on' : 'Cam off'),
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
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                child: ZemyoraPrimaryButton(
                  label: 'Join live session',
                  onPressed: () {
                    Navigator.of(context).pushNamed(
                      MeditationWaitingRoomScreen.routeName,
                      arguments: widget.booking,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
