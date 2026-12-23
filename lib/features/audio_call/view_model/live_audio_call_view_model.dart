import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zemyora/features/my_appointments/view/consultation_ended_screen.dart';
import 'package:zemyora/features/my_appointments/view_model/consultation_ended_view_model.dart';
import 'package:zemyora/features/my_appointments/view_model/my_appointments_view_model.dart';
import 'package:zemyora/providers/view_model.dart';

class LiveAudioCallParams {
  final AppointmentItem appointment;
  final bool initialMicOn;

  const LiveAudioCallParams({
    required this.appointment,
    this.initialMicOn = true,
  });
}

class LiveAudioCallViewModel extends ViewModel {
  final LiveAudioCallParams params;

  late bool _isMuted;
  bool _isSpeakerOn = true;
  int _elapsedSeconds = 0;
  Timer? _callTimer;

  LiveAudioCallViewModel({required this.params}) {
    _isMuted = !params.initialMicOn;
    _startCallTimer();
  }

  bool get isMuted => _isMuted;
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
        isVideo: false,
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
