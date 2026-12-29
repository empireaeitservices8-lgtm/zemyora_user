import 'package:dio/dio.dart';
import 'package:zemyora/features/create_account/model/complete_profile_model.dart';
import 'package:zemyora/services/firebase_service.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/utils/urls.dart';

/// Repository handling new-user profile completion after OTP verification.
class CreateAccountRepo {
  final Dio _dio = ApiHelper.dio;

  /// POST /api/v1/auth/complete-profile/
  /// Completes registration for a new user using `registration_token` along
  /// with profile details, preferences, FCM token, and device metadata.
  /// Saves the returned JWT access/refresh tokens to local storage.
  Future<CompleteProfileModel> completeProfile({
    required String registrationToken,
    required String fullName,
    required String email,
    required String country,
    required String timezone,
    String language = 'en',
    required String preferredCurrency,
    required bool acceptedTerms,
  }) async {
    try {
      final fcmToken = await FirebaseService.getFcmTokenSilently() ?? '';
      final deviceMeta = await ApiHelper.getDeviceMeta();

      final response = await _dio.post<dynamic>(
        urlAuthCompleteProfile,
        data: {
          'registration_token': registrationToken,
          'full_name': fullName,
          'email': email,
          'country': country,
          'timezone': timezone,
          'language': language,
          'preferred_currency': preferredCurrency,
          'accepted_terms': acceptedTerms,
          'fcm_token': fcmToken,
          'device_platform': deviceMeta.platform,
          'device_id': deviceMeta.deviceId,
        },
      );

      if (response.data is Map) {
        final parsed = CompleteProfileModel.fromJson(
          Map<String, dynamic>.from(response.data as Map),
        );
        await ApiHelper.persistAuthSession(
          accessToken: parsed.accessToken,
          refreshToken: parsed.refreshToken,
          user: parsed.user,
        );
        return parsed;
      }
      throw Exception('Unexpected response from server.');
    } on DioException catch (e) {
      throw Exception(
        ApiHelper.extractError(
          e,
          fallback: 'Failed to complete profile. Please try again.',
        ),
      );
    }
  }
}
