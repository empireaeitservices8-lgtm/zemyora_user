import 'package:dio/dio.dart';
import 'package:zemyora/features/login/model/otp_request_model.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/utils/urls.dart';

class LoginRepo {
  final Dio _dio = ApiHelper.dio;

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
