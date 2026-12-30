import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/breathing/model/breathing_model.dart';
import 'package:zemyora/features/breathing/view/breathing_exercise_details_screen.dart';
import 'package:zemyora/features/breathing/view/breathing_exercises_screen.dart';
import 'package:zemyora/features/meditation/model/meditation_models.dart';
import 'package:zemyora/features/meditation/view/meditation_home_screen.dart';
import 'package:zemyora/features/meditation/view/meditation_recording_details_screen.dart';
import 'package:zemyora/features/profile/view/edit_profile_screen.dart';
import 'package:zemyora/features/profile/view/notifications_screen.dart';
import 'package:zemyora/features/wellness/view/my_programme_screen.dart';
import 'package:zemyora/features/yoga/model/yoga_booking_models.dart';
import 'package:zemyora/features/yoga/model/yoga_home_model.dart';
import 'package:zemyora/features/yoga/repo/yoga_repo.dart';
import 'package:zemyora/features/yoga/view/live_yoga_screen.dart';
import 'package:zemyora/features/yoga/view/my_yoga_classes_screen.dart';
import 'package:zemyora/features/yoga/view/recorded_yoga_classes_screen.dart';
import 'package:zemyora/features/yoga/view/yoga_booking_details_screen.dart';
import 'package:zemyora/features/yoga/view/yoga_class_details_screen.dart';
import 'package:zemyora/features/yoga/view/yoga_recording_details_screen.dart';
import 'package:zemyora/features/yoga/view/yoga_viewing_history_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Yoga Dashboard Screen in the Yoga feature.
/// Uses APIs: GET /api/v1/yoga/home/.
class YogaDashboardScreen extends StatefulWidget {
  static const String routeName = '/yoga-dashboard';

  const YogaDashboardScreen({super.key});

  @override
  State<YogaDashboardScreen> createState() => _YogaDashboardScreenState();
}

class _YogaDashboardScreenState extends State<YogaDashboardScreen> {
  final YogaRepo _repo = YogaRepo();

