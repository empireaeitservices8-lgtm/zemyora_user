import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:video_player/video_player.dart';
import 'package:zemyora/features/meditation/model/meditation_models.dart';
import 'package:zemyora/features/meditation/view/meditation_practice_completed_screen.dart';
import 'package:zemyora/features/meditation/view/recorded_meditation_screen.dart';
import 'package:zemyora/features/yoga/repo/yoga_repo.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Meditation Player Screen in the Meditation feature.
/// Uses APIs: GET /api/v1/yoga/videos/{id}/stream/, POST /api/v1/yoga/videos/{id}/progress/.
class MeditationPlayerScreen extends StatefulWidget {
  static const String routeName = '/meditation-player';

  final MeditationRecordedItem recording;

  const MeditationPlayerScreen({
    super.key,
    required this.recording,
  });

  @override
  State<MeditationPlayerScreen> createState() => _MeditationPlayerScreenState();
}

class _MeditationPlayerScreenState extends State<MeditationPlayerScreen> {
  final YogaRepo _repo = YogaRepo();

  VideoPlayerController? _controller;
  bool _isLoadingStream = true;
  bool _isCompleting = false;
  bool _isVideoReady = false;
  String? _videoError;

  double _playbackSpeed = 1.0;
  bool _captions = false;
  int _durationSeconds = 600;

  String get _videoId {
    final parsed = int.tryParse(widget.recording.id);
    return parsed != null ? parsed.toString() : '1';
  }

  @override
  void initState() {
    super.initState();
    _durationSeconds = widget.recording.durationSeconds > 0
        ? widget.recording.durationSeconds
        : 600;
    _loadStream();
  }

  @override
  void dispose() {
    _controller?.removeListener(_onVideoTick);
    _controller?.dispose();
    super.dispose();
  }

  void _onVideoTick() {
    if (mounted) setState(() {});
  }

  /// Fetches stream URL via GET /api/v1/yoga/videos/{id}/stream/ and initializes the player.
  Future<void> _loadStream() async {
    setState(() {
      _isLoadingStream = true;
      _videoError = null;
    });
    try {
      final stream = await _repo.getVideoStream(_videoId);
      if (!mounted) return;
      if (stream.durationSeconds > 0) {
        _durationSeconds = stream.durationSeconds;
      }
      final url = stream.resolvedStreamUrl.isNotEmpty
          ? stream.resolvedStreamUrl
          : widget.recording.videoUrl;
      if (url.isEmpty) {
        setState(() => _videoError = 'Video stream URL is unavailable.');
        return;
      }
      await _initVideoController(url);
    } catch (e) {
      if (!mounted) return;
      if (widget.recording.videoUrl.isNotEmpty) {
        await _initVideoController(widget.recording.videoUrl);
      } else {
        setState(() {
          _videoError = ApiHelper.extractError(
            e,
            fallback: 'Unable to load meditation video.',
          );
        });
      }
    } finally {
      if (mounted) setState(() => _isLoadingStream = false);
    }
  }

