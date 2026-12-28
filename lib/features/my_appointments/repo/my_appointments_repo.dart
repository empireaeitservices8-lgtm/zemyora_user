import 'package:dio/dio.dart';
import 'package:zemyora/features/my_appointments/model/appointment_item_model.dart';
import 'package:zemyora/features/my_appointments/model/time_slot_model.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/utils/urls.dart';

class MyAppointmentsRepo {
  final Dio _dio = ApiHelper.dio;

  Future<List<TimeSlotOption>> getDoctorSlots({
    required String doctorId,
    required String date,
    String timezone = 'Asia/Kolkata',
  }) async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.get<dynamic>(
      '$urlDoctors$doctorId/slots/',
      queryParameters: {'date': date, 'timezone': timezone},
    );
    return ApiHelper.extractList(res.data)
        .map(TimeSlotOption.fromJson)
        .toList();
  }

  Future<List<AppointmentItem>> getAppointments({
    required AppointmentStatus statusGroup,
  }) async {
    await ApiHelper.ensureAuthHeader();
    final groupStr = switch (statusGroup) {
      AppointmentStatus.upcoming => 'upcoming',
      AppointmentStatus.completed => 'completed',
      AppointmentStatus.cancelled => 'cancelled',
    };
    final res = await _dio.get<dynamic>(
      urlAppointments,
      queryParameters: {'status_group': groupStr},
    );
    return ApiHelper.extractList(res.data)
        .map((e) => AppointmentItem.fromJson(e, fallbackStatus: statusGroup))
        .toList();
  }

  Future<AppointmentItem?> getAppointmentDetail(
    String appointmentId, {
    AppointmentStatus fallbackStatus = AppointmentStatus.upcoming,
  }) async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.get<dynamic>('$urlAppointments$appointmentId/');
    if (res.data is Map) {
      return AppointmentItem.fromJson(
        Map<String, dynamic>.from(res.data as Map),
        fallbackStatus: fallbackStatus,
      );
    }
    return null;
  }

  Future<void> rescheduleAppointment({
    required String appointmentId,
    required String newStartAtUtc,
  }) async {
    await ApiHelper.ensureAuthHeader();
    await _dio.post<dynamic>(
      '$urlAppointments$appointmentId/reschedule/',
      data: {'new_start_at': newStartAtUtc},
    );
  }

  Future<void> cancelAppointment({
    required String appointmentId,
    required String reason,
    String notes = '',
  }) async {
    await ApiHelper.ensureAuthHeader();
    await _dio.post<dynamic>(
      '$urlAppointments$appointmentId/cancel/',
      data: {'reason': reason, 'notes': notes},
    );
  }

  Future<void> joinAppointment({
    required String appointmentId,
    required bool micReady,
    required bool cameraReady,
    required String consultationType,
  }) async {
    await ApiHelper.ensureAuthHeader();
    await _dio.post<dynamic>(
      '$urlAppointments$appointmentId/join/',
      data: {
        'mic_ready': micReady,
        'camera_ready': cameraReady,
        'consultation_type': consultationType,
      },
    );
  }

  Future<List<Map<String, dynamic>>> getPrescriptions() async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.get<dynamic>(urlPrescriptions);
    return ApiHelper.extractList(res.data);
  }

  Future<Map<String, dynamic>> getPrescriptionDetail(
    String prescriptionId,
  ) async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.get<dynamic>('$urlPrescriptions$prescriptionId/');
    if (res.data is Map) {
      return Map<String, dynamic>.from(res.data as Map);
    }
    return {};
  }

  Future<List<Map<String, dynamic>>> getTreatmentPlans() async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.get<dynamic>(urlTreatmentPlans);
    return ApiHelper.extractList(res.data);
  }

  Future<Map<String, dynamic>> getTreatmentPlanDetail(String planId) async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.get<dynamic>('$urlTreatmentPlans$planId/');
    if (res.data is Map) {
      return Map<String, dynamic>.from(res.data as Map);
    }
    return {};
  }
}
