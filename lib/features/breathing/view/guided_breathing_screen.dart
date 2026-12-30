import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/breathing/model/breathing_model.dart';
import 'package:zemyora/features/breathing/repo/breathing_repo.dart';
import 'package:zemyora/features/breathing/view/breathing_exercise_completed_screen.dart';
import 'package:zemyora/features/wellness/repo/wellness_repo.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Guided Breathing Screen in the Breathing Exercises feature.
/// Uses APIs: POST /api/v1/yoga/videos/{id}/progress/, POST /api/v1/wellness/daily-routine/{id}/complete/.
class GuidedBreathingScreen extends StatefulWidget {
  static const String routeName = '/guided-breathing';

  final BreathingExerciseItem exercise;

  const GuidedBreathingScreen({
    super.key,
    required this.exercise,
  });

  @override
  State<GuidedBreathingScreen> createState() => _GuidedBreathingScreenState();
}

class _GuidedBreathingScreenState extends State<GuidedBreathingScreen> {
  final BreathingRepo _breathingRepo = BreathingRepo();
  final WellnessRepo _wellnessRepo = WellnessRepo();
  Timer? _timer;
  late int _remainingSeconds;
  bool _isPaused = false;
  bool _isCompleting = false;
  int _phaseTick = 0;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.exercise.durationSeconds;
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _isPaused) return;
      if (_remainingSeconds > 0) {
        setState(() {
          _remainingSeconds--;
          _phaseTick++;
        });
      } else {
        _timer?.cancel();
        _completeAndFinish();
      }
    });
  }

  /// Marks the breathing exercise completed via POST /api/v1/yoga/videos/{id}/progress/
  /// (and syncs daily routine completion when opened from Wellness Daily Practice).
  Future<void> _completeAndFinish() async {
    if (_isCompleting) return;
    _timer?.cancel();
    setState(() => _isCompleting = true);

    try {
      if (int.tryParse(widget.exercise.id) != null) {
        await _breathingRepo.completeBreathingExercise(
          videoId: widget.exercise.id,
          watchedSeconds: widget.exercise.durationSeconds,
          completed: true,
        );
      }

      if (widget.exercise.routineTaskId != null) {
        await _wellnessRepo.toggleDailyRoutineTask(
          taskId: widget.exercise.routineTaskId!,
          isCompleted: true,
        );
      } else if (int.tryParse(widget.exercise.id) == null) {
        final routine = await _wellnessRepo.getDailyRoutine();
        final titleLower = widget.exercise.title.trim().toLowerCase();
        int? taskId;
        for (final t in routine.tasks) {
          if (t.title.trim().toLowerCase() == titleLower ||
              t.title.trim().toLowerCase().contains('breath')) {
            taskId = t.id;
            break;
          }
        }
        taskId ??= routine.tasks
            .where((t) => t.category.toUpperCase() == 'YOGA')
            .map((t) => t.id)
            .firstOrNull;
        if (taskId != null) {
          await _wellnessRepo.toggleDailyRoutineTask(
            taskId: taskId,
            isCompleted: true,
          );
        }
      }
    } catch (_) {
      // Proceed to completion screen even if sync fails.
    } finally {
      if (mounted) {
        setState(() => _isCompleting = false);
        Navigator.of(context).pushReplacementNamed(
          BreathingExerciseCompletedScreen.routeName,
          arguments: widget.exercise,
        );
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatSeconds(int total) {
    final m = (total ~/ 60).toString().padLeft(2, '0');
    final s = (total % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _showEndDialog() {
    setState(() => _isPaused = true);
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
                icon: Icons.air_rounded,
                size: 64,
              ),
              SizedBox(height: 12.h),
              Text(
                'End this exercise?',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w800,
                  color: ZemyoraColors.headingDark,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                'You can start again whenever you like.',
                style: TextStyle(
                  fontSize: 13.sp,
                  color: ZemyoraColors.mutedText,
                ),
              ),
              SizedBox(height: 18.h),
              ZemyoraDestructiveButton(
                label: 'End exercise',
                onPressed: () {
                  Navigator.pop(sheetContext);
                  _completeAndFinish();
                },
              ),
              SizedBox(height: 10.h),
              ZemyoraOutlinedButton(
                label: 'Keep practising',
                onPressed: () {
                  Navigator.pop(sheetContext);
                  setState(() => _isPaused = false);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isInhale = (_phaseTick ~/ 4) % 2 == 0;
    final count = 4 - (_phaseTick % 4);
    final phaseLabel = _isPaused
        ? 'Paused'
        : (isInhale ? 'Breathe in' : 'Breathe out');

    return Scaffold(
      body: ZemyoraLoadingOverlay(
        isLoading: _isCompleting,
        child: ZemyoraBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ZemyoraPageHeader(title: 'Guided breathing'),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Column(
                    children: [
                      SizedBox(height: 10.h),
                      Text(
                        widget.exercise.title,
                        style: TextStyle(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.w800,
                          color: ZemyoraColors.headingDark,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        'Follow a comfortable rhythm',
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: ZemyoraColors.mutedText,
                        ),
                      ),
                      SizedBox(height: 14.h),
                      ZemyoraStatusPill(
                        label: _isPaused
                            ? 'Paused'
                            : (isInhale
                                ? 'Breathe in at your own pace'
                                : 'Breathe out gently'),
                      ),
                      const Spacer(),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 600),
                        width: isInhale && !_isPaused ? 210.w : 175.w,
                        height: isInhale && !_isPaused ? 210.w : 175.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFD5E1C8).withValues(alpha: 0.65),
                        ),
                        alignment: Alignment.center,
                        child: Container(
                          width: 140.w,
                          height: 140.w,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFFF6F8EE),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                phaseLabel,
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w700,
                                  color: ZemyoraColors.forestGreen,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                _isPaused ? '—' : '$count',
                                style: TextStyle(
                                  fontSize: 34.sp,
                                  fontWeight: FontWeight.w800,
                                  color: ZemyoraColors.headingDark,
                                ),
                              ),
                              if (!_isPaused)
                                Text(
                                  'seconds',
                                  style: TextStyle(
                                    fontSize: 11.sp,
                                    color: ZemyoraColors.mutedText,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'Session remaining',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: ZemyoraColors.mutedText,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        _formatSeconds(_remainingSeconds),
                        style: TextStyle(
                          fontSize: 24.sp,
                          fontWeight: FontWeight.w800,
                          color: ZemyoraColors.headingDark,
                        ),
                      ),
                      SizedBox(height: 10.h),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8.r),
                        child: LinearProgressIndicator(
                          value: 1 -
                              (_remainingSeconds /
                                  widget.exercise.durationSeconds),
                          minHeight: 6.h,
                          backgroundColor: const Color(0xFFE3E8DC),
                          color: ZemyoraColors.forestGreen,
                        ),
                      ),
                      SizedBox(height: 22.h),
                      ZemyoraPrimaryButton(
                        label: _isPaused ? 'Resume exercise' : 'Pause exercise',
                        showArrow: _isPaused,
                        onPressed: () {
                          setState(() => _isPaused = !_isPaused);
                        },
                      ),
                      SizedBox(height: 10.h),
                      ZemyoraOutlinedButton(
                        label: 'End exercise',
                        onPressed: _showEndDialog,
                      ),
                      SizedBox(height: 20.h),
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
