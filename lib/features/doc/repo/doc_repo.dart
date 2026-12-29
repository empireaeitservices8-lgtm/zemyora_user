import 'package:dio/dio.dart';
import 'package:zemyora/features/doc/model/doctor_model.dart';
import 'package:zemyora/features/doc/model/patient_profile_model.dart';
import 'package:zemyora/features/doc/model/review_and_pay_model.dart';
import 'package:zemyora/features/my_appointments/model/time_slot_model.dart';
import 'package:zemyora/helpers/sp_helper.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/utils/sp_keys.dart' as sp_keys;
import 'package:zemyora/utils/urls.dart';

/// Repository handling doctor discovery, slots, patient selection, and booking APIs.
class DocRepo {
  final Dio _dio = ApiHelper.dio;

  /// GET /api/v1/doctors/
  /// Fetches and filters doctors by search query, specialisation, availability,
  /// max fee, experience, language, consultation mode, and international support.
  Future<List<DoctorModel>> getDoctors({
    String currency = 'INR',
    String? search,
    String? specialisation,
    String? availability,
    int? maxFee,
    String? experience,
    String? language,
    String? consultationMode,
    bool? supportsInternational,
  }) async {
    final query = <String, dynamic>{'currency': currency};
    if (search != null && search.trim().isNotEmpty) {
      query['search'] = search.trim();
    }
    if (specialisation != null && specialisation != 'All') {
      query['specialisation'] = specialisation;
    }
    if (availability != null && availability != 'Any time') {
      query['availability'] = availability.toLowerCase();
    }
    if (maxFee != null) {
      query['max_fee'] = maxFee;
    }
    if (experience != null && experience.isNotEmpty) {
      query['experience'] = experience;
    }
    if (language != null && language != 'Any') {
      query['language'] = language;
    }
    if (consultationMode != null && consultationMode.isNotEmpty) {
      query['consultation_mode'] = consultationMode;
    }
    if (supportsInternational != null) {
      query['supports_international'] = supportsInternational.toString();
    }
    final res = await _dio.get<dynamic>(urlDoctors, queryParameters: query);
    return ApiHelper.extractList(res.data).map(DoctorModel.fromJson).toList();
  }

  /// GET /api/v1/doctors/{doctorId}/
  /// Fetches full profile details for a specific doctor.
  Future<DoctorModel?> getDoctorDetail(
    String doctorId, {
    String currency = 'INR',
  }) async {
    final res = await _dio.get<dynamic>(
      '$urlDoctors$doctorId/',
      queryParameters: {'currency': currency},
    );
    if (res.data is Map) {
      return DoctorModel.fromJson(
        Map<String, dynamic>.from(res.data as Map),
      );
    }
    return null;
  }

  /// GET /api/v1/doctors/{doctorId}/slots/
  /// Fetches available consultation time slots for a doctor on a given date and timezone.
  Future<List<TimeSlotOption>> getDoctorSlots({
    required String doctorId,
    required String date,
    String timezone = 'Asia/Kolkata',
  }) async {
    final res = await _dio.get<dynamic>(
      '$urlDoctors$doctorId/slots/',
      queryParameters: {'date': date, 'timezone': timezone},
    );
    return ApiHelper.extractList(res.data)
        .map(TimeSlotOption.fromJson)
        .toList();
  }

  /// POST /api/v1/health-records/doctor-access/
  /// Grants the selected doctor temporary access to the patient's health records.
  Future<void> grantDoctorHealthAccess({
    required String doctorUserId,
    int extendDays = 30,
  }) async {
    await ApiHelper.ensureAuthHeader();
    await _dio.post<dynamic>(
      urlDoctorHealthAccess,
      data: {
        'doctor_id': doctorUserId,
        'extend_days': extendDays,
      },
    );
  }

  /// GET /api/v1/accounts/me/ + GET /api/v1/accounts/family-members/
  /// Loads the account owner and all family member profiles for patient selection during booking.
  Future<List<PatientProfile>> getPatients() async {
    await ApiHelper.ensureAuthHeader();
    final results = await Future.wait([
      _dio.get<dynamic>(urlAccountsMe),
      _dio.get<dynamic>(urlFamilyMembers),
    ]);

    final loaded = <PatientProfile>[];
    final meRaw = results[0].data;
    if (meRaw is Map) {
      final me = Map<String, dynamic>.from(meRaw);
      final pp = me['patient_profile'];
      final selfProfileId = (pp is Map ? pp['id'] : me['patient_profile_id'])
              ?.toString() ??
          (me['id'] ?? '').toString();
      if (selfProfileId.isNotEmpty) {
        await SpHelper.saveString(sp_keys.keyPatientProfileId, selfProfileId);
      }
      final selfName = (me['full_name'] ?? me['name'] ?? 'Myself').toString();
      loaded.add(
        PatientProfile(
          id: (me['id'] ?? 'self').toString(),
          patientProfileId: selfProfileId,
          name: selfName,
          relationship: 'Myself',
        ),
      );
    }

    for (final fam in ApiHelper.extractList(results[1].data)) {
      loaded.add(PatientProfile.fromFamilyJson(fam));
    }
    return loaded;
  }

