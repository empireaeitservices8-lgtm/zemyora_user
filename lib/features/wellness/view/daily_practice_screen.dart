import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/breathing/model/breathing_model.dart';
import 'package:zemyora/features/breathing/view/guided_breathing_screen.dart';
import 'package:zemyora/features/meditation/model/meditation_models.dart';
import 'package:zemyora/features/meditation/view/meditation_player_screen.dart';
import 'package:zemyora/features/wellness/model/daily_practice_model.dart';
import 'package:zemyora/features/wellness/repo/wellness_repo.dart';
import 'package:zemyora/features/wellness/view/programme_progress_screen.dart';
import 'package:zemyora/features/yoga/model/yoga_booking_models.dart';
import 'package:zemyora/features/yoga/view/yoga_class_recording_player_screen.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Daily Practice Screen in the Wellness & Prakriti feature.
/// Uses APIs: GET /api/v1/wellness/daily-practice/?day={day}.
class DailyPracticeScreen extends StatefulWidget {
  static const String routeName = '/daily-practice';

  const DailyPracticeScreen({super.key});

  @override
  State<DailyPracticeScreen> createState() => _DailyPracticeScreenState();
}

class _DailyPracticeScreenState extends State<DailyPracticeScreen> {
  final WellnessRepo _repo = WellnessRepo();
  DailyPracticeResponseModel? _data;
  int? _selectedDay;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadDailyPractice();
  }

  /// Loads daily practice activities and progress from GET /api/v1/wellness/daily-practice/.
  Future<void> _loadDailyPractice({int? day}) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      if (day != null) _selectedDay = day;
    });
    try {
      final res = await _repo.getDailyPractice(day: day);
      if (!mounted) return;
      setState(() {
        _data = res;
        _selectedDay = res.selectedDay;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = ApiHelper.extractError(
          e,
          fallback: 'Unable to load daily practice.',
        );
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// Opens the appropriate player/exercise screen for a daily practice activity.
  Future<void> _onStartActivity(DailyPracticeActivity activity) async {
    if (activity.type == 'RECORDED_YOGA') {
      await Navigator.of(context).pushNamed(
        YogaClassRecordingPlayerScreen.routeName,
        arguments: YogaRecordedClassItem(
          id: activity.videoId?.toString() ?? '1',
          title: activity.title,
          instructor: activity.instructorName.isNotEmpty
              ? activity.instructorName
              : 'Instructor',
          durationLabel: '${activity.durationMinutes} min',
          level: 'Beginner',
          progress: activity.progressRatio,
          description: activity.subtitle,
        ),
      );
    } else if (activity.type == 'RECORDED_MEDITATION') {
      await Navigator.of(context).pushNamed(
        MeditationPlayerScreen.routeName,
        arguments: MeditationRecordedItem(
          id: activity.videoId?.toString() ?? '2',
          title: activity.title,
          instructor: activity.instructorName.isNotEmpty
              ? activity.instructorName
              : 'Instructor',
          durationLabel: '${activity.durationMinutes} min',
          //  level: 'Beginner',
          progress: activity.progressRatio,
          description: activity.subtitle, category: '',
        ),
      );
    } else {
      final durationSec =
          activity.durationSeconds > 0 ? activity.durationSeconds : 180;
      final durationMin =
          activity.durationMinutes > 0 ? activity.durationMinutes : 3;
      await Navigator.of(context).pushNamed(
        GuidedBreathingScreen.routeName,
        arguments: BreathingExerciseItem(
          id: 'self_guided_${activity.order}',
          title: activity.title.isNotEmpty
              ? activity.title
              : 'Gentle breathing',
          subtitle: activity.subtitle.isNotEmpty
              ? activity.subtitle
              : '$durationMin min • Self-guided',
          durationLabel: '$durationMin minutes',
          durationSeconds: durationSec,
          level: 'Beginner',
          description: activity.subtitle.isNotEmpty
              ? activity.subtitle
              : 'Self-guided breathing exercise',
        ),
      );
    }
    if (mounted) {
      _loadDailyPractice(day: _selectedDay);
    }
  }

  String? _fallbackAssetFor(DailyPracticeActivity activity) {
    if (activity.type == 'RECORDED_YOGA') {
      return 'assets/images/yoga_tree_pose.jpg';
    }
    if (activity.type == 'RECORDED_MEDITATION') {
      return 'assets/images/yoga_lotus_seated.jpg';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final days = _data?.days ?? const <DailyPracticeDaySummary>[];
    final currentDay = _data?.currentDay;
    final activeDayNum = _selectedDay ?? _data?.selectedDay ?? 1;
    final activities =
        currentDay?.activities ?? const <DailyPracticeActivity>[];

    return Scaffold(
      body: ZemyoraLoadingOverlay(
        isLoading: _isLoading,
        child: ZemyoraBackground(
          child: SafeArea(
            child: Column(
              children: [
                const ZemyoraPageHeader(title: 'Daily practice'),
                Expanded(
                  child: RefreshIndicator(
                    color: ZemyoraColors.forestGreen,
                    onRefresh: () => _loadDailyPractice(day: _selectedDay),
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                      children: [
                        Text(
                          _data?.programmeTitle.isNotEmpty == true
                              ? _data!.programmeTitle
                              : '7-Day Gentle Wellness Journey',
                          style: TextStyle(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w800,
                            color: ZemyoraColors.headingDark,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          'Choose a day to view its activities.',
                          style: TextStyle(
                            fontSize: 12.5.sp,
                            color: ZemyoraColors.mutedText,
                          ),
                        ),
                        SizedBox(height: 12.h),
                        if (days.isNotEmpty)
                          ZemyoraCard(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10.w,
                              vertical: 12.h,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: days.map((d) {
                                final selected = d.day == activeDayNum;
                                final completed = d.isCompleted;
                                return InkWell(
                                  borderRadius: BorderRadius.circular(18.r),
                                  onTap: () {
                                    if (d.day != activeDayNum) {
                                      _loadDailyPractice(day: d.day);
                                    }
                                  },
                                  child: Container(
                                    width: 39.w,
                                    padding:
                                        EdgeInsets.symmetric(vertical: 8.h),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? ZemyoraColors.forestGreen
                                          : (completed
                                              ? const Color(0xFFE9EEDF)
                                              : const Color(0xFFF3F5EE)),
                                      borderRadius: BorderRadius.circular(18.r),
                                    ),
                                    child: Column(
                                      children: [
                                        Text(
                                          'Day',
                                          style: TextStyle(
                                            fontSize: 9.sp,
                                            color: selected
                                                ? Colors.white70
                                                : ZemyoraColors.mutedText,
                                          ),
                                        ),
                                        SizedBox(height: 2.h),
                                        Text(
                                          '${d.day}',
                                          style: TextStyle(
                                            fontSize: 13.sp,
                                            fontWeight: FontWeight.w800,
                                            color: selected
                                                ? Colors.white
                                                : ZemyoraColors.headingDark,
                                          ),
                                        ),
                                        SizedBox(height: 4.h),
                                        Icon(
                                          completed
                                              ? Icons.check_rounded
                                              : Icons.circle,
                                          size: completed ? 11.sp : 5.sp,
                                          color: selected
                                              ? Colors.white
                                              : (completed
                                                  ? ZemyoraColors.forestGreen
                                                  : ZemyoraColors.inactiveDot),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        SizedBox(height: 16.h),
                        if (_errorMessage != null && _data == null)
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
                                  onPressed: () =>
                                      _loadDailyPractice(day: _selectedDay),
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
                        else if (currentDay != null) ...[
                          ZemyoraSectionTitle(
                            title: currentDay.title.isNotEmpty
                                ? '${currentDay.label} - ${currentDay.title}'
                                : currentDay.label,
                            trailing: Text(
                              '${currentDay.completedCount}/${currentDay.totalCount} done',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: ZemyoraColors.mutedText,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            '${currentDay.totalMinutes} min total • ${currentDay.totalCount} activities',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: ZemyoraColors.mutedText,
                            ),
                          ),
                          SizedBox(height: 10.h),
                          ...activities.map(
                            (act) => _ActivityTile(
                              title: act.title,
                              subtitle: act.subtitle,
                              duration: '${act.durationMinutes} min',
                              thumbnailUrl: act.thumbnailUrl,
                              fallbackAsset: _fallbackAssetFor(act),
                              isCompleted: act.isCompleted,
                              onStart: () => _onStartActivity(act),
                            ),
                          ),
                          SizedBox(height: 6.h),
                          Text(
                            'Progress is updated after each completed practice.',
                            style: TextStyle(
                              fontSize: 11.5.sp,
                              color: ZemyoraColors.mutedText,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                  child: ZemyoraPrimaryButton(
                    label: 'View programme progress',
                    onPressed: () {
                      Navigator.of(context).pushNamed(
                        ProgrammeProgressScreen.routeName,
                        arguments: _data,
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

class _ActivityTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final String duration;
  final String thumbnailUrl;
  final String? fallbackAsset;
  final bool isCompleted;
  final VoidCallback onStart;

  const _ActivityTile({
    required this.title,
    required this.subtitle,
    required this.duration,
    required this.thumbnailUrl,
    this.fallbackAsset,
    this.isCompleted = false,
    required this.onStart,
  });

  Widget _buildThumbnail() {
    if (thumbnailUrl.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(14.r),
        child: CachedNetworkImage(
          imageUrl: thumbnailUrl,
          width: 64.w,
          height: 64.w,
          fit: BoxFit.cover,
          errorWidget: (_, __, ___) => _buildFallback(),
        ),
      );
    }
    return _buildFallback();
  }

  Widget _buildFallback() {
    if (fallbackAsset != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(14.r),
        child: Image.asset(
          fallbackAsset!,
          width: 64.w,
          height: 64.w,
          fit: BoxFit.cover,
        ),
      );
    }
    return Container(
      width: 64.w,
      height: 64.w,
      decoration: BoxDecoration(
        color: const Color(0xFFE9EEDF),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Icon(
        Icons.air_rounded,
        size: 26.sp,
        color: ZemyoraColors.forestGreen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: ZemyoraCard(
        padding: EdgeInsets.all(12.w),
        child: Row(
          children: [
            _buildThumbnail(),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14.5.sp,
                      fontWeight: FontWeight.w700,
                      color: ZemyoraColors.headingDark,
                    ),
                  ),
                  if (subtitle.isNotEmpty)
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        color: ZemyoraColors.mutedText,
                      ),
                    ),
                  SizedBox(height: 6.h),
                  Text(
                    duration,
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                      color: ZemyoraColors.headingDark,
                    ),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: onStart,
              style: ElevatedButton.styleFrom(
                backgroundColor: isCompleted
                    ? const Color(0xFFDFEAD4)
                    : ZemyoraColors.forestGreen,
                foregroundColor:
                    isCompleted ? ZemyoraColors.forestGreen : Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18.r),
                ),
              ),
              child: Text(isCompleted ? 'Done' : 'Start'),
            ),
          ],
        ),
      ),
    );
  }
}
