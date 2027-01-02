import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/wellness/model/daily_practice_model.dart';
import 'package:zemyora/features/wellness/repo/wellness_repo.dart';
import 'package:zemyora/features/wellness/view/daily_practice_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Programme Progress Screen in the Wellness & Prakriti feature.
/// Uses APIs: GET /api/v1/wellness/daily-practice/.
class ProgrammeProgressScreen extends StatefulWidget {
  static const String routeName = '/programme-progress';

  const ProgrammeProgressScreen({super.key});

  @override
  State<ProgrammeProgressScreen> createState() =>
      _ProgrammeProgressScreenState();
}

class _ProgrammeProgressScreenState extends State<ProgrammeProgressScreen> {
  final WellnessRepo _repo = WellnessRepo();
  DailyPracticeResponseModel? _data;
  bool _isLoading = false;
  bool _didInitArgs = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didInitArgs) {
      _didInitArgs = true;
      final arg = ModalRoute.of(context)?.settings.arguments;
      if (arg is DailyPracticeResponseModel) {
        _data = arg;
      }
      _loadProgress();
    }
  }

  /// Loads programme progress summary from GET /api/v1/wellness/daily-practice/.
  Future<void> _loadProgress() async {
    setState(() => _isLoading = true);
    try {
      final fetched = await _repo.getDailyPractice();
      if (!mounted) return;
      setState(() => _data = fetched);
    } catch (_) {
      // Keep any existing data on error.
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = _data?.progress ?? const ProgrammeProgressSummary();
    final days = _data?.days ?? const <DailyPracticeDaySummary>[];
    final progressValue = (progress.progressPercent / 100.0).clamp(0.0, 1.0);
    final inProgressDay = days.where((d) => d.isInProgress).isNotEmpty
        ? days.firstWhere((d) => d.isInProgress).day
        : (_data?.selectedDay ?? 1);

    return Scaffold(
      body: ZemyoraLoadingOverlay(
        isLoading: _isLoading,
        child: ZemyoraBackground(
          child: SafeArea(
            child: Column(
              children: [
                const ZemyoraPageHeader(title: 'Programme progress'),
                Expanded(
                  child: RefreshIndicator(
                    color: ZemyoraColors.forestGreen,
                    onRefresh: _loadProgress,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                      children: [
                        Text(
                          'Your wellness journey',
                          style: TextStyle(
                            fontSize: 22.sp,
                            fontWeight: FontWeight.w800,
                            color: ZemyoraColors.headingDark,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          _data?.programmeTitle.isNotEmpty == true
                              ? _data!.programmeTitle
                              : '7-Day Gentle Wellness Journey',
                          style: TextStyle(
                            fontSize: 12.5.sp,
                            color: ZemyoraColors.mutedText,
                          ),
                        ),
                        SizedBox(height: 14.h),
                        ZemyoraCard(
                          child: Row(
                            children: [
                              SizedBox(
                                width: 102.w,
                                height: 102.w,
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    CircularProgressIndicator(
                                      value: progressValue,
                                      strokeWidth: 9.w,
                                      backgroundColor: const Color(0xFFE3E8DC),
                                      color: ZemyoraColors.forestGreen,
                                    ),
                                    Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          '${progress.progressPercent}%',
                                          style: TextStyle(
                                            fontSize: 20.sp,
                                            fontWeight: FontWeight.w800,
                                            color: ZemyoraColors.headingDark,
                                          ),
                                        ),
                                        Text(
                                          'Complete',
                                          style: TextStyle(
                                            fontSize: 10.sp,
                                            color: ZemyoraColors.mutedText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: 20.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${progress.completedDays} of ${progress.totalDays} days',
                                      style: TextStyle(
                                        fontSize: 15.5.sp,
                                        fontWeight: FontWeight.w800,
                                        color: ZemyoraColors.headingDark,
                                      ),
                                    ),
                                    Text(
                                      'Completed',
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: ZemyoraColors.mutedText,
                                      ),
                                    ),
                                    SizedBox(height: 10.h),
                                    Text(
                                      '${progress.remainingDays} days remaining',
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w700,
                                        color: ZemyoraColors.headingDark,
                                      ),
                                    ),
                                    Text(
                                      'Day $inProgressDay in progress',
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
                        SizedBox(height: 16.h),
                        const ZemyoraSectionTitle(title: 'Daily activity'),
                        SizedBox(height: 8.h),
                        ZemyoraCard(
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: (days.isNotEmpty
                                        ? days
                                        : List.generate(
                                            progress.totalDays,
                                            (i) => DailyPracticeDaySummary(
                                              day: i + 1,
                                            ),
                                          ))
                                    .map((d) {
                                  final completed = d.isCompleted;
                                  final inProgress = d.isInProgress;
                                  return Column(
                                    children: [
                                      Container(
                                        width: 24.w,
                                        height: 62.h,
                                        decoration: BoxDecoration(
                                          color: completed
                                              ? ZemyoraColors.forestGreen
                                              : const Color(0xFFE9EEDF),
                                          borderRadius:
                                              BorderRadius.circular(14.r),
                                          border: inProgress
                                              ? Border.all(
                                                  color:
                                                      ZemyoraColors.forestGreen,
                                                  width: 1.5,
                                                )
                                              : null,
                                        ),
                                        alignment: Alignment.center,
                                        child: completed
                                            ? Icon(
                                                Icons.check_rounded,
                                                size: 14.sp,
                                                color: Colors.white,
                                              )
                                            : (inProgress
                                                ? Container(
                                                    width: 6.w,
                                                    height: 6.w,
                                                    decoration:
                                                        const BoxDecoration(
                                                      shape: BoxShape.circle,
                                                      color: ZemyoraColors
                                                          .forestGreen,
                                                    ),
                                                  )
                                                : null),
                                      ),
                                      SizedBox(height: 6.h),
                                      Text(
                                        'D${d.day}',
                                        style: TextStyle(
                                          fontSize: 11.sp,
                                          fontWeight: inProgress
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                          color: inProgress
                                              ? ZemyoraColors.headingDark
                                              : ZemyoraColors.mutedText,
                                        ),
                                      ),
                                    ],
                                  );
                                }).toList(),
                              ),
                              SizedBox(height: 12.h),
                              const Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                children: [
                                  _LegendItem(
                                    color: ZemyoraColors.forestGreen,
                                    label: 'Completed',
                                  ),
                                  _LegendItem(
                                    color: Colors.white,
                                    borderColor: ZemyoraColors.forestGreen,
                                    label: 'In progress',
                                  ),
                                  _LegendItem(
                                    color: Color(0xFFE9EEDF),
                                    label: 'Upcoming',
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 16.h),
                        const ZemyoraSectionTitle(title: 'Practice summary'),
                        SizedBox(height: 8.h),
                        Row(
                          children: [
                            Expanded(
                              child: ZemyoraCard(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${progress.completedActivities} / ${progress.totalActivities}',
                                      style: TextStyle(
                                        fontSize: 20.sp,
                                        fontWeight: FontWeight.w800,
                                        color: ZemyoraColors.headingDark,
                                      ),
                                    ),
                                    Text(
                                      'Activities completed',
                                      style: TextStyle(
                                        fontSize: 11.5.sp,
                                        color: ZemyoraColors.mutedText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: ZemyoraCard(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${progress.totalPracticeMinutes} min',
                                      style: TextStyle(
                                        fontSize: 20.sp,
                                        fontWeight: FontWeight.w800,
                                        color: ZemyoraColors.headingDark,
                                      ),
                                    ),
                                    Text(
                                      'Total practice time',
                                      style: TextStyle(
                                        fontSize: 11.5.sp,
                                        color: ZemyoraColors.mutedText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                  child: ZemyoraPrimaryButton(
                    label: 'Continue programme',
                    onPressed: () {
                      Navigator.of(context).pushReplacementNamed(
                        DailyPracticeScreen.routeName,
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

class _LegendItem extends StatelessWidget {
  final Color color;
  final Color? borderColor;
  final String label;

  const _LegendItem({
    required this.color,
    this.borderColor,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8.w,
          height: 8.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
            border:
                borderColor != null ? Border.all(color: borderColor!) : null,
          ),
        ),
        SizedBox(width: 4.w),
        Text(
          label,
          style: TextStyle(
            fontSize: 10.5.sp,
            color: ZemyoraColors.mutedText,
          ),
        ),
      ],
    );
  }
}
