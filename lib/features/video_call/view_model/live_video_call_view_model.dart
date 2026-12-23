import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zemyora/features/my_appointments/view/consultation_ended_screen.dart';
import 'package:zemyora/features/my_appointments/view_model/consultation_ended_view_model.dart';
import 'package:zemyora/features/my_appointments/view_model/my_appointments_view_model.dart';
import 'package:zemyora/providers/view_model.dart';

class LiveVideoCallParams {
  final AppointmentItem appointment;
  final bool initialMicOn;
  final bool initialCameraOn;

  const LiveVideoCallParams({
    required this.appointment,
    this.initialMicOn = true,
    this.initialCameraOn = false,
  });
}

class LiveVideoCallViewModel extends ViewModel {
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

  void toggleMute() {
    _isMuted = !_isMuted;
    notifyListeners();
  }

  void toggleVideo() {
    _isVideoOn = !_isVideoOn;
    notifyListeners();
  }

  void toggleSpeaker() {
    _isSpeakerOn = !_isSpeakerOn;
    notifyListeners();
  }

  void onEndCallConfirmed(BuildContext context) {
    _callTimer?.cancel();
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
