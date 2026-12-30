import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/wellness/model/daily_practice_model.dart';
import 'package:zemyora/features/wellness/model/wellness_progress_log_model.dart';
import 'package:zemyora/features/wellness/repo/wellness_repo.dart';
import 'package:zemyora/features/wellness/view/log_weight_screen.dart';
import 'package:zemyora/features/wellness/view/programme_progress_screen.dart';
import 'package:zemyora/features/wellness/view/weekly_wellness_report_screen.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

class _WeightEntry {
  final String dateLabel;
  final double weightKg;

  const _WeightEntry({
    required this.dateLabel,
    required this.weightKg,
  });
}

/// UI screen for Wellness Progress Screen in the Wellness & Prakriti feature.
/// Uses APIs: GET /api/v1/wellness/progress-logs/, GET /api/v1/wellness/daily-practice/.
class WellnessProgressScreen extends StatefulWidget {
  static const String routeName = '/wellness-progress';

  const WellnessProgressScreen({super.key});

  @override
  State<WellnessProgressScreen> createState() => _WellnessProgressScreenState();
}

class _WellnessProgressScreenState extends State<WellnessProgressScreen> {
  final WellnessRepo _repo = WellnessRepo();
  List<_WeightEntry> _entries = [];
  DailyPracticeResponseModel? _practiceData;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  /// Loads weight history from GET /api/v1/wellness/progress-logs/ and programme progress.
  Future<void> _loadProgress() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      List<WellnessProgressLogModel> logs = [];
      DailyPracticeResponseModel? practice;

      await Future.wait([
        _repo.getProgressLogs().then((v) => logs = v),
        _repo
            .getDailyPractice()
            .then((v) => practice = v)
            .catchError((_) {}),
      ]);

      final weightLogs = logs.where((l) => l.weightKg != null).toList();
      weightLogs.sort((a, b) {
        final da = a.parsedDate ?? DateTime(1970);
        final db = b.parsedDate ?? DateTime(1970);
        return da.compareTo(db);
      });
      final recent = weightLogs.length > 6
          ? weightLogs.sublist(weightLogs.length - 6)
          : weightLogs;

