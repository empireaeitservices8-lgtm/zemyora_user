import 'package:flutter/material.dart';
import 'package:zemyora/features/video_call/model/video_call_model.dart';
import 'package:zemyora/features/video_call/repo/video_call_repo.dart';
import 'package:zemyora/features/video_call/view/live_video_call_screen.dart';
import 'package:zemyora/providers/view_model.dart';

export 'package:zemyora/features/video_call/model/video_call_model.dart';

/// ViewModel for Waiting For Doctor View Model in the Video Call feature.
/// Uses APIs: POST /api/v1/appointments/{id}/end/.
class WaitingForDoctorViewModel extends ViewModel {
  final VideoCallRepo _repo = VideoCallRepo();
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

  /// Handles onContinueToCall by calling POST /api/v1/appointments/{id}/end/.
  void onContinueToCall(BuildContext context) {
    Navigator.pushReplacementNamed(
      context,
      LiveVideoCallScreen.routeName,
      arguments: LiveVideoCallParams(
        appointment: params.appointment,
        initialMicOn: params.initialMicOn,
        initialCameraOn: params.initialCameraOn,
        agoraSession: params.agoraSession,
      ),
    );
  }

  /// Handles onLeaveWaitingRoom by calling POST /api/v1/appointments/{id}/end/.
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
