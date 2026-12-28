import 'dart:developer' as developer;

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  debugPrint('FCM Background Message: ${message.messageId}');
}

class FirebaseService {
  FirebaseService._();

  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  static String? _cachedToken;

  static String? get cachedToken => _cachedToken;

  static Future<void> init() async {
    await Firebase.initializeApp();
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  }

  static Future<String?> getFcmTokenSilently() async {
    if (_cachedToken != null && _cachedToken!.isNotEmpty) {
      return _cachedToken;
    }
    try {
      _cachedToken = await _messaging.getToken();
      return _cachedToken;
    } catch (_) {
      return null;
    }
  }

  static Future<String?> getAndLogFcmToken() async {
    try {
      final settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      debugPrint('FCM Permission status: ${settings.authorizationStatus}');

      final token = await _messaging.getToken();
      _cachedToken = token;
      debugPrint('FCM Token: $token');
      developer.log('FCM Token: $token', name: 'FCM');
      return token;
    } catch (e, stackTrace) {
      debugPrint('Failed to get FCM token: $e');
      developer.log(
        'Failed to get FCM token',
        name: 'FCM',
        error: e,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  static Stream<String> get onTokenRefresh => _messaging.onTokenRefresh;
}
