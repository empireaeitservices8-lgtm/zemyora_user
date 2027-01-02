import 'package:dio/dio.dart';
import 'package:zemyora/features/profile/model/language_config_model.dart';
import 'package:zemyora/features/profile/model/medical_history_model.dart';
import 'package:zemyora/features/profile/model/membership_model.dart';
import 'package:zemyora/features/profile/model/profile_sub_models.dart';
import 'package:zemyora/features/profile/model/referral_model.dart';
import 'package:zemyora/features/profile/model/support_ticket_model.dart';
import 'package:zemyora/features/profile/model/user_profile_model.dart';
import 'package:zemyora/helpers/sp_helper.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/utils/sp_keys.dart' as sp_keys;
import 'package:zemyora/utils/urls.dart';

/// Repository handling Profile tab APIs: account profile, family members,
/// medical history, health documents, memberships, payments, referrals, and language config.
class ProfileRepo {
  final Dio _dio = ApiHelper.dio;

  /// GET /api/v1/accounts/me/
  /// Fetches the authenticated user's account and patient profile and caches key fields locally.
  Future<UserProfileModel> getProfile() async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.get<dynamic>(urlAccountsMe);
    return _parseAndCache(res.data);
  }

  /// PATCH /api/v1/accounts/me/
  /// Updates editable profile fields (e.g. full name, email, country, timezone, language, DOB, gender).
  /// When [photoPath] is provided, sends multipart/form-data with key `photo`.
  Future<UserProfileModel> updateProfile(
    Map<String, dynamic> payload, {
    String? photoPath,
  }) async {
    await ApiHelper.ensureAuthHeader();
    dynamic data = payload;
    if (photoPath != null && photoPath.trim().isNotEmpty) {
      final fileName = photoPath.split(RegExp(r'[/\\]')).last;
      final fields = <String, dynamic>{
        ...payload,
        'photo': await MultipartFile.fromFile(
          photoPath,
          filename: fileName.isNotEmpty ? fileName : 'profile.jpg',
        ),
      };
      data = FormData.fromMap(fields);
    }
    final res = await _dio.patch<dynamic>(
      urlAccountsMe,
      data: data,
    );
    return _parseAndCache(res.data);
  }

  /// PATCH /api/v1/accounts/me/ (multipart/form-data: `photo`)
  /// Uploads a new profile photo (.jpg / .png / .webp) and returns the updated profile with `avatar_url`.
  Future<UserProfileModel> uploadProfilePhoto(String filePath) async {
    await ApiHelper.ensureAuthHeader();
    final fileName = filePath.split(RegExp(r'[/\\]')).last;
    final formData = FormData.fromMap({
      'photo': await MultipartFile.fromFile(
        filePath,
        filename: fileName.isNotEmpty ? fileName : 'profile.jpg',
      ),
    });
    final res = await _dio.patch<dynamic>(
      urlAccountsMe,
      data: formData,
    );
    return _parseAndCache(res.data);
  }

  /// GET /api/v1/accounts/family-members/
  /// Fetches all family members linked to the user's account.
  Future<List<ProfileFamilyMember>> getFamilyMembers() async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.get<dynamic>(urlFamilyMembers);
    final rawList = ApiHelper.extractList(res.data);
    return rawList
        .map<ProfileFamilyMember>((e) => ProfileFamilyMember.fromJson(e))
        .toList();
  }

  /// PATCH /api/v1/accounts/family-members/{id}/
  /// Updates an existing family member's profile details.
  Future<ProfileFamilyMember> updateFamilyMember(
    String id,
    Map<String, dynamic> payload,
  ) async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.patch<dynamic>(
      '$urlFamilyMembers$id/',
      data: payload,
    );
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
    return ProfileFamilyMember.fromJson(map);
  }

  /// DELETE /api/v1/accounts/family-members/{id}/
  /// Deletes a family member from the user's account.
  Future<void> deleteFamilyMember(String id) async {
    await ApiHelper.ensureAuthHeader();
    await _dio.delete<dynamic>('$urlFamilyMembers$id/');
  }

  /// GET /api/v1/health-records/medical-history/ (optional ?patient_profile_id={id})
  /// Fetches medical history (conditions, allergies, medications, surgeries) for self or a family member.
  Future<MedicalHistoryModel> getMedicalHistory({
    String? patientProfileId,
  }) async {
    await ApiHelper.ensureAuthHeader();
    final query = <String, dynamic>{
      if (patientProfileId != null && patientProfileId.isNotEmpty)
        'patient_profile_id': patientProfileId,
    };
    final res = await _dio.get<dynamic>(
      urlMedicalHistory,
      queryParameters: query.isEmpty ? null : query,
    );
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
    return MedicalHistoryModel.fromJson(map);
  }

  /// PATCH /api/v1/health-records/medical-history/ (optional ?patient_profile_id={id})
  /// Updates medical history fields for self or a selected family member.
  Future<MedicalHistoryModel> updateMedicalHistory(
    Map<String, dynamic> payload, {
    String? patientProfileId,
  }) async {
    await ApiHelper.ensureAuthHeader();
    final query = <String, dynamic>{
      if (patientProfileId != null && patientProfileId.isNotEmpty)
        'patient_profile_id': patientProfileId,
    };
    final res = await _dio.patch<dynamic>(
      urlMedicalHistory,
      data: payload,
      queryParameters: query.isEmpty ? null : query,
    );
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
    return MedicalHistoryModel.fromJson(map);
  }

  /// GET /api/v1/health-records/documents/ (optional ?patient_profile_id={id})
  /// Fetches uploaded health reports/documents for self or a selected family member.
  Future<List<HealthReportItem>> getHealthDocuments({
    String? patientProfileId,
    String patientName = '',
  }) async {
    await ApiHelper.ensureAuthHeader();
    final query = <String, dynamic>{
      if (patientProfileId != null && patientProfileId.isNotEmpty)
        'patient_profile_id': patientProfileId,
    };
    final res = await _dio.get<dynamic>(
      urlHealthDocuments,
      queryParameters: query.isEmpty ? null : query,
    );
    final rawList = ApiHelper.extractList(res.data);
    return rawList
        .map<HealthReportItem>(
          (e) => HealthReportItem.fromJson(e, patientName: patientName),
        )
        .toList();
  }

  /// GET /api/v1/health-records/documents/{id}/
  /// Fetches full metadata and details for a single health document.
  Future<HealthReportItem> getHealthDocumentDetail(
    String id, {
    String patientName = '',
    String fallbackReportUrl = '',
  }) async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.get<dynamic>('$urlHealthDocuments$id/');
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
    if ((map['report_url'] ?? '').toString().trim().isEmpty &&
        fallbackReportUrl.isNotEmpty) {
      map['report_url'] = fallbackReportUrl;
    }
    return HealthReportItem.fromJson(map, patientName: patientName);
  }

  /// GET /api/v1/health-records/documents/{id}/download-url/
  /// Fetches the direct/signed download URL for a health document.
  Future<String> getHealthDocumentDownloadUrl(String id) async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.get<dynamic>('$urlHealthDocuments$id/download-url/');
    if (res.data is Map) {
      final map = Map<String, dynamic>.from(res.data as Map);
      return (map['download_url'] ??
              map['url'] ??
              map['report_url'] ??
              map['file_url'] ??
              '')
          .toString()
          .trim();
    }
    return (res.data ?? '').toString().trim();
  }

  /// POST /api/v1/health-records/documents/ (multipart FormData)
  /// Uploads a new PDF/JPG/PNG medical report for self or a selected family member.
  Future<HealthReportItem> uploadHealthDocument({
    required String title,
    required String filePath,
    required String fileName,
    required String category,
    required String recordedDate,
    String? patientProfileId,
    String notes = '',
    String patientName = '',
  }) async {
    await ApiHelper.ensureAuthHeader();
    final fields = <String, dynamic>{
      'title': title,
      'file': await MultipartFile.fromFile(filePath, filename: fileName),
      'category': category,
      'recorded_date': recordedDate,
      if (patientProfileId != null && patientProfileId.isNotEmpty)
        'patient_profile_id': patientProfileId,
      if (notes.trim().isNotEmpty) 'notes': notes.trim(),
    };
    final formData = FormData.fromMap(fields);
    final res = await _dio.post<dynamic>(
      urlHealthDocuments,
      data: formData,
    );
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
    return HealthReportItem.fromJson(map, patientName: patientName);
  }

  /// GET /api/v1/memberships/plans/
  /// Fetches available monthly and yearly membership plans with pricing and benefits.
  Future<List<MembershipPlanModel>> getMembershipPlans() async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.get<dynamic>(urlMembershipPlans);
    final rawList = ApiHelper.extractList(res.data);
    return rawList
        .map<MembershipPlanModel>((e) => MembershipPlanModel.fromJson(e))
        .toList();
  }

  /// POST /api/v1/memberships/subscribe/
  /// Subscribes the user to a chosen membership plan with the selected payment method.
  Future<MembershipSubscribeResponse> subscribeMembership({
    required int planId,
    required String paymentMethod,
  }) async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.post<dynamic>(
      urlMembershipSubscribe,
      data: {
        'plan_id': planId,
        'payment_method': paymentMethod,
      },
    );
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
    return MembershipSubscribeResponse.fromJson(map);
  }

  /// GET /api/v1/memberships/current/
  /// Fetches the user's current active/inactive membership subscription status.
  Future<CurrentMembershipModel> getCurrentMembership() async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.get<dynamic>(urlMembershipCurrent);
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
    return CurrentMembershipModel.fromJson(map);
  }

  /// GET /api/v1/payments/
  /// Fetches the user's complete payment transaction history.
  Future<List<PaymentTransactionItem>> getPayments() async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.get<dynamic>(urlPayments);
    final rawList = ApiHelper.extractList(res.data);
    return rawList
        .map<PaymentTransactionItem>((e) => PaymentTransactionItem.fromJson(e))
        .toList();
  }

  /// GET /api/v1/payments/{paymentId}/
  /// Fetches full transaction and refund details for a single payment order.
  Future<PaymentTransactionItem> getPaymentDetail(String paymentId) async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.get<dynamic>('$urlPayments$paymentId/');
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
    return PaymentTransactionItem.fromJson(map);
  }

  /// GET /api/v1/referrals/me/
  /// Fetches the user's referral code, share link, joined count, and earned rewards.
  Future<ReferralMeModel> getReferralMe() async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.get<dynamic>(urlReferralsMe);
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
    return ReferralMeModel.fromJson(map);
  }

  /// GET /api/v1/referrals/tracking/
  /// Fetches referral activity list and reward transaction history.
  Future<ReferralTrackingModel> getReferralTracking() async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.get<dynamic>(urlReferralsTracking);
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
    return ReferralTrackingModel.fromJson(map);
  }

  /// GET /api/v1/config/languages/
  /// Fetches supported app languages, currencies, and country config from the backend.
  Future<List<LanguageOptionModel>> getLanguages() async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.get<dynamic>(urlConfigLanguages);
    if (res.data is Map && (res.data as Map)['languages'] is List) {
      final list = (res.data as Map)['languages'] as List;
      return list
          .whereType<Map>()
          .map(
            (e) => LanguageOptionModel.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList();
    }
    return ApiHelper.extractList(res.data)
        .map<LanguageOptionModel>((e) => LanguageOptionModel.fromJson(e))
        .toList();
  }

  /// POST /api/v1/support/tickets/
  /// Submits a Help & Support request ticket with category, subject, and message.
  Future<SupportTicketModel> createSupportTicket({
    required String category,
    required String subject,
    required String message,
  }) async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.post<dynamic>(
      urlSupportTickets,
      data: {
        'category': category,
        'subject': subject,
        'message': message,
      },
    );
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
    return SupportTicketModel.fromJson(map);
  }

  /// POST /api/v1/auth/logout/
  /// Invalidates the current user session/refresh token on the backend when signing out.
  Future<void> logout() async {
    await ApiHelper.ensureAuthHeader();
    final refreshToken = await SpHelper.getString(sp_keys.keyRefreshToken);
    await _dio.post<dynamic>(
      urlAuthLogout,
      data: refreshToken != null && refreshToken.isNotEmpty
          ? {'refresh': refreshToken}
          : <String, dynamic>{},
    );
  }

  /// Parses a profile JSON response and persists key user fields into SharedPreferences.
  /// Parses a profile JSON response and persists key user fields into SharedPreferences.
  Future<UserProfileModel> _parseAndCache(dynamic rawData) async {
    final map = rawData is Map
        ? Map<String, dynamic>.from(rawData)
        : <String, dynamic>{};
    final profile = UserProfileModel.fromJson(map);

    if (profile.fullName.isNotEmpty) {
      await SpHelper.saveString(sp_keys.keyUserName, profile.fullName);
    }
    if (profile.email.isNotEmpty) {
      await SpHelper.saveString(sp_keys.keyEmail, profile.email);
    }
    if (profile.phoneE164.isNotEmpty) {
      await SpHelper.saveString(sp_keys.keyUseMobile, profile.phoneE164);
    }
    if (profile.patientProfile != null &&
        profile.patientProfile!.id.isNotEmpty) {
      await SpHelper.saveString(
        sp_keys.keyPatientProfileId,
        profile.patientProfile!.id,
      );
    }

    return profile;
  }
}
