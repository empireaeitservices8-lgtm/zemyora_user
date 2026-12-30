import 'package:zemyora/features/video_call/repo/video_call_repo.dart';
import 'package:zemyora/features/yoga/model/yoga_video_stream_model.dart';

/// Repository handling live audio consultation call lifecycle APIs.
/// Delegates shared `/api/v1/appointments/{id}/join/` and `/end/` calls to [VideoCallRepo].
class AudioCallRepo {
  final VideoCallRepo _callRepo = VideoCallRepo();

  /// POST /api/v1/appointments/{appointmentId}/join/
  Future<YogaJoinRoomModel> joinAppointmentCall({
    required String appointmentId,
  }) =>
      _callRepo.joinAppointmentCall(appointmentId: appointmentId);

  /// POST /api/v1/appointments/{appointmentId}/end/
  Future<void> endCall({
    required String appointmentId,
    required String action, // 'LEAVE_WAITING_ROOM' or 'END_CALL'
  }) =>
      _callRepo.endCall(appointmentId: appointmentId, action: action);
}
