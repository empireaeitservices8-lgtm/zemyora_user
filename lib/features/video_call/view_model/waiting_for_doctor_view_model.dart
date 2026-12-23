import 'package:flutter/material.dart';
import 'package:zemyora/features/my_appointments/view_model/my_appointments_view_model.dart';
import 'package:zemyora/features/video_call/view/live_video_call_screen.dart';
import 'package:zemyora/features/video_call/view_model/live_video_call_view_model.dart';
import 'package:zemyora/providers/view_model.dart';

class WaitingForDoctorParams {
  final AppointmentItem appointment;
  final bool initialMicOn;
  final bool initialCameraOn;

  const WaitingForDoctorParams({
    required this.appointment,
    this.initialMicOn = true,
    this.initialCameraOn = true,
  });
}

class WaitingForDoctorViewModel extends ViewModel {
  final WaitingForDoctorParams params;

  WaitingForDoctorViewModel({required this.params});

  String get deviceStatusLabel {
    if (params.initialMicOn && params.initialCameraOn) {
      return 'Microphone and camera are enabled.';
    } else if (params.initialMicOn) {
      return 'Microphone is enabled. Camera is off.';
    } else if (params.initialCameraOn) {
      return 'Camera is enabled. Microphone is muted.';
    }
    return 'Microphone and camera are currently off.';
  }

  void onContinueToCall(BuildContext context) {
    Navigator.pushReplacementNamed(
      context,
      LiveVideoCallScreen.routeName,
      arguments: LiveVideoCallParams(
        appointment: params.appointment,
        initialMicOn: params.initialMicOn,
        initialCameraOn: params.initialCameraOn,
      ),
    );
  }

  void onLeaveWaitingRoom(BuildContext context) {
    Navigator.maybePop(context);
  }
}
