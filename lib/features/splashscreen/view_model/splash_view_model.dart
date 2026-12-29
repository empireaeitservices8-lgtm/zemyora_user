import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:zemyora/providers/view_model.dart';
import 'package:zemyora/services/auth_service.dart';
import 'package:zemyora/services/firebase_service.dart';

/// ViewModel for Splash View Model in the Splash & Session Bootstrap feature.
class SplashViewModel extends ViewModel {
  StreamSubscription<String>? _tokenRefreshSub;
  String? _fcmToken;

  String? get fcmToken => _fcmToken;

  Future<void> init({
    required ValueChanged<bool> onReady,
    Duration minSplashDuration = const Duration(milliseconds: 2200),
  }) async {
    final splashTimer = Future<void>.delayed(minSplashDuration);
    final tokenFuture = AuthService.getSavedToken();

    await Future.wait([
      splashTimer,
      _initFcmToken(),
      tokenFuture,
    ]);

    final savedToken = await tokenFuture;
    final isLoggedIn = savedToken != null && savedToken.isNotEmpty;
    onReady(isLoggedIn);
  }

  Future<void> _initFcmToken() async {
    _fcmToken = await FirebaseService.getAndLogFcmToken();
    notifyListeners();

    _tokenRefreshSub?.cancel();
    _tokenRefreshSub = FirebaseService.onTokenRefresh.listen((newToken) {
      _fcmToken = newToken;
      debugPrint('FCM Token refreshed: $newToken');
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _tokenRefreshSub?.cancel();
    super.dispose();
  }
}
