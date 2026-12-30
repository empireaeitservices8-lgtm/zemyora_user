import 'package:dio/dio.dart';
import 'package:zemyora/features/yoga/model/yoga_video_stream_model.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/utils/urls.dart';

/// Repository handling live video consultation call lifecycle APIs.
class VideoCallRepo {
  final Dio _dio = ApiHelper.dio;

  /// POST /api/v1/appointments/{appointmentId}/join/
  /// Fetches Agora room credentials (`app_id`, `room_id`, `uid`, `token`) for a doctor video consultation.
  Future<YogaJoinRoomModel> joinAppointmentCall({
    required String appointmentId,
  }) async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.post<dynamic>('$urlAppointments$appointmentId/join/');
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
    return YogaJoinRoomModel.fromJson(map);
  }

  /// POST /api/v1/appointments/{appointmentId}/end/
  /// Ends an active video consultation (`END_CALL`) or leaves the waiting room (`LEAVE_WAITING_ROOM`).
  Future<void> endCall({
    required String appointmentId,
    required String action, // 'LEAVE_WAITING_ROOM' or 'END_CALL'
  }) async {
    await ApiHelper.ensureAuthHeader();
    await _dio.post<dynamic>(
      '$urlAppointments$appointmentId/end/',
      data: {'action': action},
    );
  }
}
