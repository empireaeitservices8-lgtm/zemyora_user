import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/yoga/model/yoga_booking_models.dart';
import 'package:zemyora/features/yoga/repo/yoga_repo.dart';
import 'package:zemyora/features/yoga/view/yoga_class_recording_player_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Yoga Recording Details Screen in the Yoga feature.
/// Uses APIs: GET /api/v1/yoga/videos/{id}/.
class YogaRecordingDetailsScreen extends StatefulWidget {
  static const String routeName = '/yoga-recording-details';

  final YogaRecordedClassItem recording;

  const YogaRecordingDetailsScreen({
    super.key,
    required this.recording,
  });

  @override
  State<YogaRecordingDetailsScreen> createState() =>
      _YogaRecordingDetailsScreenState();
}

class _YogaRecordingDetailsScreenState
    extends State<YogaRecordingDetailsScreen> {
  final YogaRepo _repo = YogaRepo();
  late YogaRecordedClassItem _recording;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _recording = widget.recording;
    _loadDetail();
  }

  /// Fetches the latest recording details & progress via GET /api/v1/yoga/videos/{id}/.
  Future<void> _loadDetail() async {
    final id = _recording.id;
    if (int.tryParse(id) == null) return;

    setState(() => _isLoading = true);
    try {
      final fresh = await _repo.getRecordedVideoDetail(id);
      if (!mounted) return;
      setState(() => _recording = fresh);
    } catch (_) {
      // Keep the passed recording data if refresh fails.
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _openPlayer() async {
    await Navigator.of(context).pushNamed(
      YogaClassRecordingPlayerScreen.routeName,
      arguments: _recording,
    );
    if (mounted) _loadDetail();
  }

  @override
  Widget build(BuildContext context) {
    final recording = _recording;
    final pct = (recording.progress * 100).round();

    return Scaffold(
      body: ZemyoraLoadingOverlay(
        isLoading: _isLoading,
        child: ZemyoraBackground(
          child: SafeArea(
            child: Column(
              children: [
                const ZemyoraPageHeader(title: 'Recording details'),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                    children: [
                      GestureDetector(
                        onTap: _openPlayer,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(22.r),
                          child: SizedBox(
                            height: 190.h,
                            width: double.infinity,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Container(
                                  decoration: const BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Color(0xFF4B6D56),
                                        Color(0xFF83A486),
                                      ],
                                    ),
                                  ),
                                ),
                                if (recording.thumbnailUrl.isNotEmpty)
                                  Image.network(
                                    recording.thumbnailUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        const SizedBox.shrink(),
                                  ),
                                Center(
                                  child: Icon(
                                    Icons.play_circle_fill_rounded,
                                    size: 62.sp,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        recording.title,
                        style: TextStyle(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.w800,
                          color: ZemyoraColors.headingDark,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        '${recording.durationLabel} • ${recording.level}',
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: ZemyoraColors.mutedText,
                        ),
                      ),
                      SizedBox(height: 14.h),
                      ZemyoraCard(
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 20.r,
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
                                    recording.instructor,
                                    style: TextStyle(
                                      fontSize: 14.5.sp,
                                      fontWeight: FontWeight.w700,
                                      color: ZemyoraColors.headingDark,
                                    ),
                                  ),
                                  Text(
                                    'Yoga instructor',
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
                      const ZemyoraSectionTitle(title: 'About this class'),
                      SizedBox(height: 8.h),
                      Text(
                        recording.description,
                        style: TextStyle(
                          fontSize: 13.5.sp,
                          height: 1.45,
                          color: ZemyoraColors.bodyDark,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      ZemyoraCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Your progress',
                                  style: TextStyle(
                                    fontSize: 13.5.sp,
                                    fontWeight: FontWeight.w700,
                                    color: ZemyoraColors.headingDark,
                                  ),
                                ),
                                Text(
                                  '$pct%',
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w700,
                                    color: ZemyoraColors.forestGreen,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 8.h),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6.r),
                              child: LinearProgressIndicator(
                                value: recording.progress,
                                minHeight: 6.h,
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
                Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                  child: ZemyoraPrimaryButton(
                    label: recording.progress > 0 && recording.progress < 1
                        ? 'Resume recording'
                        : 'Start recording',
                    onPressed: _openPlayer,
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
