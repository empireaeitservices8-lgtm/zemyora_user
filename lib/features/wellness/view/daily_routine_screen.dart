import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/wellness/model/daily_routine_model.dart';
import 'package:zemyora/features/wellness/repo/wellness_repo.dart';
import 'package:zemyora/features/wellness/view/daily_practice_screen.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Daily Routine Screen in the Wellness & Prakriti feature.
/// Uses APIs: GET /api/v1/wellness/daily-routine/, POST /api/v1/wellness/daily-routine/{id}/complete/.
class DailyRoutineScreen extends StatefulWidget {
  static const String routeName = '/daily-routine';

  const DailyRoutineScreen({super.key});

  @override
  State<DailyRoutineScreen> createState() => _DailyRoutineScreenState();
}

class _DailyRoutineScreenState extends State<DailyRoutineScreen> {
  final WellnessRepo _repo = WellnessRepo();
  List<DailyRoutineTaskItem> _tasks = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadRoutine();
  }

  /// Loads today's daily routine tasks from GET /api/v1/wellness/daily-routine/.
  Future<void> _loadRoutine() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final res = await _repo.getDailyRoutine();
      if (!mounted) return;
      setState(() => _tasks = res.tasks);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = ApiHelper.extractError(
          e,
          fallback: 'Unable to load daily routine.',
        );
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// Toggles task completion via POST /api/v1/wellness/daily-routine/{taskId}/complete/.
  Future<void> _toggleTask(int index, bool nextValue) async {
    final current = _tasks[index];
    setState(() {
      _tasks[index] = current.copyWith(isCompleted: nextValue);
    });

    try {
      final updated = await _repo.toggleDailyRoutineTask(
        taskId: current.id,
        isCompleted: nextValue,
      );
      if (updated != null && mounted) {
        setState(() => _tasks[index] = updated);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _tasks[index] = current;
      });
      final msg = ApiHelper.extractError(
        e,
        fallback: 'Unable to update task.',
      );
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(duration: const Duration(seconds: 1), 
            backgroundColor: const Color(0xFF9E2A2B),
            content: Text(
              msg,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = _tasks.length;
    final completed = _tasks.where((t) => t.isCompleted).length;
    final progress = total > 0 ? completed / total : 0.0;

    return Scaffold(
      body: ZemyoraLoadingOverlay(
        isLoading: _isLoading,
        child: ZemyoraBackground(
          child: SafeArea(
            child: Column(
              children: [
                const ZemyoraPageHeader(title: 'Daily routine'),
                Expanded(
                  child: RefreshIndicator(
                    color: ZemyoraColors.forestGreen,
                    onRefresh: _loadRoutine,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                      children: [
                        Text(
                          'Your daily habits',
                          style: TextStyle(
                            fontSize: 22.sp,
                            fontWeight: FontWeight.w800,
                            color: ZemyoraColors.headingDark,
                          ),
                        ),
                        SizedBox(height: 12.h),
                        ZemyoraCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "Today's routine",
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w700,
                                      color: ZemyoraColors.headingDark,
                                    ),
                                  ),
                                  Text(
                                    '$completed of $total done',
                                    style: TextStyle(
                                      fontSize: 12.5.sp,
                                      fontWeight: FontWeight.w700,
                                      color: ZemyoraColors.forestGreen,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 8.h),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4.r),
                                child: LinearProgressIndicator(
                                  value: progress,
                                  minHeight: 6.h,
                                  backgroundColor: const Color(0xFFE3E8DC),
                                  color: ZemyoraColors.forestGreen,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 16.h),
                        const ZemyoraSectionTitle(title: 'Lifestyle checklist'),
                        SizedBox(height: 8.h),
                        if (_errorMessage != null && _tasks.isEmpty)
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
                                SizedBox(height: 8.h),
                                TextButton(
                                  onPressed: _loadRoutine,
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
                        else if (!_isLoading && _tasks.isEmpty)
                          ZemyoraCard(
                            padding: EdgeInsets.symmetric(
                              horizontal: 18.w,
                              vertical: 24.h,
                            ),
                            child: Text(
                              'No daily routine tasks scheduled for today.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13.sp,
                                color: ZemyoraColors.mutedText,
                              ),
                            ),
                          )
                        else
                          ...List.generate(_tasks.length, (i) {
                            final task = _tasks[i];
                            final done = task.isCompleted;
                            return Padding(
                              padding: EdgeInsets.only(bottom: 10.h),
                              child: ZemyoraCard(
                                onTap: () => _toggleTask(i, !done),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  task.title,
                                                  style: TextStyle(
                                                    fontSize: 14.5.sp,
                                                    fontWeight: FontWeight.w700,
                                                    color: ZemyoraColors
                                                        .headingDark,
                                                  ),
                                                ),
                                              ),
                                              if (task.scheduledTimeLabel
                                                  .isNotEmpty)
                                                Text(
                                                  task.scheduledTimeLabel,
                                                  style: TextStyle(
                                                    fontSize: 11.5.sp,
                                                    fontWeight: FontWeight.w600,
                                                    color: ZemyoraColors
                                                        .forestGreen,
                                                  ),
                                                ),
                                            ],
                                          ),
                                          if (task.description.isNotEmpty) ...[
                                            SizedBox(height: 2.h),
                                            Text(
                                              task.description,
                                              style: TextStyle(
                                                fontSize: 12.sp,
                                                color: ZemyoraColors.mutedText,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    SizedBox(width: 6.w),
                                    Checkbox(
                                      value: done,
                                      activeColor: ZemyoraColors.forestGreen,
                                      onChanged: (v) =>
                                          _toggleTask(i, v ?? false),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                  child: ZemyoraPrimaryButton(
                    label: 'View yoga schedule',
                    onPressed: () {
                      Navigator.of(context)
                          .pushNamed(DailyPracticeScreen.routeName);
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
