import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/yoga/model/yoga_booking_models.dart';
import 'package:zemyora/features/yoga/view/my_yoga_classes_screen.dart';
import 'package:zemyora/features/yoga/view/yoga_recording_completed_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Yoga Class Recording Player Screen in the Yoga feature.
class YogaClassRecordingPlayerScreen extends StatefulWidget {
  static const String routeName = '/yoga-class-recording-player';

  final YogaRecordedClassItem recording;

  const YogaClassRecordingPlayerScreen({
    super.key,
    required this.recording,
  });

  @override
  State<YogaClassRecordingPlayerScreen> createState() =>
      _YogaClassRecordingPlayerScreenState();
}

class _YogaClassRecordingPlayerScreenState
    extends State<YogaClassRecordingPlayerScreen> {
  bool _playing = true;
  double _position = 0.35;
  String _speed = '1x';
  bool _captions = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ZemyoraBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ZemyoraPageHeader(title: 'Class recording'),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                  children: [
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: ZemyoraStatusPill(label: 'Recorded class'),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      widget.recording.title,
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w800,
                        color: ZemyoraColors.headingDark,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      '${widget.recording.instructor} • ${widget.recording.durationLabel}',
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        color: ZemyoraColors.mutedText,
                      ),
                    ),
                    SizedBox(height: 14.h),
                    Container(
                      height: 240.h,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22.r),
                        gradient: const LinearGradient(
                          colors: [Color(0xFF425E4A), Color(0xFF7D9C83)],
                        ),
                      ),
                      child: Center(
                        child: Icon(
                          _playing
                              ? Icons.self_improvement_rounded
                              : Icons.pause_circle_outline_rounded,
                          size: 84.sp,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    SizedBox(height: 14.h),
                    ZemyoraCard(
                      child: Column(
                        children: [
                          Slider(
                            value: _position,
                            activeColor: ZemyoraColors.forestGreen,
                            onChanged: (v) {
                              setState(() => _position = v);
                              if (v >= 0.98) {
                                Navigator.of(context).pushReplacementNamed(
                                  YogaRecordingCompletedScreen.routeName,
                                  arguments: widget.recording,
                                );
                              }
                            },
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.replay_10_rounded),
                                onPressed: () => setState(
                                  () => _position = (_position - 0.1).clamp(0, 1),
                                ),
                              ),
                              SizedBox(width: 12.w),
                              FloatingActionButton.small(
                                elevation: 0,
                                backgroundColor: ZemyoraColors.forestGreen,
                                foregroundColor: Colors.white,
                                onPressed: () =>
                                    setState(() => _playing = !_playing),
                                child: Icon(
                                  _playing
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
                                ),
                              ),
                              SizedBox(width: 12.w),
                              IconButton(
                                icon: const Icon(Icons.forward_10_rounded),
                                onPressed: () => setState(
                                  () => _position = (_position + 0.1).clamp(0, 1),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Row(
                      children: [
                        Expanded(
                          child: ZemyoraOutlinedButton(
                            label: 'Speed $_speed',
                            onPressed: () {
                              setState(() {
                                _speed = _speed == '1x'
                                    ? '1.25x'
                                    : (_speed == '1.25x' ? '1.5x' : '1x');
                              });
                            },
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: ZemyoraOutlinedButton(
                            label: _captions ? 'Captions: On' : 'Captions',
                            onPressed: () =>
                                setState(() => _captions = !_captions),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 14.h),
                    ZemyoraPrimaryButton(
                      label: 'Complete practice',
                      onPressed: () {
                        Navigator.of(context).pushReplacementNamed(
                          YogaRecordingCompletedScreen.routeName,
                          arguments: widget.recording,
                        );
                      },
                    ),
                    SizedBox(height: 10.h),
                    ZemyoraOutlinedButton(
                      label: 'Back to my classes',
                      onPressed: () {
                        Navigator.of(context).pushNamedAndRemoveUntil(
                          MyYogaClassesScreen.routeName,
                          (route) => route.isFirst,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
