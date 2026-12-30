import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/wellness/model/daily_practice_model.dart';
import 'package:zemyora/features/wellness/model/weekly_report_model.dart';
import 'package:zemyora/features/wellness/repo/wellness_repo.dart';
import 'package:zemyora/features/wellness/view/programme_progress_screen.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Weekly Wellness Report Screen in the Wellness & Prakriti feature.
/// Uses APIs: GET /api/v1/wellness/weekly-reports/, GET /api/v1/wellness/daily-practice/, GET /api/v1/wellness/progress-logs/.
class WeeklyWellnessReportScreen extends StatefulWidget {
  static const String routeName = '/weekly-wellness-report';

  const WeeklyWellnessReportScreen({super.key});

  @override
  State<WeeklyWellnessReportScreen> createState() =>
      _WeeklyWellnessReportScreenState();
}

class _WeeklyWellnessReportScreenState
    extends State<WeeklyWellnessReportScreen> {
  final WellnessRepo _repo = WellnessRepo();
  WeeklyWellnessReportModel? _report;
  DailyPracticeResponseModel? _practiceData;
  int _weightEntriesCount = 0;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadReport();
  }

  /// Loads weekly wellness report from GET /api/v1/wellness/weekly-reports/ along with supporting stats.
  Future<void> _loadReport() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      List<WeeklyWellnessReportModel> reports = [];
      DailyPracticeResponseModel? practice;
      int weightCount = 0;

      await Future.wait([
        _repo.getWeeklyReports().then((v) => reports = v),
        _repo
            .getDailyPractice()
            .then((v) => practice = v)
            .catchError((_) {}),
        _repo.getProgressLogs().then((logs) {
          weightCount = logs.where((l) => l.weightKg != null).length;
        }).catchError((_) {}),
      ]);

      if (!mounted) return;
      setState(() {
        _report = reports.isNotEmpty ? reports.first : null;
        _practiceData = practice;
        _weightEntriesCount = weightCount;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = ApiHelper.extractError(
          e,
          fallback: 'Unable to load weekly wellness report.',
        );
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final report = _report;
    final progress = _practiceData?.progress;
    final completionPct =
        report?.routineCompletionPercent ?? progress?.progressPercent ?? 0;
    final completedDays = progress?.completedDays ?? 0;
    final totalDays = progress?.totalDays ?? 7;
    final practiceMinutes = progress?.totalPracticeMinutes ?? 0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: ZemyoraLoadingOverlay(
          isLoading: _isLoading,
          child: ZemyoraBackground(
            child: SafeArea(
              top: false,
              child: Column(
                children: [
                  Expanded(
                    child: RefreshIndicator(
                      color: ZemyoraColors.forestGreen,
                      onRefresh: _loadReport,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        padding:
                            EdgeInsets.fromLTRB(20.w, 30.spMin, 20.w, 20.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        // Top bar
                        SizedBox(
                          height: 42.h,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Material(
                                  color: Colors.white.withValues(alpha: 0.94),
                                  shape: const CircleBorder(),
                                  child: InkWell(
                                    onTap: () => Navigator.maybePop(context),
                                    customBorder: const CircleBorder(),
                                    child: SizedBox(
                                      width: 40.w,
                                      height: 40.w,
                                      child: Icon(
                                        Icons.arrow_back_rounded,
                                        size: 20.sp,
                                        color: ZemyoraColors.headingDark,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Text(
                                'Weekly wellness report',
                                style: TextStyle(
                                  fontSize: 17.sp,
                                  fontWeight: FontWeight.w700,
                                  color: ZemyoraColors.headingDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 18.h),

                        Text(
                          'Your week at a glance',
                          style: TextStyle(
                            fontSize: 21.sp,
                            fontWeight: FontWeight.w800,
                            color: ZemyoraColors.headingDark,
                            letterSpacing: -0.3,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          report?.formattedDateRange ?? 'This week',
                          style: TextStyle(
                            fontSize: 11.5.sp,
                            color: ZemyoraColors.mutedText,
                          ),
                        ),
                        SizedBox(height: 18.h),

                        if (_errorMessage != null && report == null) ...[
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(18.w),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFAF9F4)
                                  .withValues(alpha: 0.90),
                              borderRadius: BorderRadius.circular(22.r),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.92),
                                width: 1.1,
                              ),
                            ),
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
                                SizedBox(height: 8.h),
                                TextButton(
                                  onPressed: _loadReport,
                                  child: const Text(
                                    'Retry',
                                    style: TextStyle(
                                      color: ZemyoraColors.forestGreen,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 16.h),
                        ],

                        // Programme activity card
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(18.w),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFAF9F4)
                                .withValues(alpha: 0.90),
                            borderRadius: BorderRadius.circular(22.r),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.92),
                              width: 1.1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Programme activity',
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.w700,
                                      color: ZemyoraColors.headingDark,
                                    ),
                                  ),
                                  Text(
                                    '$completionPct%',
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.w800,
                                      color: ZemyoraColors.forestGreen,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 12.h),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Text(
                                    '$completedDays / $totalDays',
                                    style: TextStyle(
                                      fontSize: 23.sp,
                                      fontWeight: FontWeight.w800,
                                      color: ZemyoraColors.forestGreen,
                                    ),
                                  ),
                                  SizedBox(width: 24.w),
                                  Text(
                                    'days completed',
                                    style: TextStyle(
                                      fontSize: 11.5.sp,
                                      color: ZemyoraColors.mutedText,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 16.h),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4.r),
                                child: LinearProgressIndicator(
                                  value: (completionPct / 100.0).clamp(0.0, 1.0),
                                  minHeight: 5.5.h,
                                  backgroundColor: const Color(0xFFDDE3D7),
                                  color: ZemyoraColors.forestGreen,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 22.h),

                        // Practice summary
                        Text(
                          'Practice summary',
                          style: TextStyle(
                            fontSize: 15.5.sp,
                            fontWeight: FontWeight.w800,
                            color: ZemyoraColors.headingDark,
                          ),
                        ),
                        SizedBox(height: 12.h),
                        _PracticeSummaryTile(
                          icon: Icons.monitor_weight_outlined,
                          title: 'Average weight',
                          value: report?.avgWeightKg != null
                              ? '${report!.avgWeightKg!.toStringAsFixed(1)} kg'
                              : '—',
                        ),
                        SizedBox(height: 10.h),
                        _PracticeSummaryTile(
                          icon: Icons.self_improvement_rounded,
                          title: 'Routine completion',
                          value: '$completionPct%',
                        ),
                        if (report?.avgSleepHours != null) ...[
                          SizedBox(height: 10.h),
                          _PracticeSummaryTile(
                            icon: Icons.bedtime_outlined,
                            title: 'Average sleep',
                            value:
                                '${report!.avgSleepHours!.toStringAsFixed(1)} hrs',
                          ),
                        ],
                        SizedBox(height: 14.h),

                        // Two bottom stat cards
                        Row(
                          children: [
                            Expanded(
                              child: _ReportStatCard(
                                value: '$practiceMinutes min',
                                label: 'Practice time',
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: _ReportStatCard(
                                value:
                                    '$_weightEntriesCount ${_weightEntriesCount == 1 ? 'entry' : 'entries'}',
                                label: 'Weight recorded',
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 18.h),

                        Text(
                          'This report summarizes your recorded activity.',
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: ZemyoraColors.mutedText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                ),

                // View programme progress CTA
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    20.w,
                    8.h,
                    20.w,
                    bottomInset > 0 ? 12.h : 20.h,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: 54.h,
                    child: Material(
                      color: ZemyoraColors.forestGreen,
                      borderRadius: BorderRadius.circular(28.r),
                      child: InkWell(
                        onTap: () {
                          Navigator.of(context).pushNamed(
                            ProgrammeProgressScreen.routeName,
                            arguments: _practiceData,
                          );
                        },
                        borderRadius: BorderRadius.circular(28.r),
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 24.w),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Text(
                                'View programme progress',
                                style: TextStyle(
                                  fontSize: 14.5.sp,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              Align(
                                alignment: Alignment.centerRight,
                                child: Icon(
                                  Icons.arrow_forward_rounded,
                                  color: Colors.white,
                                  size: 20.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        ),
      ),
    );
  }
}

class _PracticeSummaryTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _PracticeSummaryTile({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF9F4).withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.92),
          width: 1.1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 38.w,
            height: 38.w,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFE2ECD6),
            ),
            alignment: Alignment.center,
            child: Icon(
              icon,
              size: 19.sp,
              color: ZemyoraColors.forestGreen,
            ),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 13.5.sp,
                fontWeight: FontWeight.w700,
                color: ZemyoraColors.headingDark,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 12.5.sp,
              fontWeight: FontWeight.w700,
              color: ZemyoraColors.forestGreen,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportStatCard extends StatelessWidget {
  final String value;
  final String label;

  const _ReportStatCard({
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 18.h),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF9F4).withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.92),
          width: 1.1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 19.sp,
              fontWeight: FontWeight.w800,
              color: ZemyoraColors.forestGreen,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.sp,
              color: ZemyoraColors.mutedText,
            ),
          ),
        ],
      ),
    );
  }
}
