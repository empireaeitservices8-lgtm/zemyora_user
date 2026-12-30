import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/meditation/model/meditation_models.dart';
import 'package:zemyora/features/meditation/repo/meditation_repo.dart';
import 'package:zemyora/features/meditation/view/book_meditation_screen.dart';
import 'package:zemyora/features/yoga/view/instructor_profile_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Meditation Session Details Screen in the Meditation feature.
/// Uses APIs: GET /api/v1/yoga/live-sessions/{id}/.
class MeditationSessionDetailsScreen extends StatefulWidget {
  static const String routeName = '/meditation-session-details';

  final MeditationLiveSessionItem session;

  const MeditationSessionDetailsScreen({
    super.key,
    required this.session,
  });

  @override
  State<MeditationSessionDetailsScreen> createState() =>
      _MeditationSessionDetailsScreenState();
}

class _MeditationSessionDetailsScreenState
    extends State<MeditationSessionDetailsScreen> {
  final MeditationRepo _repo = MeditationRepo();
  late MeditationLiveSessionItem _session;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _session = widget.session;
    _loadDetail();
  }

  /// Fetches full live meditation session details via GET /api/v1/yoga/live-sessions/{id}/.
  Future<void> _loadDetail() async {
    if (int.tryParse(_session.id) == null) return;
    setState(() => _isLoading = true);
    try {
      final fresh = await _repo.getLiveMeditationSessionDetail(_session.id);
      if (!mounted) return;
      setState(() => _session = fresh);
    } catch (_) {
      // Keep initial session data if refresh fails.
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = _session;

    return Scaffold(
      body: ZemyoraLoadingOverlay(
        isLoading: _isLoading,
        child: ZemyoraBackground(
          child: SafeArea(
            child: Column(
              children: [
                const ZemyoraPageHeader(title: 'Session details'),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                    children: [
                      Container(
                        height: 185.h,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22.r),
                          gradient: const LinearGradient(
                            colors: [Color(0xFF4B6D56), Color(0xFF83A486)],
                          ),
                        ),
                        padding: EdgeInsets.all(16.w),
                        child: Stack(
                          children: [
                            const Positioned(
                              top: 0,
                              left: 0,
                              child: ZemyoraStatusPill(label: 'Live group'),
                            ),
                            Center(
                              child: Icon(
                                Icons.spa_rounded,
                                size: 72.sp,
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        session.title,
                        style: TextStyle(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.w800,
                          color: ZemyoraColors.headingDark,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        '${session.durationLabel} • ${session.level} • Live online',
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: ZemyoraColors.mutedText,
                        ),
                      ),
                      SizedBox(height: 14.h),
                      ZemyoraCard(
                        onTap: () {
                          Navigator.of(context).pushNamed(
                            InstructorProfileScreen.routeName,
                            arguments: session.instructor,
                          );
                        },
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 22.r,
                              backgroundColor: const Color(0xFFE9EEDF),
                              child: const Icon(
                                Icons.person_rounded,
                                color: ZemyoraColors.forestGreen,
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    session.instructor,
                                    style: TextStyle(
                                      fontSize: 14.5.sp,
                                      fontWeight: FontWeight.w700,
                                      color: ZemyoraColors.headingDark,
                                    ),
                                  ),
                                  Text(
                                    'Meditation instructor',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      color: ZemyoraColors.mutedText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const ZemyoraStatusPill(label: 'Profile'),
                          ],
                        ),
                      ),
                      SizedBox(height: 16.h),
                      const ZemyoraSectionTitle(title: 'About this session'),
                      SizedBox(height: 8.h),
                      Text(
                        session.description,
                        style: TextStyle(
                          fontSize: 13.5.sp,
                          height: 1.45,
                          color: ZemyoraColors.bodyDark,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      ZemyoraCard(
                        child: Column(
                          children: [
                            ZemyoraInfoRow(
                              label: 'Schedule',
                              value:
                                  '${session.dateLabel} • ${session.timeLabel}',
                            ),
                            const Divider(color: Color(0xFFE3E8DC)),
                            ZemyoraInfoRow(
                              label: 'Session fee',
                              value: '₹${session.feeInr}',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                  child: ZemyoraPrimaryButton(
                    label: 'Book session',
                    onPressed: () {
                      Navigator.of(context).pushNamed(
                        BookMeditationScreen.routeName,
                        arguments: session,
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
