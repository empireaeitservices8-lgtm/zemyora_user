import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:video_player/video_player.dart';
import 'package:zemyora/features/yoga/model/yoga_booking_models.dart';
import 'package:zemyora/features/yoga/model/yoga_video_stream_model.dart';
import 'package:zemyora/features/yoga/repo/yoga_repo.dart';
import 'package:zemyora/features/yoga/view/my_yoga_classes_screen.dart';
import 'package:zemyora/features/yoga/view/yoga_recording_completed_screen.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Yoga Class Recording Player Screen in the Yoga feature.
/// Uses APIs: GET /api/v1/yoga/videos/{id}/stream/, POST /api/v1/yoga/videos/{id}/progress/.
class YogaClassRecordingPlayerScreen extends StatefulWidget {
  static const String routeName = '/yoga-class-recording-player';

  final YogaRecordedClassItem recording;

  const YogaClassRecordingPlayerScreen({
    super.key,
    required this.recording,
  });

  @override
  State<YogaClassRecordingPlayerScreen> createState() =>
      _YogaClassRecordingPlayerScreenState();
}

class _YogaClassRecordingPlayerScreenState
    extends State<YogaClassRecordingPlayerScreen> {
  final YogaRepo _repo = YogaRepo();
  VideoPlayerController? _videoController;
  YogaVideoStreamModel? _streamInfo;

  bool _playing = false;
  double _position = 0.0;
  int _durationSeconds = 2700;
  int _elapsedSeconds = 0;
  String _speed = '1x';
  bool _captions = false;
  bool _isLoadingStream = true;
  bool _isCompleting = false;
  String? _videoError;

  String get _videoId =>
      int.tryParse(widget.recording.id) != null ? widget.recording.id : '1';

  @override
  void initState() {
    super.initState();
    _loadStream();
  }

  /// Loads the recorded class video URL from GET /api/v1/yoga/videos/{id}/stream/ and initializes playback.
  Future<void> _loadStream() async {
    setState(() {
      _isLoadingStream = true;
      _videoError = null;
    });
    try {
      final stream = await _repo.getVideoStream(_videoId);
      if (!mounted) return;
      _streamInfo = stream;
      if (stream.durationSeconds > 0) {
        _durationSeconds = stream.durationSeconds;
      }

      final url = stream.resolvedStreamUrl;
      if (url.isNotEmpty) {
        await _initVideoPlayer(url);
      } else {
        setState(() => _videoError = 'Video stream URL is not available.');
      }
    } catch (e) {
      if (!mounted) return;
      final msg = ApiHelper.extractError(
        e,
        fallback: 'Unable to load class video.',
      );
      setState(() => _videoError = msg);
    } finally {
      if (mounted) setState(() => _isLoadingStream = false);
    }
  }

  /// Initializes the inline VideoPlayerController for the fetched MP4/HLS URL.
  Future<void> _initVideoPlayer(String url) async {
    final old = _videoController;
    old?.removeListener(_onVideoTick);
    await old?.dispose();

    final controller = VideoPlayerController.networkUrl(Uri.parse(url));
    _videoController = controller;
    controller.addListener(_onVideoTick);

    try {
      await controller.initialize();
      if (!mounted) return;
      final realDur = controller.value.duration.inSeconds;
      if (realDur > 0) {
        _durationSeconds = realDur;
      }
      await controller.play();
      setState(() {
        _playing = true;
        _videoError = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _videoError = 'Unable to play this video.');
    }
  }

  void _onVideoTick() {
    final c = _videoController;
    if (c == null || !mounted || !c.value.isInitialized) return;
    final durMs = c.value.duration.inMilliseconds;
    final posMs = c.value.position.inMilliseconds;
    final ratio = durMs > 0 ? (posMs / durMs).clamp(0.0, 1.0) : 0.0;
    final playing = c.value.isPlaying;
    final elapsedSec = c.value.position.inSeconds;

    if ((ratio - _position).abs() > 0.002 ||
        playing != _playing ||
        elapsedSec != _elapsedSeconds) {
      setState(() {
        _position = ratio;
        _playing = playing;
        _elapsedSeconds = elapsedSec;
      });
    }
  }

  Future<void> _togglePlayPause() async {
    final c = _videoController;
    if (c == null || !c.value.isInitialized) return;
    if (c.value.isPlaying) {
      await c.pause();
    } else {
      await c.play();
    }
  }

  Future<void> _seekBySeconds(int deltaSeconds) async {
    final c = _videoController;
    if (c == null || !c.value.isInitialized) return;
    final target = c.value.position + Duration(seconds: deltaSeconds);
    final clamped = target < Duration.zero
        ? Duration.zero
        : (target > c.value.duration ? c.value.duration : target);
    await c.seekTo(clamped);
  }

  Future<void> _seekToRatio(double ratio) async {
    final c = _videoController;
    setState(() => _position = ratio);
    if (c != null && c.value.isInitialized) {
      final targetMs = (ratio * c.value.duration.inMilliseconds).round();
      await c.seekTo(Duration(milliseconds: targetMs));
    }
  }

  Future<void> _cycleSpeed() async {
    final nextLabel = _speed == '1x'
        ? '1.25x'
        : (_speed == '1.25x' ? '1.5x' : '1x');
    final nextRate = nextLabel == '1.25x'
        ? 1.25
        : (nextLabel == '1.5x' ? 1.5 : 1.0);
    setState(() => _speed = nextLabel);
    final c = _videoController;
    if (c != null && c.value.isInitialized) {
      await c.setPlaybackSpeed(nextRate);
    }
  }

  /// Marks practice completed via POST /api/v1/yoga/videos/{id}/progress/ and opens the completion screen.
  Future<void> _completePractice() async {
    if (_isCompleting) return;
    await _videoController?.pause();
    setState(() => _isCompleting = true);
    try {
      final watched = _durationSeconds > 0
          ? _durationSeconds
          : (_elapsedSeconds > 0 ? _elapsedSeconds : 2700);
      await _repo.updateVideoProgress(
        videoId: _videoId,
        watchedSeconds: watched,
        completed: true,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(duration: const Duration(seconds: 1), 
            backgroundColor: Color(0xFF233B2C),
            content: Row(
              children: [
                Icon(
                  Icons.check_circle_rounded,
                  color: Color(0xFFB7E4C7),
                  size: 20,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Practice marked as completed',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      Navigator.of(context).pushReplacementNamed(
        YogaRecordingCompletedScreen.routeName,
        arguments: widget.recording,
      );
    } catch (e) {
      if (!mounted) return;
      final msg = ApiHelper.extractError(
        e,
        fallback: 'Unable to save practice progress.',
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
    } finally {
      if (mounted) setState(() => _isCompleting = false);
    }
  }

  String _formatSeconds(int totalSeconds) {
    final mins = totalSeconds ~/ 60;
    final secs = totalSeconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _videoController?.removeListener(_onVideoTick);
    _videoController?.dispose();
    super.dispose();
  }

  Widget _buildVideoSurface() {
    final c = _videoController;
    if (c != null && c.value.isInitialized) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(22.r),
        child: Container(
          height: 240.h,
          width: double.infinity,
          color: Colors.black,
          child: Stack(
            alignment: Alignment.center,
            children: [
              AspectRatio(
                aspectRatio: c.value.aspectRatio > 0
                    ? c.value.aspectRatio
                    : 16 / 9,
                child: VideoPlayer(c),
              ),
              if (c.value.isBuffering)
                const CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              Positioned.fill(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: _togglePlayPause,
                    child: AnimatedOpacity(
                      opacity: _playing ? 0.0 : 1.0,
                      duration: const Duration(milliseconds: 200),
                      child: Container(
                        color: Colors.black.withValues(alpha: 0.25),
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.play_circle_fill_rounded,
                          size: 62.sp,
                          color: Colors.white.withValues(alpha: 0.92),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      height: 240.h,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22.r),
        gradient: const LinearGradient(
          colors: [Color(0xFF425E4A), Color(0xFF7D9C83)],
        ),
      ),
      child: Center(
        child: _videoError != null
            ? Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.videocam_off_outlined,
                      size: 40.sp,
                      color: Colors.white,
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      _videoError!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    TextButton(
                      onPressed: _loadStream,
                      child: const Text(
                        'Retry',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            : Icon(
                Icons.self_improvement_rounded,
                size: 84.sp,
                color: Colors.white,
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final durationMinutes = _durationSeconds > 0
        ? '${(_durationSeconds / 60).round()} min'
        : widget.recording.durationLabel;

    return Scaffold(
      body: ZemyoraLoadingOverlay(
        isLoading: _isLoadingStream || _isCompleting,
        child: ZemyoraBackground(
          child: SafeArea(
            child: Column(
              children: [
                const ZemyoraPageHeader(title: 'Class recording'),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                    children: [
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: ZemyoraStatusPill(label: 'Recorded class'),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        widget.recording.title,
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w800,
                          color: ZemyoraColors.headingDark,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        '${widget.recording.instructor} • $durationMinutes',
                        style: TextStyle(
                          fontSize: 12.5.sp,
                          color: ZemyoraColors.mutedText,
                        ),
                      ),
                      SizedBox(height: 14.h),
                      _buildVideoSurface(),
                      SizedBox(height: 14.h),
                      ZemyoraCard(
                        child: Column(
                          children: [
                            Slider(
                              value: _position.clamp(0.0, 1.0),
                              activeColor: ZemyoraColors.forestGreen,
                              onChanged: _seekToRatio,
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12.w),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _formatSeconds(_elapsedSeconds),
                                    style: TextStyle(
                                      fontSize: 11.5.sp,
                                      color: ZemyoraColors.mutedText,
                                    ),
                                  ),
                                  Text(
                                    _formatSeconds(_durationSeconds),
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
                                  icon: const Icon(Icons.replay_10_rounded),
                                  onPressed: () => _seekBySeconds(-10),
                                ),
                                SizedBox(width: 12.w),
                                FloatingActionButton.small(
                                  elevation: 0,
                                  backgroundColor: ZemyoraColors.forestGreen,
                                  foregroundColor: Colors.white,
                                  onPressed: _togglePlayPause,
                                  child: Icon(
                                    _playing
                                        ? Icons.pause_rounded
                                        : Icons.play_arrow_rounded,
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                IconButton(
                                  icon: const Icon(Icons.forward_10_rounded),
                                  onPressed: () => _seekBySeconds(10),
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
                              label: 'Speed $_speed',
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
                        label: _isCompleting
                            ? 'Completing...'
                            : 'Complete practice',
                        onPressed: _isCompleting ? () {} : _completePractice,
                      ),
                      SizedBox(height: 10.h),
                      ZemyoraOutlinedButton(
                        label: 'Back to my classes',
                        onPressed: () {
                          Navigator.of(context).pushNamedAndRemoveUntil(
                            MyYogaClassesScreen.routeName,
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
