import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:zemyora/helpers/sp_helper.dart';
import 'package:zemyora/services/firebase_service.dart';
import 'package:zemyora/services/web_api_services.dart';
import 'package:zemyora/utils/sp_keys.dart' as sp_keys;
import 'package:zemyora/utils/urls.dart';

class OtpRequestResponse {
  final String detail;
  final String? expiresAt;
  final String? channel;
  final String? otp;

  const OtpRequestResponse({
    required this.detail,
    this.expiresAt,
    this.channel,
    this.otp,
  });

  factory OtpRequestResponse.fromJson(Map<String, dynamic> json) {
    return OtpRequestResponse(
      detail: (json['detail'] ?? 'OTP sent successfully.').toString(),
      expiresAt: json['expires_at']?.toString(),
      channel: json['channel']?.toString(),
      otp: json['otp']?.toString(),
    );
  }
}

class OtpVerifyResponse {
  final bool isAlreadyRegistered;
  final String? registrationToken;
  final String? identifier;
  final String? channel;
  final Map<String, dynamic>? tokens;
  final Map<String, dynamic>? user;

  const OtpVerifyResponse({
    required this.isAlreadyRegistered,
    this.registrationToken,
    this.identifier,
    this.channel,
    this.tokens,
    this.user,
  });

  factory OtpVerifyResponse.fromJson(Map<String, dynamic> json) {
    return OtpVerifyResponse(
      isAlreadyRegistered: json['is_already_registered'] == true,
      registrationToken: json['registration_token']?.toString(),
      identifier: json['identifier']?.toString(),
      channel: json['channel']?.toString(),
      tokens: json['tokens'] is Map
          ? Map<String, dynamic>.from(json['tokens'] as Map)
          : null,
      user: json['user'] is Map
          ? Map<String, dynamic>.from(json['user'] as Map)
          : null,
    );
  }
}

class CompleteProfileResponse {
  final String? accessToken;
  final String? refreshToken;
  final Map<String, dynamic>? user;

  const CompleteProfileResponse({
    this.accessToken,
    this.refreshToken,
    this.user,
  });

  factory CompleteProfileResponse.fromJson(Map<String, dynamic> json) {
    final tokensMap = json['tokens'] is Map
        ? Map<String, dynamic>.from(json['tokens'] as Map)
        : null;
    final access = (tokensMap?['access'] ??
            tokensMap?['access_token'] ??
            json['access'] ??
            json['access_token'] ??
            json['token'])
        ?.toString();
    final refresh = (tokensMap?['refresh'] ??
            tokensMap?['refresh_token'] ??
            json['refresh'] ??
            json['refresh_token'])
        ?.toString();
    return CompleteProfileResponse(
      accessToken: access,
      refreshToken: refresh,
      user: json['user'] is Map
          ? Map<String, dynamic>.from(json['user'] as Map)
          : null,
    );
  }
}

class AuthService {
  AuthService._();

  static final Dio _dio = WebAPIService().dio;

  static Future<OtpRequestResponse> requestOtp({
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

      final data = response.data;
      if (data is Map<String, dynamic>) {
        return OtpRequestResponse.fromJson(data);
      }
      return const OtpRequestResponse(detail: 'OTP sent successfully.');
    } on DioException catch (e) {
      throw Exception(_extractErrorMessage(e, 'Failed to send OTP.'));
    }
  }

