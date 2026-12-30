import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/meditation/model/meditation_models.dart';
import 'package:zemyora/features/meditation/repo/meditation_repo.dart';
import 'package:zemyora/features/meditation/view/live_meditation_screen.dart';
import 'package:zemyora/features/meditation/view/meditation_recording_details_screen.dart';
import 'package:zemyora/features/meditation/view/meditation_session_details_screen.dart';
import 'package:zemyora/features/meditation/view/meditation_viewing_history_screen.dart';
import 'package:zemyora/features/meditation/view/my_meditation_sessions_screen.dart';
import 'package:zemyora/features/meditation/view/recorded_meditation_screen.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Meditation Home Screen in the Meditation feature.
/// Uses APIs: GET /api/v1/yoga/meditation/home/.
class MeditationHomeScreen extends StatefulWidget {
  static const String routeName = '/meditation-home';

  const MeditationHomeScreen({super.key});

  @override
  State<MeditationHomeScreen> createState() => _MeditationHomeScreenState();
}

class _MeditationHomeScreenState extends State<MeditationHomeScreen> {
  final MeditationRepo _repo = MeditationRepo();

  MeditationHomeResponse? _homeData;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadHome();
  }

  /// Fetches next session and recommended meditations via GET /api/v1/yoga/meditation/home/.
  Future<void> _loadHome() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final data = await _repo.getMeditationHome();
      if (!mounted) return;
      setState(() => _homeData = data);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = ApiHelper.extractError(
          e,
          fallback: 'Unable to load meditation home.',
        );
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _buildThumbnail(
    String url, {
    required double width,
    required double height,
    required double radius,
  }) {
    final fallback = Image.asset(
      'assets/images/yoga_lotus_seated.jpg',
      width: width,
      height: height,
      fit: BoxFit.cover,
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: url.isNotEmpty
          ? Image.network(
              url,
              width: width,
              height: height,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => fallback,
            )
          : fallback,
    );
  }

  @override
  Widget build(BuildContext context) {
    final nextSession = _homeData?.nextSession;
    final recommendedList = _homeData?.recommendedForYou ?? const [];
    final compactDate = nextSession != null
        ? nextSession.dateLabel.replaceFirst(RegExp(r'\s+\d{4}$'), '')
        : '';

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
              child: RefreshIndicator(
                color: ZemyoraColors.forestGreen,
                onRefresh: _loadHome,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: EdgeInsets.fromLTRB(20.w, 30.spMin, 20.w, 28.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top header bar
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
                              'Meditation',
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

                      // Hero banner with floating dark green caption card
                      ClipRRect(
                        borderRadius: BorderRadius.circular(24.r),
                        child: SizedBox(
                          width: double.infinity,
                          height: 228.h,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.asset(
                                'assets/images/get_started_hero.jpg',
                                fit: BoxFit.cover,
                                alignment: const Alignment(0, -0.35),
                              ),
                              Positioned(
                                left: 10.w,
                                right: 10.w,
                                bottom: 10.h,
                                child: Container(
                                  padding: EdgeInsets.fromLTRB(
                                    14.w,
                                    12.h,
                                    12.w,
                                    12.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF284132)
                                        .withValues(alpha: 0.94),
                                    borderRadius: BorderRadius.circular(18.r),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'Find a moment of calm.',
                                        style: TextStyle(
                                          fontSize: 18.sp,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white,
                                          letterSpacing: -0.3,
                                        ),
                                      ),
                                      SizedBox(height: 8.h),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              'Live and recorded guided meditation',
                                              style: TextStyle(
                                                fontSize: 11.sp,
                                                fontWeight: FontWeight.w400,
                                                color: Colors.white
                                                    .withValues(alpha: 0.84),
                                              ),
                                            ),
                                          ),
                                          SizedBox(width: 8.w),
                                          Material(
                                            color: const Color(0xFFEEF3DF),
                                            borderRadius:
                                                BorderRadius.circular(20.r),
                                            child: InkWell(
                                              onTap: () {
                                                Navigator.of(context).pushNamed(
                                                  MyMeditationSessionsScreen
                                                      .routeName,
                                                );
                                              },
                                              borderRadius:
                                                  BorderRadius.circular(20.r),
                                              child: Padding(
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: 14.w,
                                                  vertical: 6.h,
                                                ),
                                                child: Text(
                                                  'My Meditation',
                                                  style: TextStyle(
                                                    fontSize: 11.sp,
                                                    fontWeight: FontWeight.w700,
                                                    color: ZemyoraColors
                                                        .headingDark,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 22.h),

                      // Choose your practice
                      Text(
                        'Choose your practice',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w800,
                          color: ZemyoraColors.headingDark,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Row(
                        children: [
                          Expanded(
                            child: _PracticeOptionCard(
                              icon: Icons.calendar_today_outlined,
                              title: 'Live meditation',
                              subtitle: 'Guided sessions',
                              onTap: () {
                                Navigator.of(context)
                                    .pushNamed(LiveMeditationScreen.routeName);
                              },
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: _PracticeOptionCard(
                              icon: Icons.play_arrow_outlined,
                              title: 'Recorded sessions',
                              subtitle: 'Anytime meditation',
                              onTap: () {
                                Navigator.of(context).pushNamed(
                                  RecordedMeditationScreen.routeName,
                                );
                              },
                            ),
                          ),
                        ],
                      ),

                      if (_errorMessage != null && _homeData == null) ...[
                        SizedBox(height: 18.h),
                        _FrostedMeditationCard(
                          onTap: _loadHome,
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _errorMessage!,
                                  style: TextStyle(
                                    fontSize: 12.5.sp,
                                    color: ZemyoraColors.headingDark,
                                  ),
                                ),
                              ),
                              Text(
                                'Retry',
                                style: TextStyle(
                                  fontSize: 12.5.sp,
                                  fontWeight: FontWeight.w700,
                                  color: ZemyoraColors.forestGreen,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      if (nextSession != null) ...[
                        SizedBox(height: 22.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Your next session',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w800,
                                color: ZemyoraColors.headingDark,
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                Navigator.of(context).pushNamed(
                                  MyMeditationSessionsScreen.routeName,
                                );
                              },
                              behavior: HitTestBehavior.opaque,
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 4.h),
                                child: Text(
                                  'My sessions',
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w700,
                                    color: ZemyoraColors.forestGreen,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12.h),
                        _FrostedMeditationCard(
                          onTap: () {
                            Navigator.of(context).pushNamed(
                              MeditationSessionDetailsScreen.routeName,
                              arguments: nextSession,
                            );
                          },
                          child: Row(
                            children: [
                              _buildThumbnail(
                                nextSession.thumbnailUrl,
                                width: 86.w,
                                height: 86.w,
                                radius: 16.r,
                              ),
                              SizedBox(width: 14.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      nextSession.title,
                                      style: TextStyle(
                                        fontSize: 15.sp,
                                        fontWeight: FontWeight.w700,
                                        color: ZemyoraColors.headingDark,
                                      ),
                                    ),
                                    SizedBox(height: 4.h),
                                    Text(
                                      '${nextSession.instructor} · ${nextSession.durationLabel}',
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: ZemyoraColors.mutedText,
                                      ),
                                    ),
                                    SizedBox(height: 6.h),
                                    Text(
                                      '$compactDate · ${nextSession.timeLabel}',
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        fontWeight: FontWeight.w700,
                                        color: ZemyoraColors.headingDark,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      if (recommendedList.isNotEmpty) ...[
                        SizedBox(height: 22.h),
                        Text(
                          'Recommended for you',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w800,
                            color: ZemyoraColors.headingDark,
                          ),
                        ),
                        SizedBox(height: 12.h),
                        ...recommendedList.map(
                          (recommended) => Padding(
                            padding: EdgeInsets.only(bottom: 10.h),
                            child: _FrostedMeditationCard(
                              onTap: () {
                                Navigator.of(context).pushNamed(
                                  MeditationRecordingDetailsScreen.routeName,
                                  arguments: recommended,
                                );
                              },
                              child: Row(
                                children: [
                                  _buildThumbnail(
                                    recommended.thumbnailUrl,
                                    width: 78.w,
                                    height: 62.h,
                                    radius: 14.r,
                                  ),
                                  SizedBox(width: 14.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          recommended.title,
                                          style: TextStyle(
                                            fontSize: 14.5.sp,
                                            fontWeight: FontWeight.w700,
                                            color: ZemyoraColors.headingDark,
                                          ),
                                        ),
                                        SizedBox(height: 4.h),
                                        Text(
                                          '${recommended.durationLabel} · Recorded meditation',
                                          style: TextStyle(
                                            fontSize: 11.5.sp,
                                            color: ZemyoraColors.mutedText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: 8.w),
                                  Container(
                                    width: 38.w,
                                    height: 38.w,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color:
                                          Colors.white.withValues(alpha: 0.94),
                                      border: Border.all(
                                        color: const Color(0xFFE6EBE0),
                                        width: 1,
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: Icon(
                                      Icons.play_arrow_outlined,
                                      size: 20.sp,
                                      color: ZemyoraColors.headingDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                      SizedBox(height: 22.h),

                      // Viewing history link
                      Center(
                        child: GestureDetector(
                          onTap: () {
                            Navigator.of(context).pushNamed(
                              MeditationViewingHistoryScreen.routeName,
                            );
                          },
                          behavior: HitTestBehavior.opaque,
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 14.w,
                              vertical: 6.h,
                            ),
                            child: Text(
                              'Viewing history',
                              style: TextStyle(
                                fontSize: 12.5.sp,
                                fontWeight: FontWeight.w700,
                                color: ZemyoraColors.forestGreen,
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
        ),
      ),
    );
  }
}

class _PracticeOptionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _PracticeOptionCard({
    required this.icon,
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
          padding: EdgeInsets.all(15.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.92),
              width: 1.1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36.w,
                height: 36.w,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFE2ECD6),
                ),
                alignment: Alignment.center,
                child: Icon(
                  icon,
                  color: ZemyoraColors.forestGreen,
                  size: 18.sp,
                ),
              ),
              SizedBox(height: 14.h),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5.sp,
                  fontWeight: FontWeight.w700,
                  color: ZemyoraColors.headingDark,
                ),
              ),
              SizedBox(height: 3.h),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5.sp,
                  color: ZemyoraColors.mutedText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FrostedMeditationCard extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;

  const _FrostedMeditationCard({
    required this.child,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFFAF9F4).withValues(alpha: 0.90),
      borderRadius: BorderRadius.circular(22.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22.r),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22.r),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.92),
              width: 1.1,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
