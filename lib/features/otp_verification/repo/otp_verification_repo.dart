import 'package:dio/dio.dart';
import 'package:zemyora/features/login/repo/login_repo.dart';
import 'package:zemyora/features/otp_verification/model/otp_verify_model.dart';
import 'package:zemyora/services/firebase_service.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/utils/urls.dart';

class OtpVerificationRepo {
  final Dio _dio = ApiHelper.dio;
  final LoginRepo _loginRepo = LoginRepo();

  Future<void> resendOtp({
    required String identifier,
    String channel = 'SMS',
    String purpose = 'LOGIN',
    String country = 'IN',
  }) async {
    await _loginRepo.requestOtp(
      identifier: identifier,
      channel: channel,
      purpose: purpose,
      country: country,
    );
  }

  Future<OtpVerifyModel> verifyOtp({
    required String identifier,
    required String code,
    String channel = 'SMS',
    String purpose = 'LOGIN',
    String country = 'IN',
  }) async {
    try {
      final fcmToken = await FirebaseService.getFcmTokenSilently() ?? '';
      final deviceMeta = await ApiHelper.getDeviceMeta();

      final response = await _dio.post<dynamic>(
        urlAuthVerifyOtp,
        data: {
          'identifier': identifier,
          'channel': channel,
          'purpose': purpose,
          'code': code,
          'country': country,
          'fcm_token': fcmToken,
          'device_platform': deviceMeta.platform,
          'device_id': deviceMeta.deviceId,
        },
      );

      if (response.data is Map) {
        final data = Map<String, dynamic>.from(response.data as Map);
        final parsed = OtpVerifyModel.fromJson(data);
        if (parsed.isAlreadyRegistered) {
          final tokensMap = parsed.tokens;
          final access = (tokensMap?['access'] ??
                  tokensMap?['access_token'] ??
                  data['access'] ??
                  data['token'])
              ?.toString();
          final refresh = (tokensMap?['refresh'] ??
                  tokensMap?['refresh_token'] ??
                  data['refresh'])
              ?.toString();
          await ApiHelper.persistAuthSession(
            accessToken: access,
            refreshToken: refresh,
            user: parsed.user,
          );
        }
        return parsed;
      }
      throw Exception('Unexpected response from server.');
    } on DioException catch (e) {
      throw Exception(
        ApiHelper.extractError(e, fallback: 'Invalid or expired OTP.'),
      );
    }
  }
}
