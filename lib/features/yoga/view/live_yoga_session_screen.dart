import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/yoga/model/yoga_booking_models.dart';
import 'package:zemyora/features/yoga/view/yoga_class_completed_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Live Yoga Session Screen in the Yoga feature.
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
  bool _micMuted = true;
  bool _camOff = true;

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
                onPressed: () {
                  Navigator.pop(sheetContext);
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
    return Scaffold(
      body: ZemyoraBackground(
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
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24.r),
                            gradient: const LinearGradient(
                              colors: [Color(0xFF425E4A), Color(0xFF7B9A82)],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                          padding: EdgeInsets.all(16.w),
                          child: Stack(
                            children: [
                              Center(
                                child: Icon(
                                  Icons.self_improvement_rounded,
                                  size: 92.sp,
                                  color: Colors.white.withValues(alpha: 0.9),
                                ),
                              ),
                              Positioned(
                                left: 0,
                                bottom: 0,
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12.w,
                                    vertical: 6.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.45),
                                    borderRadius: BorderRadius.circular(16.r),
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
                              onTap: () =>
                                  setState(() => _micMuted = !_micMuted),
                            ),
                            _ControlIcon(
                              icon: _camOff
                                  ? Icons.videocam_off_rounded
                                  : Icons.videocam_rounded,
                              label: _camOff ? 'Cam off' : 'Cam on',
                              onTap: () => setState(() => _camOff = !_camOff),
                            ),
                            _ControlIcon(
                              icon: Icons.chat_bubble_outline_rounded,
                              label: 'Chat',
                              onTap: () {},
                            ),
                            _ControlIcon(
                              icon: Icons.group_outlined,
                              label: 'People',
                              onTap: () {},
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
