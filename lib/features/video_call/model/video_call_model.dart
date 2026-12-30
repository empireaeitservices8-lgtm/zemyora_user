import 'package:zemyora/features/my_appointments/model/appointment_item_model.dart';
import 'package:zemyora/features/yoga/model/yoga_video_stream_model.dart';

class WaitingForDoctorParams {
  final AppointmentItem appointment;
  final bool initialMicOn;
  final bool initialCameraOn;
  final YogaJoinRoomModel? agoraSession;

  const WaitingForDoctorParams({
    required this.appointment,
    this.initialMicOn = true,
    this.initialCameraOn = true,
    this.agoraSession,
  });
}

class LiveVideoCallParams {
  final AppointmentItem appointment;
  final bool initialMicOn;
  final bool initialCameraOn;
  final YogaJoinRoomModel? agoraSession;

  const LiveVideoCallParams({
    required this.appointment,
    this.initialMicOn = true,
    this.initialCameraOn = false,
    this.agoraSession,
  });
}
