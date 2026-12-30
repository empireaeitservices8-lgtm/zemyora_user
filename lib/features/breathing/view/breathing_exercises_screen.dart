import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/breathing/model/breathing_model.dart';
import 'package:zemyora/features/breathing/repo/breathing_repo.dart';
import 'package:zemyora/features/breathing/view/breathing_exercise_details_screen.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Breathing Exercises Screen in the Breathing Exercises feature.
/// Uses APIs: GET /api/v1/yoga/videos/?category=BREATHWORK.
class BreathingExercisesScreen extends StatefulWidget {
  static const String routeName = '/breathing-exercises';

  const BreathingExercisesScreen({super.key});

  @override
  State<BreathingExercisesScreen> createState() =>
      _BreathingExercisesScreenState();
}

class _BreathingExercisesScreenState extends State<BreathingExercisesScreen> {
  final BreathingRepo _repo = BreathingRepo();

  List<BreathingExerciseItem> _exercises = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadExercises();
  }

  /// Fetches breathing exercises via GET /api/v1/yoga/videos/?category=BREATHWORK.
  Future<void> _loadExercises() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final list = await _repo.getBreathingExercises();
      if (!mounted) return;
      setState(() => _exercises = list);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = ApiHelper.extractError(
          e,
          fallback: 'Unable to load breathing exercises.',
        );
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final exercises = _exercises;
    final featured = exercises.isNotEmpty ? exercises.first : null;

    return Scaffold(
      body: ZemyoraLoadingOverlay(
        isLoading: _isLoading,
        child: ZemyoraBackground(
          child: SafeArea(
            child: Column(
              children: [
                const ZemyoraPageHeader(title: 'Breathing exercises'),
                Expanded(
                  child: RefreshIndicator(
                    color: ZemyoraColors.forestGreen,
                    onRefresh: _loadExercises,
                    child: ListView(
                      padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                      children: [
                        Text(
                          'Take a moment to breathe.',
                          style: TextStyle(
                            fontSize: 22.sp,
                            fontWeight: FontWeight.w800,
                            color: ZemyoraColors.headingDark,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'Choose a guided pace to relax at your own rhythm.',
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: ZemyoraColors.mutedText,
                          ),
                        ),
                        SizedBox(height: 16.h),
                        if (_errorMessage != null && exercises.isEmpty)
                          ZemyoraCard(
                            child: Column(
                              children: [
                                Text(
                                  _errorMessage!,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    color: ZemyoraColors.headingDark,
                                  ),
                                ),
                                SizedBox(height: 10.h),
                                ZemyoraPrimaryButton(
                                  label: 'Retry',
                                  showArrow: false,
                                  onPressed: _loadExercises,
                                ),
                              ],
                            ),
                          )
                        else if (!_isLoading && exercises.isEmpty)
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 32.h),
                            child: Center(
                              child: Text(
                                'No breathing exercises available right now.',
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  color: ZemyoraColors.mutedText,
                                ),
                              ),
                            ),
                          )
                        else ...[
                          if (featured != null)
                            Container(
                              padding: EdgeInsets.all(18.w),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF3E5F4A),
                                    Color(0xFF53785F),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(22.r),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'MORNING PRACTICE',
                                          style: TextStyle(
                                            fontSize: 10.sp,
                                            letterSpacing: 1.0,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white70,
                                          ),
                                        ),
                                        SizedBox(height: 6.h),
                                        Text(
                                          featured.title,
                                          style: TextStyle(
                                            fontSize: 20.sp,
                                            fontWeight: FontWeight.w800,
                                            color: Colors.white,
                                          ),
                                        ),
                                        SizedBox(height: 4.h),
                                        Text(
                                          '${featured.durationLabel} • ${featured.level}',
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            color: Colors.white70,
                                          ),
                                        ),
                                        SizedBox(height: 14.h),
                                        ElevatedButton(
                                          onPressed: () {
                                            Navigator.of(context).pushNamed(
                                              BreathingExerciseDetailsScreen
                                                  .routeName,
                                              arguments: featured,
                                            );
                                          },
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.white,
                                            foregroundColor:
                                                ZemyoraColors.headingDark,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(20.r),
                                            ),
                                            elevation: 0,
                                          ),
                                          child: Text(
                                            'View exercise',
                                            style: TextStyle(
                                              fontSize: 12.5.sp,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: 12.w),
                                  Container(
                                    width: 72.w,
                                    height: 72.w,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color:
                                          Colors.white.withValues(alpha: 0.14),
                                    ),
                                    child: Icon(
                                      Icons.air_rounded,
                                      size: 34.sp,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          SizedBox(height: 20.h),
                          const ZemyoraSectionTitle(title: 'Explore exercises'),
                          SizedBox(height: 10.h),
                          ...exercises.map(
                            (item) => Padding(
                              padding: EdgeInsets.only(bottom: 10.h),
                              child: ZemyoraCard(
                                onTap: () {
                                  Navigator.of(context).pushNamed(
                                    BreathingExerciseDetailsScreen.routeName,
                                    arguments: item,
                                  );
                                },
                                child: Row(
                                  children: [
                                    Container(
                                      width: 46.w,
                                      height: 46.w,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE9EEDF),
                                        borderRadius:
                                            BorderRadius.circular(14.r),
                                      ),
                                      child: Icon(
                                        Icons.air_rounded,
                                        color: ZemyoraColors.forestGreen,
                                        size: 22.sp,
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.title,
                                            style: TextStyle(
                                              fontSize: 14.5.sp,
                                              fontWeight: FontWeight.w700,
                                              color: ZemyoraColors.headingDark,
                                            ),
                                          ),
                                          SizedBox(height: 2.h),
                                          Text(
                                            item.subtitle,
                                            style: TextStyle(
                                              fontSize: 12.sp,
                                              color: ZemyoraColors.mutedText,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      Icons.chevron_right_rounded,
                                      color: ZemyoraColors.mutedText,
                                      size: 22.sp,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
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
