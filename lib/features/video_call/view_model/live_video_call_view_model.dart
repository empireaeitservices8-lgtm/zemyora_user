import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zemyora/features/my_appointments/view/consultation_ended_screen.dart';
import 'package:zemyora/features/my_appointments/view_model/consultation_ended_view_model.dart';
import 'package:zemyora/features/video_call/model/video_call_model.dart';
import 'package:zemyora/features/video_call/repo/video_call_repo.dart';
import 'package:zemyora/providers/view_model.dart';
import 'package:zemyora/services/agora_service.dart';

export 'package:zemyora/features/video_call/model/video_call_model.dart';

/// ViewModel for Live Video Call View Model in the Video Call feature.
/// Uses APIs: POST /api/v1/appointments/{id}/join/, POST /api/v1/appointments/{id}/end/.
class LiveVideoCallViewModel extends ViewModel {
  final VideoCallRepo _repo = VideoCallRepo();
  final AgoraCallService agora = AgoraCallService();
  final LiveVideoCallParams params;

  late bool _isMuted;
  late bool _isVideoOn;
  bool _isSpeakerOn = true;
  bool _isConnecting = true;
  int _elapsedSeconds = 0;
  Timer? _callTimer;

  LiveVideoCallViewModel({required this.params}) {
    _isMuted = !params.initialMicOn;
    _isVideoOn = params.initialCameraOn;
    agora.addListener(notifyListeners);
    _startCallTimer();
    _connectAgora();
  }

  bool get isMuted => _isMuted;
  bool get isVideoOn => _isVideoOn;
  bool get isSpeakerOn => _isSpeakerOn;
  bool get isConnecting => _isConnecting;
  int? get remoteDoctorUid => agora.primaryRemoteUid;

  Widget? get remoteVideoWidget => remoteDoctorUid != null
      ? agora.buildRemoteVideoView(remoteDoctorUid!)
      : null;

  Widget? get localVideoWidget =>
      _isVideoOn ? agora.buildLocalVideoView() : null;

  String get formattedDuration {
    final mins = (_elapsedSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (_elapsedSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  /// Joins Agora using pre-fetched credentials from JoinConsultationScreen (avoids duplicate POST /join/).
  Future<void> _connectAgora() async {
    try {
      final preset = params.agoraSession;
      final join = (preset != null && preset.roomId.isNotEmpty)
          ? preset
          : await _repo.joinAppointmentCall(
              appointmentId: params.appointment.id,
            );
      if (join.roomId.isNotEmpty) {
        await agora.joinChannel(
          appId: join.appId,
          channelId: join.roomId,
          token: join.token,
          uid: join.uid,
          isVideo: true,
          startMuted: _isMuted,
          startCameraOff: !_isVideoOn,
        );
      }
    } catch (_) {
      // Keep UI functional even if token fetch fails in dev/offline mode.
    } finally {
      _isConnecting = false;
      notifyListeners();
    }
  }

  void _startCallTimer() {
    _callTimer?.cancel();
    _callTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _elapsedSeconds++;
      notifyListeners();
    });
  }

  /// Toggles local microphone mute state in Agora.
  void toggleMute() {
    _isMuted = !_isMuted;
    agora.toggleMute();
    notifyListeners();
  }

  /// Toggles local camera stream in Agora.
  void toggleVideo() {
    _isVideoOn = !_isVideoOn;
    agora.toggleCamera();
    notifyListeners();
  }

  /// Toggles speakerphone audio output in Agora.
  void toggleSpeaker() {
    _isSpeakerOn = !_isSpeakerOn;
    agora.toggleSpeaker();
    notifyListeners();
  }

  /// Ends the Agora call and notifies POST /api/v1/appointments/{id}/end/.
  Future<void> onEndCallConfirmed(BuildContext context) async {
    _callTimer?.cancel();
    await agora.leaveAndDispose();
    try {
      await _repo.endCall(
        appointmentId: params.appointment.id,
        action: 'END_CALL',
      );
    } catch (_) {}
    if (!context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      ConsultationEndedScreen.routeName,
      (route) => false,
      arguments: ConsultationEndedParams(
        appointment: params.appointment,
        isVideo: true,
        durationSeconds: _elapsedSeconds,
        endedAt: DateTime.now(),
      ),
    );
  }

  @override
  void dispose() {
    _callTimer?.cancel();
    agora.removeListener(notifyListeners);
    agora.dispose();
    super.dispose();
  }
}