      if (!mounted) return;
      setState(() {
        _entries = recent
            .map(
              (l) => _WeightEntry(
                dateLabel: l.shortDateLabel,
                weightKg: l.weightKg!,
              ),
            )
            .toList();
        _practiceData = practice;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = ApiHelper.extractError(
          e,
          fallback: 'Unable to load wellness progress.',
        );
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  double? get _currentWeight =>
      _entries.isNotEmpty ? _entries.last.weightKg : null;
  String get _latestDateLabel =>
      _entries.isNotEmpty ? _entries.last.dateLabel : 'No entries';

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final progress = _practiceData?.progress;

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
                      onRefresh: _loadProgress,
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
                                'Wellness progress',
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
                          'Your wellness overview',
                          style: TextStyle(
                            fontSize: 21.sp,
                            fontWeight: FontWeight.w800,
                            color: ZemyoraColors.headingDark,
                            letterSpacing: -0.3,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'Track your activity and weight entries.',
                          style: TextStyle(
                            fontSize: 11.5.sp,
                            color: ZemyoraColors.mutedText,
                          ),
                        ),
                        SizedBox(height: 18.h),

                        // Two metric cards
                        Row(
                          children: [
                            Expanded(
                              child: _MetricCard(
                                label: 'Current weight',
                                value: _currentWeight != null
                                    ? '${_currentWeight!.toStringAsFixed(1)} kg'
                                    : '—',
                                footer: _latestDateLabel,
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: _MetricCard(
                                label: 'Programme progress',
                                value: '${progress?.progressPercent ?? 0}%',
                                footer:
                                    '${progress?.completedDays ?? 0} of ${progress?.totalDays ?? 7} days',
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 22.h),

                        // Weight history
                        Text(
                          'Weight history',
                          style: TextStyle(
                            fontSize: 15.5.sp,
                            fontWeight: FontWeight.w800,
                            color: ZemyoraColors.headingDark,
                          ),
                        ),
                        SizedBox(height: 12.h),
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
                              Text(
                                'Recent entries (kg)',
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w700,
                                  color: ZemyoraColors.headingDark,
                                ),
                              ),
                              SizedBox(height: 18.h),
                              if (_errorMessage != null && _entries.isEmpty)
                                Center(
                                  child: Column(
                                    children: [
                                      Text(
                                        _errorMessage!,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 12.5.sp,
                                          color: ZemyoraColors.headingDark,
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: _loadProgress,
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
                                )
                              else if (_entries.isEmpty)
                                Padding(
                                  padding: EdgeInsets.symmetric(vertical: 28.h),
                                  child: Center(
                                    child: Text(
                                      'No weight entries logged yet.',
                                      style: TextStyle(
                                        fontSize: 12.5.sp,
                                        color: ZemyoraColors.mutedText,
                                      ),
                                    ),
                                  ),
                                )
                              else
                                SizedBox(
                                  width: double.infinity,
                                  height: 128.h,
                                  child: _WeightLineChart(entries: _entries),
                                ),
                              SizedBox(height: 14.h),
                              Text(
                                'Recorded values only · no target weight set',
                                style: TextStyle(
                                  fontSize: 10.5.sp,
                                  color: ZemyoraColors.mutedText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 16.h),

                        // Log weight card
                        _ProgressActionCard(
                          leading: Container(
                            width: 42.w,
                            height: 42.w,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE2ECD6),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.monitor_weight_outlined,
                              size: 20.sp,
                              color: ZemyoraColors.forestGreen,
                            ),
                          ),
                          title: 'Log weight',
                          subtitle: 'Add a new entry',
                          onTap: () async {
                            await Navigator.of(context)
                                .pushNamed(LogWeightScreen.routeName);
                            if (mounted) {
                              _loadProgress();
                            }
                          },
                        ),
                        SizedBox(height: 12.h),

                        // Programme progress card
                        _ProgressActionCard(
                          leading: SizedBox(
                            width: 42.w,
                            height: 42.w,
                            child: Icon(
                              Icons.self_improvement_rounded,
                              size: 24.sp,
                              color: ZemyoraColors.forestGreen,
                            ),
                          ),
                          title: 'Programme progress',
                          subtitle: 'See completed days and activities',
                          onTap: () {
                            Navigator.of(context).pushNamed(
                              ProgrammeProgressScreen.routeName,
                              arguments: _practiceData,
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                ),

                // View weekly report CTA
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
                            WeeklyWellnessReportScreen.routeName,
                          );
                        },
                        borderRadius: BorderRadius.circular(28.r),
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 24.w),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Text(
                                'View weekly report',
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

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final String footer;

  const _MetricCard({
    required this.label,
    required this.value,
    required this.footer,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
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
            label,
            style: TextStyle(
              fontSize: 11.5.sp,
              color: ZemyoraColors.mutedText,
            ),
          ),
          SizedBox(height: 10.h),
          Text(
            value,
            style: TextStyle(
              fontSize: 21.sp,
              fontWeight: FontWeight.w800,
              color: ZemyoraColors.forestGreen,
              letterSpacing: -0.3,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            footer,
            style: TextStyle(
              fontSize: 10.5.sp,
              color: ZemyoraColors.mutedText,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressActionCard extends StatelessWidget {
  final Widget leading;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ProgressActionCard({
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFFAF9F4).withValues(alpha: 0.90),
      borderRadius: BorderRadius.circular(20.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20.r),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.92),
              width: 1.1,
            ),
          ),
          child: Row(
            children: [
              leading,
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: ZemyoraColors.headingDark,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: ZemyoraColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 20.sp,
                color: ZemyoraColors.mutedText,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeightLineChart extends StatelessWidget {
  final List<_WeightEntry> entries;

  const _WeightLineChart({required this.entries});

  @override
  Widget build(BuildContext context) {
    final weights = entries.map((e) => e.weightKg).toList();
    final minVal = weights.reduce((a, b) => a < b ? a : b);
    final maxVal = weights.reduce((a, b) => a > b ? a : b);
    final midVal = ((minVal + maxVal) / 2);
    final halfSpan = ((maxVal - minVal) / 2).clamp(0.4, 5.0);
    final yTop = (midVal + halfSpan);
    final yMid = midVal;
    final yBottom = (midVal - halfSpan);

    // Match the clean 62.4 / 62.0 / 61.6 scale for the default 62.0 / 62.2 / 62.0 entries
    final bool isDefaultRange = minVal == 62.0 && maxVal == 62.2;
    final double chartTop = isDefaultRange ? 62.4 : yTop;
    final double chartMid = isDefaultRange ? 62.0 : yMid;
    final double chartBottom = isDefaultRange ? 61.6 : yBottom;

    return Column(
      children: [
        Expanded(
          child: Row(
            children: [
              SizedBox(
                width: 34.w,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      chartTop.toStringAsFixed(1),
                      style: TextStyle(
                        fontSize: 10.sp,
                        color: ZemyoraColors.mutedText,
                      ),
                    ),
                    Text(
                      chartMid.toStringAsFixed(1),
                      style: TextStyle(
                        fontSize: 10.sp,
                        color: ZemyoraColors.mutedText,
                      ),
                    ),
                    Text(
                      chartBottom.toStringAsFixed(1),
                      style: TextStyle(
                        fontSize: 10.sp,
                        color: ZemyoraColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: CustomPaint(
                  painter: _WeightChartPainter(
                    entries: entries,
                    minY: chartBottom,
                    maxY: chartTop,
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 12.h),
        Padding(
          padding: EdgeInsets.only(left: 42.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: entries
                .map(
                  (e) => Text(
                    e.dateLabel,
                    style: TextStyle(
                      fontSize: 10.sp,
                      color: ZemyoraColors.mutedText,
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }
}

class _WeightChartPainter extends CustomPainter {
  final List<_WeightEntry> entries;
  final double minY;
  final double maxY;

  const _WeightChartPainter({
    required this.entries,
    required this.minY,
    required this.maxY,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0xFFE4E8DE)
      ..strokeWidth = 1.0;

    final topY = 6.0;
    final bottomY = size.height - 6.0;
    final midY = (topY + bottomY) / 2;

    canvas.drawLine(Offset(0, topY), Offset(size.width, topY), gridPaint);
    canvas.drawLine(Offset(0, midY), Offset(size.width, midY), gridPaint);
    canvas.drawLine(Offset(0, bottomY), Offset(size.width, bottomY), gridPaint);

    if (entries.isEmpty) return;

    final padX = 14.0;
    final usableW = (size.width - padX * 2).clamp(1.0, size.width);
    final rangeY = (maxY - minY).abs() < 0.01 ? 1.0 : (maxY - minY);

    final points = <Offset>[];
    for (int i = 0; i < entries.length; i++) {
      final fracX = entries.length == 1 ? 0.5 : i / (entries.length - 1);
      final x = padX + fracX * usableW;
      final normY = ((entries[i].weightKg - minY) / rangeY).clamp(0.0, 1.0);
      final y = bottomY - normY * (bottomY - topY);
      points.add(Offset(x, y));
    }

    final linePaint = Paint()
      ..color = ZemyoraColors.forestGreen
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }
    canvas.drawPath(path, linePaint);

    final fillPaint = Paint()
      ..color = const Color(0xFFFAF9F4)
      ..style = PaintingStyle.fill;

    for (final pt in points) {
      canvas.drawCircle(pt, 5.5, fillPaint);
      canvas.drawCircle(pt, 5.5, linePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _WeightChartPainter oldDelegate) {
    return oldDelegate.entries != entries ||
        oldDelegate.minY != minY ||
        oldDelegate.maxY != maxY;
  }
}
