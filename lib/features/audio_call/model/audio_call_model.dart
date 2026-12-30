import 'package:zemyora/features/my_appointments/model/appointment_item_model.dart';
import 'package:zemyora/features/yoga/model/yoga_video_stream_model.dart';

class AudioWaitingParams {
  final AppointmentItem appointment;
  final bool initialMicOn;
  final YogaJoinRoomModel? agoraSession;

  const AudioWaitingParams({
    required this.appointment,
    this.initialMicOn = true,
    this.agoraSession,
  });
}

class LiveAudioCallParams {
  final AppointmentItem appointment;
  final bool initialMicOn;
  final YogaJoinRoomModel? agoraSession;

  const LiveAudioCallParams({
    required this.appointment,
    this.initialMicOn = true,
    this.agoraSession,
  });
}