  YogaHomeResponse? _homeData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadYogaHome();
  }

  /// Fetches Yoga & Meditation dashboard data via GET /api/v1/yoga/home/.
  Future<void> _loadYogaHome() async {
    setState(() => _isLoading = true);
    try {
      final data = await _repo.getYogaHome();
      if (!mounted) return;
      setState(() => _homeData = data);
    } catch (_) {
      // Keep fallback UI if dashboard fetch fails.
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _openRecommendedItem(YogaRecommendedItem item) {
    if (item.category == 'BREATHWORK') {
      Navigator.of(context).pushNamed(
        BreathingExerciseDetailsScreen.routeName,
        arguments: BreathingExerciseItem(
          id: item.id,
          title: item.title,
          subtitle: item.subtitle,
          durationLabel: '${item.durationMinutes} minutes',
          durationSeconds: item.durationSeconds,
          level: item.level,
          description: '',
          thumbnailUrl: item.thumbnailUrl,
        ),
      );
    } else if (item.category == 'MEDITATION') {
      Navigator.of(context).pushNamed(
        MeditationRecordingDetailsScreen.routeName,
        arguments: MeditationRecordedItem(
          id: item.id,
          title: item.title,
          instructor: 'Instructor',
          durationLabel: '${item.durationMinutes} min',
          category: item.yogaType.isNotEmpty ? item.yogaType : 'Mindfulness',
          progress: 0.0,
          description: '',
          thumbnailUrl: item.thumbnailUrl,
          durationSeconds: item.durationSeconds,
        ),
      );
    } else {
      Navigator.of(context).pushNamed(
        YogaRecordingDetailsScreen.routeName,
        arguments: YogaRecordedClassItem(
          id: item.id,
          title: item.title,
          instructor: 'Instructor',
          durationLabel: '${item.durationMinutes} min',
          level: item.level,
          progress: 0.0,
          description: '',
          thumbnailUrl: item.thumbnailUrl,
          durationSeconds: item.durationSeconds,
        ),
      );
    }
  }

  Widget _buildNetworkOrAsset(
    String url,
    String fallbackAsset, {
    double? width,
    double? height,
  }) {
    final fallback = Image.asset(
      fallbackAsset,
      width: width,
      height: height,
      fit: BoxFit.cover,
    );
    if (url.isEmpty) return fallback;
    return Image.network(
      url,
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => fallback,
    );
  }

  @override
  Widget build(BuildContext context) {
    final home = _homeData;
    final counts = home?.exploreCounts ?? const YogaExploreCounts();
    final upcoming = home?.upcomingSession;
    final recommended = home?.recommendedForYou ?? const [];
    final journey = home?.wellnessJourney;
    final continueRec = home?.continueWatching;
    final initials = home?.initials ?? 'Z';

    final fallbackAssets = const [
      'assets/images/yoga_lotus_seated.jpg',
      'assets/images/yoga_side_stretch.jpg',
      'assets/images/yoga_breathing_pose.jpg',
    ];

    return Scaffold(
      body: ZemyoraLoadingOverlay(
        isLoading: _isLoading,
        child: ZemyoraBackground(
          child: SafeArea(
            child: RefreshIndicator(
              color: ZemyoraColors.forestGreen,
              onRefresh: _loadYogaHome,
              child: ListView(
                padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 108.h),
                children: [
                  Row(
                    children: [
                      const ZemyoraLogoMark(size: 30),
                      SizedBox(width: 8.w),
                      Text(
                        'Zemyora',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w800,
                          color: ZemyoraColors.headingDark,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        width: 38.w,
                        height: 38.w,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.9),
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          onPressed: () {
                            Navigator.of(context)
                                .pushNamed(NotificationsScreen.routeName);
                          },
                          icon: Icon(
                            Icons.notifications_none_rounded,
                            size: 20.sp,
                            color: ZemyoraColors.headingDark,
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context)
                              .pushNamed(EditProfileScreen.routeName);
                        },
                        child: CircleAvatar(
                          radius: 19.r,
                          backgroundColor: const Color(0xFFDDE7D1),
                          child: Text(
                            initials,
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w800,
                              color: ZemyoraColors.forestGreen,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10.h),
                  Text(
                    'Yoga & Meditation',
                    style: TextStyle(
                      fontSize: 22.sp,
                      fontWeight: FontWeight.w800,
                      color: ZemyoraColors.headingDark,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    home != null && home.greetingName.isNotEmpty
                        ? 'Find balance in your everyday life, ${home.greetingName}'
                        : 'Find balance in your everyday life',
                    style: TextStyle(
                      fontSize: 12.5.sp,
                      color: ZemyoraColors.mutedText,
                    ),
                  ),
                  SizedBox(height: 14.h),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(22.r),
                    child: Container(
                      width: double.infinity,
                      constraints: BoxConstraints(minHeight: 192.h),
                      decoration: const BoxDecoration(
                        image: DecorationImage(
                          image:
                              AssetImage('assets/images/get_started_hero.jpg'),
                          fit: BoxFit.cover,
                        ),
                      ),
                      child: Container(
                        padding: EdgeInsets.all(18.w),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFF283E2F).withValues(alpha: 0.90),
                              const Color(0xFF3E5F4A).withValues(alpha: 0.48),
                            ],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'YOUR DAILY PRACTICE',
                              style: TextStyle(
                                fontSize: 9.5.sp,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.9,
                                color: Colors.white70,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              'Breathe.\nStretch.\nRestore.',
                              style: TextStyle(
                                fontSize: 21.sp,
                                height: 1.12,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 6.h),
                            Text(
                              'Gentle yoga, meditation & breathwork',
                              style: TextStyle(
                                fontSize: 11.sp,
                                color: Colors.white70,
                              ),
                            ),
                            SizedBox(height: 14.h),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.of(context)
                                    .pushNamed(MyYogaClassesScreen.routeName);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFEEF3DF),
                                foregroundColor: ZemyoraColors.headingDark,
                                elevation: 0,
                                minimumSize: Size(138.w, 38.h),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20.r),
                                ),
                              ),
                              child: Text(
                                'My Yoga classes',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 18.h),
                  const ZemyoraSectionTitle(title: 'Explore your practice'),
                  SizedBox(height: 10.h),
                  Row(
                    children: [
                      Expanded(
                        child: _PracticeGridTile(
                          icon: Icons.play_arrow_outlined,
                          title: 'Live Yoga',
                          subtitle: counts.liveYoga > 0
                              ? '${counts.liveYoga} live classes'
                              : 'Guided live classes',
                          onTap: () => Navigator.of(context)
                              .pushNamed(LiveYogaScreen.routeName),
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: _PracticeGridTile(
                          icon: Icons.video_library_outlined,
                          title: 'Recorded Classes',
                          subtitle: counts.recordedClasses > 0
                              ? '${counts.recordedClasses} recordings'
                              : 'Practice anytime',
                          onTap: () => Navigator.of(context)
                              .pushNamed(RecordedYogaClassesScreen.routeName),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10.h),
                  Row(
                    children: [
                      Expanded(
                        child: _PracticeGridTile(
                          icon: Icons.adjust_rounded,
                          title: 'Meditation',
                          subtitle: counts.meditation > 0
                              ? '${counts.meditation} sessions'
                              : 'Calm your mind',
                          onTap: () => Navigator.of(context)
                              .pushNamed(MeditationHomeScreen.routeName),
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: _PracticeGridTile(
                          icon: Icons.air_rounded,
                          title: 'Breathing',
                          subtitle: counts.breathing > 0
                              ? '${counts.breathing} exercises'
                              : 'Reset with breath',
                          onTap: () => Navigator.of(context)
                              .pushNamed(BreathingExercisesScreen.routeName),
                        ),
                      ),
                    ],
                  ),

                  if (upcoming != null) ...[
                    SizedBox(height: 18.h),
                    ZemyoraSectionTitle(
                      title: 'Your upcoming session',
                      trailing: TextButton(
                        onPressed: () {
                          Navigator.of(context)
                              .pushNamed(MyYogaClassesScreen.routeName);
                        },
                        child: Text(
                          'My classes',
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w700,
                            color: ZemyoraColors.forestGreen,
                          ),
                        ),
                      ),
                    ),
                    ZemyoraCard(
                      padding: EdgeInsets.all(12.w),
                      onTap: () {
                        if (upcoming.isBooked &&
                            upcoming.bookingId.isNotEmpty) {
                          Navigator.of(context).pushNamed(
                            YogaBookingDetailsScreen.routeName,
                            arguments: upcoming.toBookingItem(
                              participantName: home?.greetingName ?? 'Myself',
                            ),
                          );
                        } else {
                          Navigator.of(context).pushNamed(
                            YogaClassDetailsScreen.routeName,
                            arguments: upcoming
                                .toBookingItem(
                                  participantName:
                                      home?.greetingName ?? 'Myself',
                                )
                                .yogaClass,
                          );
                        }
                      },
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(14.r),
                            child: _buildNetworkOrAsset(
                              upcoming.thumbnailUrl,
                              'assets/images/yoga_tree_pose.jpg',
                              width: 78.w,
                              height: 86.h,
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'UPCOMING SESSION',
                                  style: TextStyle(
                                    fontSize: 9.5.sp,
                                    fontWeight: FontWeight.w700,
                                    color: ZemyoraColors.forestGreen,
                                  ),
                                ),
                                SizedBox(height: 2.h),
                                Text(
                                  upcoming.title,
                                  style: TextStyle(
                                    fontSize: 14.5.sp,
                                    fontWeight: FontWeight.w700,
                                    color: ZemyoraColors.headingDark,
                                  ),
                                ),
                                Text(
                                  'with ${upcoming.instructorName}',
                                  style: TextStyle(
                                    fontSize: 11.5.sp,
                                    color: ZemyoraColors.mutedText,
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  '${upcoming.dateLabel} • ${upcoming.timeLabel}',
                                  style: TextStyle(
                                    fontSize: 11.5.sp,
                                    fontWeight: FontWeight.w600,
                                    color: ZemyoraColors.headingDark,
                                  ),
                                ),
                                Text(
                                  '${upcoming.durationLabel} • ${upcoming.level}',
                                  style: TextStyle(
                                    fontSize: 11.sp,
                                    color: ZemyoraColors.mutedText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  if (recommended.isNotEmpty) ...[
                    SizedBox(height: 18.h),
                    const ZemyoraSectionTitle(title: 'Recommended for you'),
                    SizedBox(height: 10.h),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: List.generate(
                        recommended.length > 3 ? 3 : recommended.length,
                        (i) {
                          final item = recommended[i];
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: i <
                                        (recommended.length > 3
                                                ? 3
                                                : recommended.length) -
                                            1
                                    ? 8.w
                                    : 0,
                              ),
                              child: _RecommendedCard(
                                title: item.title,
                                subtitle: item.subtitle,
                                thumbnailUrl: item.thumbnailUrl,
                                fallbackAsset:
                                    fallbackAssets[i % fallbackAssets.length],
                                onTap: () => _openRecommendedItem(item),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],

                  if (journey != null) ...[
                    SizedBox(height: 18.h),
                    const ZemyoraSectionTitle(title: 'Your wellness journey'),
                    SizedBox(height: 8.h),
                    ZemyoraCard(
                      padding: EdgeInsets.all(12.w),
                      onTap: () {
                        Navigator.of(context)
                            .pushNamed(MyProgrammeScreen.routeName);
                      },
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(14.r),
                            child: Image.asset(
                              'assets/images/yoga_lotus_seated.jpg',
                              width: 78.w,
                              height: 86.h,
                              fit: BoxFit.cover,
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${journey.totalDays}-DAY PROGRAMME',
                                  style: TextStyle(
                                    fontSize: 9.5.sp,
                                    fontWeight: FontWeight.w700,
                                    color: ZemyoraColors.forestGreen,
                                  ),
                                ),
                                SizedBox(height: 2.h),
                                Text(
                                  journey.title,
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w700,
                                    color: ZemyoraColors.headingDark,
                                  ),
                                ),
                                SizedBox(height: 6.h),
                                Row(
                                  children: [
                                    Expanded(
                                      child: ClipRRect(
                                        borderRadius:
                                            BorderRadius.circular(6.r),
                                        child: LinearProgressIndicator(
                                          value: journey.progress,
                                          minHeight: 5.h,
                                          backgroundColor:
                                              const Color(0xFFE3E8DC),
                                          color: ZemyoraColors.forestGreen,
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 8.w),
                                    Text(
                                      '${journey.currentDay} of ${journey.totalDays} days',
                                      style: TextStyle(
                                        fontSize: 11.sp,
                                        color: ZemyoraColors.mutedText,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  if (continueRec != null) ...[
                    SizedBox(height: 18.h),
                    ZemyoraSectionTitle(
                      title: 'Continue watching',
                      trailing: TextButton(
                        onPressed: () {
                          Navigator.of(context)
                              .pushNamed(YogaViewingHistoryScreen.routeName);
                        },
                        child: Text(
                          'View history',
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w700,
                            color: ZemyoraColors.forestGreen,
                          ),
                        ),
                      ),
                    ),
                    ZemyoraCard(
                      padding: EdgeInsets.all(12.w),
                      onTap: () {
                        Navigator.of(context).pushNamed(
                          YogaRecordingDetailsScreen.routeName,
                          arguments: continueRec,
                        );
                      },
                      child: Row(
                        children: [
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(14.r),
                                child: _buildNetworkOrAsset(
                                  continueRec.thumbnailUrl,
                                  'assets/images/yoga_side_stretch.jpg',
                                  width: 86.w,
                                  height: 64.h,
                                ),
                              ),
                              Container(
                                width: 30.w,
                                height: 30.w,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.play_arrow_rounded,
                                  size: 20.sp,
                                  color: ZemyoraColors.forestGreen,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  continueRec.title,
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w700,
                                    color: ZemyoraColors.headingDark,
                                  ),
                                ),
                                Text(
                                  continueRec.durationLabel,
                                  style: TextStyle(
                                    fontSize: 11.5.sp,
                                    color: ZemyoraColors.mutedText,
                                  ),
                                ),
                                SizedBox(height: 6.h),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(6.r),
                                  child: LinearProgressIndicator(
                                    value: continueRec.progress,
                                    minHeight: 5.h,
                                    backgroundColor: const Color(0xFFE3E8DC),
                                    color: ZemyoraColors.forestGreen,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  SizedBox(height: 18.h),
                  const ZemyoraSectionTitle(title: 'Make space for yourself'),
                  SizedBox(height: 8.h),
                  ZemyoraCard(
                    onTap: () {
                      Navigator.of(context)
                          .pushNamed(BreathingExercisesScreen.routeName);
                    },
                    child: Row(
                      children: [
                        Container(
                          width: 46.w,
                          height: 46.w,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE4ECD9),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'M',
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w700,
                              color: ZemyoraColors.forestGreen,
                            ),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'A mindful moment',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w700,
                                  color: ZemyoraColors.headingDark,
                                ),
                              ),
                              Text(
                                'Take 3 minutes to settle your breath',
                                style: TextStyle(
                                  fontSize: 11.5.sp,
                                  color: ZemyoraColors.mutedText,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                'Start breathing exercise',
                                style: TextStyle(
                                  fontSize: 11.5.sp,
                                  fontWeight: FontWeight.w700,
                                  color: ZemyoraColors.forestGreen,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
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

class _PracticeGridTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _PracticeGridTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ZemyoraCard(
      padding: EdgeInsets.all(12.w),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 36.w,
            height: 36.w,
            decoration: BoxDecoration(
              color: const Color(0xFFE4ECD9),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(icon, color: ZemyoraColors.forestGreen, size: 19.sp),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w700,
                    color: ZemyoraColors.headingDark,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5.sp,
                    color: ZemyoraColors.mutedText,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'Explore',
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w700,
                    color: ZemyoraColors.forestGreen,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecommendedCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String thumbnailUrl;
  final String fallbackAsset;
  final VoidCallback onTap;

  const _RecommendedCard({
    required this.title,
    required this.subtitle,
    required this.thumbnailUrl,
    required this.fallbackAsset,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fallback = Image.asset(
      fallbackAsset,
      height: 68.h,
      width: double.infinity,
      fit: BoxFit.cover,
    );
    return ZemyoraCard(
      padding: EdgeInsets.all(8.w),
      radius: 16.r,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: thumbnailUrl.isNotEmpty
                ? Image.network(
                    thumbnailUrl,
                    height: 68.h,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => fallback,
                  )
                : fallback,
          ),
          SizedBox(height: 8.h),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.5.sp,
              fontWeight: FontWeight.w700,
              color: ZemyoraColors.headingDark,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.sp,
              color: ZemyoraColors.mutedText,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            'Explore',
            style: TextStyle(
              fontSize: 10.5.sp,
              fontWeight: FontWeight.w700,
              color: ZemyoraColors.forestGreen,
            ),
          ),
        ],
      ),
    );
  }
}
