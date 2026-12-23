import 'package:flutter/material.dart';
import 'package:zemyora/features/audio_call/view/audio_waiting_screen.dart';
import 'package:zemyora/features/audio_call/view_model/audio_waiting_view_model.dart';
import 'package:zemyora/features/my_appointments/view_model/my_appointments_view_model.dart';
import 'package:zemyora/features/video_call/view/waiting_for_doctor_screen.dart';
import 'package:zemyora/features/video_call/view_model/waiting_for_doctor_view_model.dart';
import 'package:zemyora/providers/view_model.dart';

class JoinConsultationViewModel extends ViewModel {
  final AppointmentItem appointment;

  bool _isMicOn = true;
  bool _isCameraOn = true;

  JoinConsultationViewModel({required this.appointment});

  bool get isMicOn => _isMicOn;
  bool get isCameraOn => _isCameraOn;

  void toggleMic() {
    _isMicOn = !_isMicOn;
    notifyListeners();
  }

  void toggleCamera() {
    _isCameraOn = !_isCameraOn;
    notifyListeners();
  }

  void onJoinVideoCall(BuildContext context) {
    Navigator.pushNamed(
      context,
      WaitingForDoctorScreen.routeName,
      arguments: WaitingForDoctorParams(
        appointment: appointment,
        initialMicOn: _isMicOn,
        initialCameraOn: _isCameraOn,
      ),
    );
  }

  void onJoinAudioCall(BuildContext context) {
    Navigator.pushNamed(
      context,
      AudioWaitingScreen.routeName,
      arguments: AudioWaitingParams(
        appointment: appointment,
        initialMicOn: _isMicOn,
      ),
    );
  }
}
