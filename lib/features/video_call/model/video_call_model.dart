import 'package:zemyora/features/my_appointments/model/appointment_item_model.dart';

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