  /// POST /api/v1/accounts/family-members/
  /// Creates a new family member profile under the authenticated user's account.
  Future<PatientProfile?> addFamilyMember({
    required String fullName,
    required String relationship,
    required String dateOfBirth,
    required String gender,
    String? phoneNumber,
    bool isAuthorized = true,
  }) async {
    await ApiHelper.ensureAuthHeader();
    final body = <String, dynamic>{
      'full_name': fullName,
      'relationship': relationship,
      'date_of_birth': dateOfBirth,
      'gender': gender,
      'is_authorized': isAuthorized,
    };
    if (phoneNumber != null && phoneNumber.isNotEmpty) {
      body['phone_number'] = phoneNumber;
    }
    final res = await _dio.post<dynamic>(urlFamilyMembers, data: body);
    if (res.data is Map) {
      return PatientProfile.fromFamilyJson(
        Map<String, dynamic>.from(res.data as Map),
      );
    }
    return null;
  }

  /// POST /api/v1/health-records/documents/ (multipart FormData)
  /// Uploads a medical report attachment during the consultation booking flow.
  Future<UploadedReportItem> uploadMedicalDocument({
    required String filePath,
    required String fileName,
    String category = 'LAB_REPORT',
  }) async {
    await ApiHelper.ensureAuthHeader();
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath, filename: fileName),
      'title': fileName,
      'category': category,
    });
    final res = await _dio.post<dynamic>(urlHealthDocuments, data: formData);
    final docId = res.data is Map ? (res.data['id'] ?? '').toString() : '';
    return UploadedReportItem(id: docId, name: fileName);
  }

  /// POST /api/v1/appointments/quote/
  /// Calculates consultation fee breakdown and discount quote before payment.
  Future<AppointmentQuoteModel> getAppointmentQuote({
    required String doctorId,
    String couponCode = '',
    String currency = 'INR',
    int fallbackFee = 0,
  }) async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.post<dynamic>(
      urlAppointmentQuote,
      data: {
        'doctor_id': doctorId,
        'coupon_code': couponCode,
        'currency': currency,
      },
    );
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
    return AppointmentQuoteModel.fromJson(map, fallbackFee: fallbackFee);
  }

  /// POST /api/v1/coupons/validate/
  /// Validates a promo/coupon code against the consultation amount.
  Future<CouponValidationModel> validateCoupon({
    required String code,
    required num amountInr,
    String scope = 'APPOINTMENT',
  }) async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.post<dynamic>(
      urlCouponsValidate,
      data: {
        'code': code,
        'amount_inr': amountInr.toStringAsFixed(2),
        'scope': scope,
      },
    );
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
    return CouponValidationModel.fromJson(map, code: code);
  }

  /// POST /api/v1/appointments/
  /// Creates and confirms a doctor consultation booking with selected slot, patient, and payment method.
  Future<Map<String, dynamic>> bookAppointment({
    required String doctorId,
    required String patientProfileId,
    required String scheduledStartAtUtc,
    required String consultationType,
    String reason = '',
    List<String> attachedDocumentIds = const [],
    String couponCode = '',
    String paymentMethod = 'UPI',
    String patientTimezone = 'Asia/Kolkata',
  }) async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.post<dynamic>(
      urlAppointments,
      data: {
        'doctor_id': doctorId,
        'patient_profile_id': patientProfileId,
        'scheduled_start_at': scheduledStartAtUtc,
        'consultation_type': consultationType,
        'reason': reason,
        'attached_document_ids': attachedDocumentIds,
        'coupon_code': couponCode,
        'use_referral_rewards': false,
        'payment_method': paymentMethod,
        'patient_timezone': patientTimezone,
        'telehealth_consent_accepted': true,
        'confirm_immediately': true,
      },
    );
    if (res.data is Map) {
      return Map<String, dynamic>.from(res.data as Map);
    }
    return {};
  }
}
