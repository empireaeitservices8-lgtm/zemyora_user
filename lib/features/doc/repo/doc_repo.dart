import 'package:dio/dio.dart';
import 'package:zemyora/features/doc/model/doctor_model.dart';
import 'package:zemyora/features/doc/model/patient_profile_model.dart';
import 'package:zemyora/features/doc/model/review_and_pay_model.dart';
import 'package:zemyora/features/my_appointments/model/time_slot_model.dart';
import 'package:zemyora/helpers/sp_helper.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/utils/sp_keys.dart' as sp_keys;
import 'package:zemyora/utils/urls.dart';

class DocRepo {
  final Dio _dio = ApiHelper.dio;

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

  Future<PatientProfile?> addFamilyMember({
    required String fullName,
    required String relationship,
    required String dateOfBirth,
    required String gender,
    String? phoneE164,
    bool isAuthorized = true,
    String country = 'IN',
  }) async {
    await ApiHelper.ensureAuthHeader();
    final body = <String, dynamic>{
      'full_name': fullName,
      'relationship': relationship,
      'date_of_birth': dateOfBirth,
      'gender': gender,
      'is_authorized': isAuthorized,
      'country': country,
    };
    if (phoneE164 != null && phoneE164.isNotEmpty) {
      body['phone_e164'] = phoneE164;
    }
    final res = await _dio.post<dynamic>(urlFamilyMembers, data: body);
    if (res.data is Map) {
      return PatientProfile.fromFamilyJson(
        Map<String, dynamic>.from(res.data as Map),
      );
    }
    return null;
  }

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
