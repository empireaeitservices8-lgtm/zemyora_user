import 'package:dio/dio.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/utils/urls.dart';

class VideoCallRepo {
  final Dio _dio = ApiHelper.dio;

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
