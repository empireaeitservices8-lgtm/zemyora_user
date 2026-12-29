import 'package:dio/dio.dart';
import 'package:zemyora/features/login/model/otp_request_model.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/utils/urls.dart';

/// Repository handling authentication OTP request APIs for the Login flow.
class LoginRepo {
  final Dio _dio = ApiHelper.dio;

  /// POST /api/v1/auth/otp/request/
  /// Requests a 4-digit login OTP to be sent to the user's phone number via SMS.
  Future<OtpRequestModel> requestOtp({
    required String identifier,
    String channel = 'SMS',
    String purpose = 'LOGIN',
    String country = 'IN',
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        urlAuthRequestOtp,
        data: {
          'identifier': identifier,
          'channel': channel,
          'purpose': purpose,
          'country': country,
        },
      );
      if (response.data is Map) {
        return OtpRequestModel.fromJson(
          Map<String, dynamic>.from(response.data as Map),
        );
      }
      return const OtpRequestModel(detail: 'OTP sent successfully.');
    } on DioException catch (e) {
      throw Exception(
        ApiHelper.extractError(e, fallback: 'Failed to send OTP.'),
      );
    }
  }
}
