import 'package:flutter/material.dart';
import 'package:zemyora/features/audio_call/model/audio_call_model.dart';
import 'package:zemyora/features/audio_call/repo/audio_call_repo.dart';
import 'package:zemyora/features/audio_call/view/live_audio_call_screen.dart';
import 'package:zemyora/providers/view_model.dart';

export 'package:zemyora/features/audio_call/model/audio_call_model.dart';

class AudioWaitingViewModel extends ViewModel {
  final AudioCallRepo _repo = AudioCallRepo();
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

  Future<void> onLeaveWaitingRoom(BuildContext context) async {
    try {
      await _repo.endCall(
        appointmentId: params.appointment.id,
        action: 'LEAVE_WAITING_ROOM',
      );
    } catch (_) {}
    if (context.mounted) {
      Navigator.maybePop(context);
    }
  }
}