  static Future<OtpVerifyResponse> verifyOtp({
    required String identifier,
    required String code,
    String channel = 'SMS',
    String purpose = 'LOGIN',
    String country = 'IN',
  }) async {
    try {
      final fcmToken = await FirebaseService.getFcmTokenSilently() ?? '';
      final deviceMeta = await _getDeviceMeta();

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

      final data = response.data;
      if (data is Map<String, dynamic>) {
        final parsed = OtpVerifyResponse.fromJson(data);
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
          await _persistAuthSession(
            accessToken: access,
            refreshToken: refresh,
            user: parsed.user,
          );
        }
        return parsed;
      }
      throw Exception('Unexpected response from server.');
    } on DioException catch (e) {
      throw Exception(_extractErrorMessage(e, 'Invalid or expired OTP.'));
    }
  }

  static Future<CompleteProfileResponse> completeProfile({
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
      final deviceMeta = await _getDeviceMeta();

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

      final data = response.data;
      if (data is Map<String, dynamic>) {
        final parsed = CompleteProfileResponse.fromJson(data);
        await _persistAuthSession(
          accessToken: parsed.accessToken,
          refreshToken: parsed.refreshToken,
          user: parsed.user,
        );
        return parsed;
      }
      throw Exception('Unexpected response from server.');
    } on DioException catch (e) {
      throw Exception(
        _extractErrorMessage(e, 'Failed to complete profile. Please try again.'),
      );
    }
  }

  /// Reads the saved access token via [SpHelper] and attaches it to Dio headers.
  static Future<String?> getSavedToken() async {
    final token = await SpHelper.getString(sp_keys.keyToken);
    if (token != null && token.isNotEmpty) {
      _dio.options.headers['Authorization'] = 'Bearer $token';
      return token;
    }
    return null;
  }

  static Future<void> _persistAuthSession({
    String? accessToken,
    String? refreshToken,
    Map<String, dynamic>? user,
  }) async {
    if (accessToken != null && accessToken.isNotEmpty) {
      await SpHelper.saveString(sp_keys.keyToken, accessToken);
      _dio.options.headers['Authorization'] = 'Bearer $accessToken';
    }
    if (refreshToken != null && refreshToken.isNotEmpty) {
      await SpHelper.saveString(sp_keys.keyRefreshToken, refreshToken);
    }
    if (user != null) {
      final name = (user['full_name'] ?? user['name'])?.toString();
      final email = user['email']?.toString();
      final id = user['id']?.toString();
      final patientProfile = user['patient_profile'];
      final patientProfileId = patientProfile is Map
          ? patientProfile['id']?.toString()
          : user['patient_profile_id']?.toString();
      if (name != null && name.isNotEmpty) {
        await SpHelper.saveString(sp_keys.keyUserName, name);
      }
      if (email != null && email.isNotEmpty) {
        await SpHelper.saveString(sp_keys.keyEmail, email);
      }
      if (id != null && id.isNotEmpty) {
        await SpHelper.saveString(sp_keys.keyUserId, id);
      }
      if (patientProfileId != null && patientProfileId.isNotEmpty) {
        await SpHelper.saveString(
          sp_keys.keyPatientProfileId,
          patientProfileId,
        );
      }
    }
  }

  static Future<({String platform, String deviceId})> _getDeviceMeta() async {
    final deviceInfo = DeviceInfoPlugin();
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        final android = await deviceInfo.androidInfo;
        return (
          platform: 'ANDROID',
          deviceId: android.id.isNotEmpty ? android.id : 'device-001',
        );
      }
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final ios = await deviceInfo.iosInfo;
        return (
          platform: 'IOS',
          deviceId: (ios.identifierForVendor?.isNotEmpty ?? false)
              ? ios.identifierForVendor!
              : 'device-001',
        );
      }
    } catch (_) {}
    return (platform: 'ANDROID', deviceId: 'device-001');
  }

  static String _extractErrorMessage(DioException e, String fallback) {
    final resData = e.response?.data;
    if (resData is Map) {
      if (resData['detail'] != null) {
        return resData['detail'].toString();
      }
      if (resData['message'] != null) {
        return resData['message'].toString();
      }
      if (resData.values.isNotEmpty) {
        final firstVal = resData.values.first;
        if (firstVal is List && firstVal.isNotEmpty) {
          return firstVal.first.toString();
        }
        if (firstVal != null) {
          return firstVal.toString();
        }
      }
    } else if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout) {
      return 'Unable to connect. Please check your internet connection.';
    }
    return fallback;
  }
}
