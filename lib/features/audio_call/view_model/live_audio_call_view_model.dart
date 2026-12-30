import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zemyora/features/audio_call/model/audio_call_model.dart';
import 'package:zemyora/features/audio_call/repo/audio_call_repo.dart';
import 'package:zemyora/features/my_appointments/view/consultation_ended_screen.dart';
import 'package:zemyora/features/my_appointments/view_model/consultation_ended_view_model.dart';
import 'package:zemyora/providers/view_model.dart';
import 'package:zemyora/services/agora_service.dart';

export 'package:zemyora/features/audio_call/model/audio_call_model.dart';

/// ViewModel for Live Audio Call View Model in the Audio Call feature.
/// Uses APIs: POST /api/v1/appointments/{id}/join/, POST /api/v1/appointments/{id}/end/.
class LiveAudioCallViewModel extends ViewModel {
  final AudioCallRepo _repo = AudioCallRepo();
  final AgoraCallService agora = AgoraCallService();
  final LiveAudioCallParams params;

  late bool _isMuted;
  bool _isSpeakerOn = true;
  int _elapsedSeconds = 0;
  Timer? _callTimer;

  LiveAudioCallViewModel({required this.params}) {
    _isMuted = !params.initialMicOn;
    agora.addListener(notifyListeners);
    _startCallTimer();
    _connectAgora();
  }

  bool get isMuted => _isMuted;
  bool get isSpeakerOn => _isSpeakerOn;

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
          isVideo: false,
          startMuted: _isMuted,
          startCameraOff: true,
        );
      }
    } catch (_) {
      // Keep UI functional even if token fetch fails in dev/offline mode.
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

  /// Toggles speakerphone audio output in Agora.
  void toggleSpeaker() {
    _isSpeakerOn = !_isSpeakerOn;
    agora.toggleSpeaker();
    notifyListeners();
  }

  /// Ends the Agora audio call and notifies POST /api/v1/appointments/{id}/end/.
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
        isVideo: false,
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
