import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/breathing/model/breathing_model.dart';
import 'package:zemyora/features/breathing/repo/breathing_repo.dart';
import 'package:zemyora/features/breathing/view/guided_breathing_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Breathing Exercise Details Screen in the Breathing Exercises feature.
/// Uses APIs: GET /api/v1/yoga/videos/{id}/.
class BreathingExerciseDetailsScreen extends StatefulWidget {
  static const String routeName = '/breathing-exercise-details';

  final BreathingExerciseItem exercise;

  const BreathingExerciseDetailsScreen({
    super.key,
    required this.exercise,
  });

  @override
  State<BreathingExerciseDetailsScreen> createState() =>
      _BreathingExerciseDetailsScreenState();
}

class _BreathingExerciseDetailsScreenState
    extends State<BreathingExerciseDetailsScreen> {
  final BreathingRepo _repo = BreathingRepo();
  late BreathingExerciseItem _exercise;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _exercise = widget.exercise;
    _loadDetail();
  }

  /// Fetches full breathing exercise details via GET /api/v1/yoga/videos/{id}/.
  Future<void> _loadDetail() async {
    if (int.tryParse(_exercise.id) == null) return;
    setState(() => _isLoading = true);
    try {
      final fresh = await _repo.getBreathingExerciseDetail(_exercise.id);
      if (!mounted) return;
      setState(() => _exercise = fresh);
    } catch (_) {
      // Keep passed exercise data if refresh fails.
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final exercise = _exercise;

    return Scaffold(
      body: ZemyoraLoadingOverlay(
        isLoading: _isLoading,
        child: ZemyoraBackground(
          child: SafeArea(
            child: Column(
              children: [
                const ZemyoraPageHeader(title: 'Exercise details'),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                    children: [
                      ZemyoraCard(
                        padding: EdgeInsets.symmetric(
                          horizontal: 18.w,
                          vertical: 24.h,
                        ),
                        child: Column(
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: ZemyoraStatusPill(label: exercise.level),
                            ),
                            SizedBox(height: 12.h),
                            const ZemyoraSuccessIconBadge(
                              icon: Icons.air_rounded,
                              size: 96,
                            ),
                            SizedBox(height: 12.h),
                          ],
                        ),
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        exercise.title,
                        style: TextStyle(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.w800,
                          color: ZemyoraColors.headingDark,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        exercise.subtitle,
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: ZemyoraColors.mutedText,
                        ),
                      ),
                      if (exercise.description.isNotEmpty) ...[
                        SizedBox(height: 12.h),
                        Text(
                          exercise.description,
                          style: TextStyle(
                            fontSize: 13.sp,
                            height: 1.45,
                            color: ZemyoraColors.bodyDark,
                          ),
                        ),
                      ],
                      SizedBox(height: 16.h),
                      const ZemyoraSectionTitle(title: 'How it works'),
                      SizedBox(height: 8.h),
                      ZemyoraCard(
                        child: Column(
                          children: [
                            const _StepRow(
                              icon: Icons.arrow_upward_rounded,
                              title: 'Breathe in gently',
                              subtitle:
                                  'Follow the expanding circle for 4 seconds.',
                            ),
                            Divider(
                              color: const Color(0xFFE3E8DC),
                              height: 20.h,
                            ),
                            const _StepRow(
                              icon: Icons.arrow_downward_rounded,
                              title: 'Breathe out comfortably',
                              subtitle:
                                  'Release slowly as the circle contracts.',
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 14.h),
                      const ZemyoraCard(
                        child: _StepRow(
                          icon: Icons.spa_outlined,
                          title: 'Before you begin',
                          subtitle:
                              'Sit comfortably, keep your shoulders relaxed, and stop if you feel lightheaded.',
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                  child: ZemyoraPrimaryButton(
                    label: 'Start exercise',
                    onPressed: () {
                      Navigator.of(context).pushNamed(
                        GuidedBreathingScreen.routeName,
                        arguments: exercise,
                      );
                    },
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

class _StepRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _StepRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34.w,
          height: 34.w,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFFE9EEDF),
          ),
          child: Icon(
            icon,
            size: 18.sp,
            color: ZemyoraColors.forestGreen,
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 13.5.sp,
                  fontWeight: FontWeight.w700,
                  color: ZemyoraColors.headingDark,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: ZemyoraColors.mutedText,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