  Future<void> _initVideoController(String url) async {
    try {
      final ctrl = VideoPlayerController.networkUrl(Uri.parse(url));
      await ctrl.initialize();
      if (!mounted) {
        await ctrl.dispose();
        return;
      }
      ctrl.addListener(_onVideoTick);
      await ctrl.setPlaybackSpeed(_playbackSpeed);
      await ctrl.play();
      setState(() {
        _controller = ctrl;
        _isVideoReady = true;
        if (ctrl.value.duration.inSeconds > 0) {
          _durationSeconds = ctrl.value.duration.inSeconds;
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _videoError = 'Unable to play this video stream.');
    }
  }

  /// Marks practice completed via POST /api/v1/yoga/videos/{id}/progress/.
  Future<void> _completePractice() async {
    if (_isCompleting) return;
    _controller?.pause();
    setState(() => _isCompleting = true);
    try {
      final watchedSec = _durationSeconds > 0
          ? _durationSeconds
          : (_controller?.value.position.inSeconds ?? 600);
      await _repo.updateVideoProgress(
        videoId: _videoId,
        watchedSeconds: watchedSec,
        completed: true,
      );
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(
        MeditationPracticeCompletedScreen.routeName,
        arguments: widget.recording,
      );
    } catch (e) {
      if (!mounted) return;
      final msg = ApiHelper.extractError(
        e,
        fallback: 'Unable to save progress. Please try again.',
      );
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF9E2A2B),
            duration: const Duration(seconds: 3),
            content: Text(
              msg,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
    } finally {
      if (mounted) setState(() => _isCompleting = false);
    }
  }

  void _seekRelative(int seconds) {
    final ctrl = _controller;
    if (ctrl == null || !_isVideoReady) return;
    final target = ctrl.value.position + Duration(seconds: seconds);
    final maxDur = ctrl.value.duration;
    if (target < Duration.zero) {
      ctrl.seekTo(Duration.zero);
    } else if (target > maxDur) {
      ctrl.seekTo(maxDur);
    } else {
      ctrl.seekTo(target);
    }
  }

  void _togglePlayPause() {
    final ctrl = _controller;
    if (ctrl == null || !_isVideoReady) return;
    if (ctrl.value.isPlaying) {
      ctrl.pause();
    } else {
      ctrl.play();
    }
    setState(() {});
  }

  void _cycleSpeed() {
    final next = _playbackSpeed == 1.0
        ? 1.25
        : (_playbackSpeed == 1.25 ? 1.5 : 1.0);
    setState(() => _playbackSpeed = next);
    _controller?.setPlaybackSpeed(next);
  }

  String _formatDuration(Duration d) {
    final mins = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final secs = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    final hrs = d.inHours;
    return hrs > 0 ? '$hrs:$mins:$secs' : '$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = _controller;
    final isPlaying = ctrl?.value.isPlaying ?? false;
    final position = ctrl?.value.position ?? Duration.zero;
    final total = (ctrl != null && ctrl.value.duration.inSeconds > 0)
        ? ctrl.value.duration
        : Duration(seconds: _durationSeconds);
    final sliderValue = total.inMilliseconds > 0
        ? (position.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0)
        : 0.0;
    final speedLabel = _playbackSpeed == 1.0
        ? '1x'
        : '${_playbackSpeed}x';

    return Scaffold(
      body: ZemyoraLoadingOverlay(
        isLoading: _isLoadingStream || _isCompleting,
        child: ZemyoraBackground(
          child: SafeArea(
            child: Column(
              children: [
                const ZemyoraPageHeader(title: 'Meditation player'),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                    children: [
                      Text(
                        widget.recording.title,
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w800,
                          color: ZemyoraColors.headingDark,
                        ),
                      ),
                      Text(
                        '${widget.recording.instructor} • ${widget.recording.durationLabel}',
                        style: TextStyle(
                          fontSize: 12.5.sp,
                          color: ZemyoraColors.mutedText,
                        ),
                      ),
                      SizedBox(height: 14.h),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(22.r),
                        child: Container(
                          height: 240.h,
                          width: double.infinity,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFF425E4A), Color(0xFF7D9C83)],
                            ),
                          ),
                          child: _isVideoReady && ctrl != null
                              ? Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    SizedBox.expand(
                                      child: FittedBox(
                                        fit: BoxFit.cover,
                                        child: SizedBox(
                                          width: ctrl.value.size.width,
                                          height: ctrl.value.size.height,
                                          child: VideoPlayer(ctrl),
                                        ),
                                      ),
                                    ),
                                    if (ctrl.value.isBuffering)
                                      const CircularProgressIndicator(
                                        color: Colors.white,
                                      ),
                                    if (_captions)
                                      Positioned(
                                        left: 14.w,
                                        right: 14.w,
                                        bottom: 12.h,
                                        child: Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 12.w,
                                            vertical: 6.h,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.black
                                                .withValues(alpha: 0.62),
                                            borderRadius:
                                                BorderRadius.circular(10.r),
                                          ),
                                          child: Text(
                                            'Breathe in gently and soften your shoulders.',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontSize: 12.sp,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                )
                              : Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.spa_rounded,
                                        size: 64.sp,
                                        color: Colors.white,
                                      ),
                                      if (_videoError != null) ...[
                                        SizedBox(height: 8.h),
                                        Padding(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 16.w,
                                          ),
                                          child: Text(
                                            _videoError!,
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontSize: 12.sp,
                                              color: Colors.white
                                                  .withValues(alpha: 0.9),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                        ),
                      ),
                      SizedBox(height: 14.h),
                      ZemyoraCard(
                        child: Column(
                          children: [
                            Slider(
                              value: sliderValue,
                              activeColor: ZemyoraColors.forestGreen,
                              inactiveColor: const Color(0xFFDCE4D4),
                              onChanged: (v) {
                                if (ctrl != null && _isVideoReady) {
                                  final ms =
                                      (v * total.inMilliseconds).round();
                                  ctrl.seekTo(Duration(milliseconds: ms));
                                }
                              },
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12.w),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _formatDuration(position),
                                    style: TextStyle(
                                      fontSize: 11.5.sp,
                                      color: ZemyoraColors.mutedText,
                                    ),
                                  ),
                                  Text(
                                    _formatDuration(total),
                                    style: TextStyle(
                                      fontSize: 11.5.sp,
                                      color: ZemyoraColors.mutedText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.replay_10_rounded,
                                    color: ZemyoraColors.headingDark,
                                  ),
                                  onPressed: () => _seekRelative(-10),
                                ),
                                SizedBox(width: 12.w),
                                FloatingActionButton.small(
                                  elevation: 0,
                                  backgroundColor: ZemyoraColors.forestGreen,
                                  foregroundColor: Colors.white,
                                  onPressed: _togglePlayPause,
                                  child: Icon(
                                    isPlaying
                                        ? Icons.pause_rounded
                                        : Icons.play_arrow_rounded,
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                IconButton(
                                  icon: const Icon(
                                    Icons.forward_10_rounded,
                                    color: ZemyoraColors.headingDark,
                                  ),
                                  onPressed: () => _seekRelative(10),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Row(
                        children: [
                          Expanded(
                            child: ZemyoraOutlinedButton(
                              label: 'Speed $speedLabel',
                              onPressed: _cycleSpeed,
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: ZemyoraOutlinedButton(
                              label: _captions ? 'Captions: On' : 'Captions',
                              onPressed: () =>
                                  setState(() => _captions = !_captions),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 14.h),
                      ZemyoraPrimaryButton(
                        label: 'Complete practice',
                        onPressed: _isCompleting ? null : _completePractice,
                      ),
                      SizedBox(height: 10.h),
                      ZemyoraOutlinedButton(
                        label: 'Back to recordings',
                        onPressed: () {
                          Navigator.of(context).pushNamedAndRemoveUntil(
                            RecordedMeditationScreen.routeName,
                            (route) => route.isFirst,
                          );
                        },
                      ),
                    ],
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
