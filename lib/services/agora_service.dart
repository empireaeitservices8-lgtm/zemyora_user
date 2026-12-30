import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

/// Central Agora configuration.
/// Pass `--dart-define=AGORA_APP_ID=<your_app_id>` at build time, replace
/// [defaultAppId], or supply `appId` dynamically from your backend join response.
class AgoraConfig {
  static const String defaultAppId = String.fromEnvironment(
    'AGORA_APP_ID',
    defaultValue: '634c6bb4217641809b1c821b1f70b580',
  );
}

/// Reusable Agora RTC service for live video consultations, audio consultations,
/// live yoga sessions, and live meditation sessions.
class AgoraCallService extends ChangeNotifier {
  RtcEngine? _engine;
  String _channelId = '';
  bool _isInitialized = false;
  bool _localUserJoined = false;
  bool _isMuted = false;
  bool _isCameraOff = false;
  bool _isSpeakerOn = true;
  String? _errorMessage;
  final Set<int> _remoteUids = {};

  RtcEngine? get engine => _engine;
  String get channelId => _channelId;
  bool get isInitialized => _isInitialized;
  bool get localUserJoined => _localUserJoined;
  bool get isMuted => _isMuted;
  bool get isCameraOff => _isCameraOff;
  bool get isSpeakerOn => _isSpeakerOn;
  String? get errorMessage => _errorMessage;
  List<int> get remoteUids => _remoteUids.toList();
  int? get primaryRemoteUid => _remoteUids.isEmpty ? null : _remoteUids.first;

  /// Requests microphone (and camera when [isVideo] is true) permissions.
  Future<bool> requestPermissions({required bool isVideo}) async {
    final permissions = <Permission>[
      Permission.microphone,
      if (isVideo) Permission.camera,
    ];
    final statuses = await permissions.request();
    final granted = statuses.values.every((s) => s.isGranted);
    if (!granted) {
      _errorMessage = isVideo
          ? 'Camera and microphone permissions are required to join.'
          : 'Microphone permission is required to join.';
      notifyListeners();
    }
    return granted;
  }

  /// Initializes the Agora RTC engine and joins [channelId] with [token].
  Future<bool> joinChannel({
    String? appId,
    required String channelId,
    required String token,
    int uid = 0,
    bool isVideo = true,
    bool startMuted = false,
    bool startCameraOff = false,
  }) async {
    final resolvedAppId = (appId != null && appId.trim().isNotEmpty)
        ? appId.trim()
        : AgoraConfig.defaultAppId.trim();

    if (resolvedAppId.isEmpty) {
      _errorMessage =
          'Agora App ID is not configured. Provide app_id from backend or set AGORA_APP_ID.';
      notifyListeners();
      return false;
    }

    final hasPerms = await requestPermissions(isVideo: isVideo);
    if (!hasPerms) return false;

    try {
      _errorMessage = null;
      _channelId = channelId;
      _isMuted = startMuted;
      _isCameraOff = !isVideo || startCameraOff;

      final engine = createAgoraRtcEngine();
      await engine.initialize(
        RtcEngineContext(
          appId: resolvedAppId,
          channelProfile: ChannelProfileType.channelProfileCommunication,
        ),
      );

      engine.registerEventHandler(
        RtcEngineEventHandler(
          onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
            _localUserJoined = true;
            notifyListeners();
          },
          onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
            _remoteUids.add(remoteUid);
            notifyListeners();
          },
          onUserOffline: (
            RtcConnection connection,
            int remoteUid,
            UserOfflineReasonType reason,
          ) {
            _remoteUids.remove(remoteUid);
            notifyListeners();
          },
          onError: (ErrorCodeType err, String msg) {
            _errorMessage = msg.isNotEmpty ? msg : 'Agora error: ${err.name}';
            notifyListeners();
          },
        ),
      );

      await engine.setClientRole(role: ClientRoleType.clientRoleBroadcaster);
      if (isVideo) {
        await engine.enableVideo();
        await engine.startPreview();
        if (startCameraOff) {
          await engine.muteLocalVideoStream(true);
        }
      } else {
        await engine.disableVideo();
      }

      if (startMuted) {
        await engine.muteLocalAudioStream(true);
      }
      await engine.setEnableSpeakerphone(_isSpeakerOn);

      await engine.joinChannel(
        token: token,
        channelId: channelId,
        uid: uid,
        options: ChannelMediaOptions(
          publishCameraTrack: isVideo && !startCameraOff,
          publishMicrophoneTrack: !startMuted,
          autoSubscribeAudio: true,
          autoSubscribeVideo: isVideo,
        ),
      );

      _engine = engine;
      _isInitialized = true;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to connect to Agora call: $e';
      notifyListeners();
      return false;
    }
  }

  /// Toggles local microphone mute state.
  Future<void> toggleMute() async {
    _isMuted = !_isMuted;
    await _engine?.muteLocalAudioStream(_isMuted);
    notifyListeners();
  }

  /// Toggles local camera video stream.
  Future<void> toggleCamera() async {
    _isCameraOff = !_isCameraOff;
    await _engine?.muteLocalVideoStream(_isCameraOff);
    notifyListeners();
  }

  /// Switches between front and rear cameras.
  Future<void> switchCamera() async {
    await _engine?.switchCamera();
  }

  /// Toggles speakerphone output.
  Future<void> toggleSpeaker() async {
    _isSpeakerOn = !_isSpeakerOn;
    await _engine?.setEnableSpeakerphone(_isSpeakerOn);
    notifyListeners();
  }

  /// Renders the local user's live camera preview.
  Widget? buildLocalVideoView() {
    final engine = _engine;
    if (engine == null || !_isInitialized || _isCameraOff) return null;
    return AgoraVideoView(
      controller: VideoViewController(
        rtcEngine: engine,
        canvas: const VideoCanvas(uid: 0),
      ),
    );
  }

  /// Renders a remote participant's live video stream.
  Widget? buildRemoteVideoView(int remoteUid) {
    final engine = _engine;
    if (engine == null || !_isInitialized || _channelId.isEmpty) return null;
    return AgoraVideoView(
      controller: VideoViewController.remote(
        rtcEngine: engine,
        canvas: VideoCanvas(uid: remoteUid),
        connection: RtcConnection(channelId: _channelId),
      ),
    );
  }

  /// Leaves the current Agora channel and releases native resources.
  Future<void> leaveAndDispose() async {
    final engine = _engine;
    _engine = null;
    _isInitialized = false;
    _localUserJoined = false;
    _remoteUids.clear();
    if (engine != null) {
      try {
        await engine.leaveChannel();
      } catch (_) {}
      try {
        await engine.release();
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    leaveAndDispose();
    super.dispose();
  }
}
