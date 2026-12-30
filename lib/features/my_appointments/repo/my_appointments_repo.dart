import 'package:dio/dio.dart';
import 'package:zemyora/features/doc/repo/doc_repo.dart';
import 'package:zemyora/features/my_appointments/model/appointment_item_model.dart';
import 'package:zemyora/features/my_appointments/model/time_slot_model.dart';
import 'package:zemyora/features/yoga/model/yoga_video_stream_model.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/utils/urls.dart';

/// Repository handling appointments, consultations, prescriptions, and treatment plans APIs.
class MyAppointmentsRepo {
  final Dio _dio = ApiHelper.dio;
  final DocRepo _docRepo = DocRepo();

  /// GET /api/v1/doctors/{doctorId}/slots/
  /// Delegates to [DocRepo.getDoctorSlots] to avoid duplicate slot endpoint logic.
  Future<List<TimeSlotOption>> getDoctorSlots({
    required String doctorId,
    required String date,
    String timezone = 'Asia/Kolkata',
  }) =>
      _docRepo.getDoctorSlots(
        doctorId: doctorId,
        date: date,
        timezone: timezone,
      );

  /// GET /api/v1/appointments/?status_group={upcoming|completed|cancelled}
  /// Fetches the user's appointments filtered by status group.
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

  /// GET /api/v1/appointments/{appointmentId}/
  /// Fetches detailed information for a single appointment.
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

  /// POST /api/v1/appointments/{appointmentId}/reschedule/
  /// Reschedules an existing upcoming appointment to a new UTC time slot.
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

  /// POST /api/v1/appointments/{appointmentId}/cancel/
  /// Cancels an upcoming appointment with a selected reason and optional notes.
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

  /// POST /api/v1/appointments/{appointmentId}/join/
  /// Joins a video/audio consultation room and returns Agora room credentials.
  Future<YogaJoinRoomModel> joinAppointment({
    required String appointmentId,
    required bool micReady,
    required bool cameraReady,
    required String consultationType,
  }) async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.post<dynamic>(
      '$urlAppointments$appointmentId/join/',
      data: {
        'mic_ready': micReady,
        'camera_ready': cameraReady,
        'consultation_type': consultationType,
      },
    );
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
    return YogaJoinRoomModel.fromJson(map);
  }

  /// GET /api/v1/prescriptions/ (optional ?patient_profile_id={id})
  /// Fetches the list of digital prescriptions for the user or a selected family member.
  Future<List<Map<String, dynamic>>> getPrescriptions({
    String? patientProfileId,
  }) async {
    await ApiHelper.ensureAuthHeader();
    final query = <String, dynamic>{
      if (patientProfileId != null && patientProfileId.isNotEmpty)
        'patient_profile_id': patientProfileId,
    };
    final res = await _dio.get<dynamic>(
      urlPrescriptions,
      queryParameters: query.isEmpty ? null : query,
    );
    return ApiHelper.extractList(res.data);
  }

  /// GET /api/v1/prescriptions/{prescriptionId}/
  /// Fetches full digital prescription details including diagnosis, advice, and prescribed medicines.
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

  /// GET /api/v1/prescriptions/{prescriptionId}/download/
  /// Fetches the downloadable PDF metadata and `download_url` for a prescription.
  Future<Map<String, dynamic>> getPrescriptionDownloadInfo(
    String prescriptionId,
  ) async {
    await ApiHelper.ensureAuthHeader();
    final res =
        await _dio.get<dynamic>('$urlPrescriptions$prescriptionId/download/');
    if (res.data is Map) {
      return Map<String, dynamic>.from(res.data as Map);
    }
    return {};
  }

  /// GET /api/v1/treatment-plans/
  /// Fetches the user's doctor-assigned Ayurvedic treatment plans.
  Future<List<Map<String, dynamic>>> getTreatmentPlans() async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.get<dynamic>(urlTreatmentPlans);
    return ApiHelper.extractList(res.data);
  }

  /// GET /api/v1/treatment-plans/{planId}/
  /// Fetches detailed diet plan, daily wellness routine, and follow-up date for a treatment plan.
  Future<Map<String, dynamic>> getTreatmentPlanDetail(String planId) async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.get<dynamic>('$urlTreatmentPlans$planId/');
    if (res.data is Map) {
      return Map<String, dynamic>.from(res.data as Map);
    }
    return {};
  }

  /// GET /api/v1/treatment-plans/{planId}/download/
  /// Fetches the downloadable PDF metadata and `download_url` for a treatment plan.
  Future<Map<String, dynamic>> getTreatmentPlanDownloadInfo(
    String planId,
  ) async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.get<dynamic>('$urlTreatmentPlans$planId/download/');
    if (res.data is Map) {
      return Map<String, dynamic>.from(res.data as Map);
    }
    return {};
  }
}
