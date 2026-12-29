import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zemyora/features/my_appointments/view/consultation_ended_screen.dart';
import 'package:zemyora/features/my_appointments/view_model/consultation_ended_view_model.dart';
import 'package:zemyora/features/video_call/model/video_call_model.dart';
import 'package:zemyora/features/video_call/repo/video_call_repo.dart';
import 'package:zemyora/providers/view_model.dart';

export 'package:zemyora/features/video_call/model/video_call_model.dart';

/// ViewModel for Live Video Call View Model in the Video Call feature.
/// Uses APIs: POST /api/v1/appointments/{id}/end/.
class LiveVideoCallViewModel extends ViewModel {
  final VideoCallRepo _repo = VideoCallRepo();
  final LiveVideoCallParams params;

  late bool _isMuted;
  late bool _isVideoOn;
  bool _isSpeakerOn = true;
  int _elapsedSeconds = 0;
  Timer? _callTimer;

  LiveVideoCallViewModel({required this.params}) {
    _isMuted = !params.initialMicOn;
    _isVideoOn = params.initialCameraOn;
    _startCallTimer();
  }

  bool get isMuted => _isMuted;
  bool get isVideoOn => _isVideoOn;
  bool get isSpeakerOn => _isSpeakerOn;

  String get formattedDuration {
    final mins = (_elapsedSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (_elapsedSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  void _startCallTimer() {
    _callTimer?.cancel();
    _callTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _elapsedSeconds++;
      notifyListeners();
    });
  }

  /// Handles toggleMute by calling POST /api/v1/appointments/{id}/end/.
  void toggleMute() {
    _isMuted = !_isMuted;
    notifyListeners();
  }

  /// Handles toggleVideo by calling POST /api/v1/appointments/{id}/end/.
  void toggleVideo() {
    _isVideoOn = !_isVideoOn;
    notifyListeners();
  }

  /// Handles toggleSpeaker by calling POST /api/v1/appointments/{id}/end/.
  void toggleSpeaker() {
    _isSpeakerOn = !_isSpeakerOn;
    notifyListeners();
  }

  /// Handles onEndCallConfirmed by calling POST /api/v1/appointments/{id}/end/.
  Future<void> onEndCallConfirmed(BuildContext context) async {
    _callTimer?.cancel();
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
    super.dispose();
  }
}
