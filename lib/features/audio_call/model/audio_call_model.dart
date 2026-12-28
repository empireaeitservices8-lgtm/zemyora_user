import 'package:zemyora/features/my_appointments/model/appointment_item_model.dart';

class AudioWaitingParams {
  final AppointmentItem appointment;
  final bool initialMicOn;

  const AudioWaitingParams({
    required this.appointment,
    this.initialMicOn = true,
  });
}

class LiveAudioCallParams {
  final AppointmentItem appointment;
  final bool initialMicOn;

  const LiveAudioCallParams({
    required this.appointment,
    this.initialMicOn = true,
  });
}
