import 'package:flutter/material.dart';
import 'package:zemyora/features/audio_call/view/live_audio_call_screen.dart';
import 'package:zemyora/features/audio_call/view_model/live_audio_call_view_model.dart';
import 'package:zemyora/features/my_appointments/view_model/my_appointments_view_model.dart';
import 'package:zemyora/providers/view_model.dart';

class AudioWaitingParams {
  final AppointmentItem appointment;
  final bool initialMicOn;

  const AudioWaitingParams({
    required this.appointment,
    this.initialMicOn = true,
  });
}

class AudioWaitingViewModel extends ViewModel {
  final AudioWaitingParams params;

  AudioWaitingViewModel({required this.params});

  void onContinueToCall(BuildContext context) {
    Navigator.pushReplacementNamed(
      context,
      LiveAudioCallScreen.routeName,
      arguments: LiveAudioCallParams(
        appointment: params.appointment,
        initialMicOn: params.initialMicOn,
      ),
    );
  }

  void onLeaveWaitingRoom(BuildContext context) {
    Navigator.maybePop(context);
  }
}
