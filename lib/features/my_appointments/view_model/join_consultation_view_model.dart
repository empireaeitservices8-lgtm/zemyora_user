import 'package:flutter/material.dart';
import 'package:zemyora/features/audio_call/view/audio_waiting_screen.dart';
import 'package:zemyora/features/audio_call/view_model/audio_waiting_view_model.dart';
import 'package:zemyora/features/my_appointments/model/appointment_item_model.dart';
import 'package:zemyora/features/my_appointments/repo/my_appointments_repo.dart';
import 'package:zemyora/features/video_call/view/waiting_for_doctor_screen.dart';
import 'package:zemyora/features/video_call/view_model/waiting_for_doctor_view_model.dart';
import 'package:zemyora/features/yoga/model/yoga_video_stream_model.dart';
import 'package:zemyora/providers/view_model.dart';

/// ViewModel for Join Consultation View Model in the My Appointments & Care Plans feature.
/// Uses APIs: POST /api/v1/appointments/{id}/join/.
class JoinConsultationViewModel extends ViewModel {
  final MyAppointmentsRepo _repo = MyAppointmentsRepo();
  final AppointmentItem appointment;

  bool _isMicOn = true;
  bool _isCameraOn = true;
  bool _isJoining = false;

  JoinConsultationViewModel({required this.appointment});

  bool get isMicOn => _isMicOn;
  bool get isCameraOn => _isCameraOn;
  bool get isJoining => _isJoining;

  /// Handles toggleMic by calling POST /api/v1/appointments/{id}/join/.
  void toggleMic() {
    _isMicOn = !_isMicOn;
    notifyListeners();
  }

  /// Handles toggleCamera by calling POST /api/v1/appointments/{id}/join/.
  void toggleCamera() {
    _isCameraOn = !_isCameraOn;
    notifyListeners();
  }

  /// Handles onJoinVideoCall by calling POST /api/v1/appointments/{id}/join/.
  Future<void> onJoinVideoCall(BuildContext context) async {
    if (_isJoining) return;
    _isJoining = true;
    notifyListeners();
    YogaJoinRoomModel? joinRoom;
    try {
      joinRoom = await _repo.joinAppointment(
        appointmentId: appointment.id,
        micReady: _isMicOn,
        cameraReady: _isCameraOn,
        consultationType: 'VIDEO',
      );
    } catch (_) {
      // Proceed to waiting room even if session check returns non-blocking error.
    } finally {
      _isJoining = false;
      notifyListeners();
    }
    if (!context.mounted) return;
    Navigator.pushNamed(
      context,
      WaitingForDoctorScreen.routeName,
      arguments: WaitingForDoctorParams(
        appointment: appointment,
        initialMicOn: _isMicOn,
        initialCameraOn: _isCameraOn,
        agoraSession: joinRoom,
      ),
    );
  }

  /// Handles onJoinAudioCall by calling POST /api/v1/appointments/{id}/join/.
  Future<void> onJoinAudioCall(BuildContext context) async {
    if (_isJoining) return;
    _isJoining = true;
    notifyListeners();
    YogaJoinRoomModel? joinRoom;
    try {
      joinRoom = await _repo.joinAppointment(
        appointmentId: appointment.id,
        micReady: _isMicOn,
        cameraReady: false,
        consultationType: 'AUDIO',
      );
    } catch (_) {
      // Proceed to waiting room even if session check returns non-blocking error.
    } finally {
      _isJoining = false;
      notifyListeners();
    }
    if (!context.mounted) return;
    Navigator.pushNamed(
      context,
      AudioWaitingScreen.routeName,
      arguments: AudioWaitingParams(
        appointment: appointment,
        initialMicOn: _isMicOn,
        agoraSession: joinRoom,
      ),
    );
  }
}
