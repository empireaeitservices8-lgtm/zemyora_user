import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zemyora/features/audio_call/model/audio_call_model.dart';
import 'package:zemyora/features/audio_call/repo/audio_call_repo.dart';
import 'package:zemyora/features/my_appointments/view/consultation_ended_screen.dart';
import 'package:zemyora/features/my_appointments/view_model/consultation_ended_view_model.dart';
import 'package:zemyora/providers/view_model.dart';

export 'package:zemyora/features/audio_call/model/audio_call_model.dart';

class LiveAudioCallViewModel extends ViewModel {
  final AudioCallRepo _repo = AudioCallRepo();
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
