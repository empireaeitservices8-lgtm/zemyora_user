import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/meditation/model/meditation_models.dart';
import 'package:zemyora/features/meditation/view/meditation_session_completed_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Live Meditation Session Screen in the Meditation feature.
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
  bool _micMuted = true;
  bool _camOff = true;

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
          'Participant 3',
          'Participant 4',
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
                ),
              ),
              SizedBox(height: 12.h),
              TextField(
                decoration: InputDecoration(
                  hintText: 'Type a message...',
                  suffixIcon: const Icon(Icons.send_rounded),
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
                  Navigator.of(context).pushReplacementNamed(
                    MeditationSessionCompletedScreen.routeName,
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
    return Scaffold(
      body: ZemyoraBackground(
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
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24.r),
                            gradient: const LinearGradient(
                              colors: [Color(0xFF425E4A), Color(0xFF7B9A82)],
                            ),
                          ),
                          child: Center(
                            child: Icon(
                              Icons.spa_rounded,
                              size: 90.sp,
                              color: Colors.white,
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
                              onPressed: () =>
                                  setState(() => _micMuted = !_micMuted),
                              icon: Icon(
                                _micMuted
                                    ? Icons.mic_off_rounded
                                    : Icons.mic_rounded,
                              ),
                            ),
                            IconButton(
                              onPressed: () =>
                                  setState(() => _camOff = !_camOff),
                              icon: Icon(
                                _camOff
                                    ? Icons.videocam_off_rounded
                                    : Icons.videocam_rounded,
                              ),
                            ),
                            IconButton(
                              onPressed: _showChatSheet,
                              icon:
                                  const Icon(Icons.chat_bubble_outline_rounded),
                            ),
                            IconButton(
                              onPressed: _showParticipantsSheet,
                              icon: const Icon(Icons.group_outlined),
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
    );
  }
}
