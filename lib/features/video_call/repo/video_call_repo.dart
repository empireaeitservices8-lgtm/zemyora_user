import 'package:dio/dio.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/utils/urls.dart';

/// Repository handling live video consultation call lifecycle APIs.
class VideoCallRepo {
  final Dio _dio = ApiHelper.dio;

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
