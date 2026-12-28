import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:zemyora/helpers/sp_helper.dart';
import 'package:zemyora/services/web_api_services.dart';
import 'package:zemyora/utils/sp_keys.dart' as sp_keys;

/// Shared Dio helpers used by feature repositories inside `lib/features/*/repo/`.
class ApiHelper {
  ApiHelper._();

  static Dio get dio => WebAPIService().dio;

  static Future<void> ensureAuthHeader() async {
    final token = await SpHelper.getString(sp_keys.keyToken);
    if (token != null && token.isNotEmpty) {
      dio.options.headers['Authorization'] = 'Bearer $token';
    }
    dio.options.headers['Accept-Language'] = 'en';
  }

  static Future<void> persistAuthSession({
    String? accessToken,
    String? refreshToken,
    Map<String, dynamic>? user,
  }) async {
    if (accessToken != null && accessToken.isNotEmpty) {
      await SpHelper.saveString(sp_keys.keyToken, accessToken);
      dio.options.headers['Authorization'] = 'Bearer $accessToken';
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

  static Future<({String platform, String deviceId})> getDeviceMeta() async {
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

  static List<Map<String, dynamic>> extractList(dynamic data) {
    if (data is List) {
      return data
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    if (data is Map) {
      for (final key in ['results', 'data', 'items', 'tasks', 'slots']) {
        final v = data[key];
        if (v is List) {
          return v
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        }
      }
    }
    return [];
  }

  static String extractError(
    Object error, {
    String fallback = 'Something went wrong.',
  }) {
    if (error is DioException) {
      final resData = error.response?.data;
      if (resData is Map) {
        if (resData['detail'] != null) return resData['detail'].toString();
        if (resData['message'] != null) return resData['message'].toString();
        final errField = resData['error'];
        if (errField is Map && errField['message'] != null) {
          return errField['message'].toString();
        }
        if (errField != null) return errField.toString();
        if (resData.values.isNotEmpty) {
          final first = resData.values.first;
          if (first is List && first.isNotEmpty) return first.first.toString();
          if (first != null) return first.toString();
        }
      }
      if (error.type == DioExceptionType.connectionError ||
          error.type == DioExceptionType.connectionTimeout) {
        return 'Unable to connect. Please check your internet connection.';
      }
    }
    final text = error.toString().replaceFirst('Exception: ', '');
    return text.isEmpty ? fallback : text;
  }
}
