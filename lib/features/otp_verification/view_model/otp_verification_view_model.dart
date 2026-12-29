import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zemyora/features/create_account/view/create_account_screen.dart';
import 'package:zemyora/features/create_account/view_model/create_account_view_model.dart';
import 'package:zemyora/features/main_page/view/main_page_screen.dart';
import 'package:zemyora/features/otp_verification/model/otp_verify_model.dart';
import 'package:zemyora/features/otp_verification/repo/otp_verification_repo.dart';
import 'package:zemyora/providers/view_model.dart';

export 'package:zemyora/features/otp_verification/model/otp_verify_model.dart';

/// ViewModel for Otp Verification View Model in the OTP Verification feature.
/// Uses APIs: POST /api/v1/auth/otp/request/, POST /api/v1/auth/otp/verify/.
class OtpVerificationViewModel extends ViewModel {
  final OtpVerificationRepo _repo = OtpVerificationRepo();
  static const int otpLength = 4;
  static const int initialResendSeconds = 30;

  final OtpVerificationParams params;
  final List<TextEditingController> controllers =
      List.generate(otpLength, (_) => TextEditingController());
  final List<FocusNode> focusNodes = List.generate(otpLength, (_) => FocusNode());

  Timer? _resendTimer;
  int _secondsRemaining = initialResendSeconds;
  String? _errorMessage;
  bool _isVerifying = false;

  OtpVerificationViewModel({required this.params}) {
    for (final node in focusNodes) {
      node.addListener(notifyListeners);
    }
    _startResendTimer();
  }

  bool get isEmail => params.isEmail;
  int get secondsRemaining => _secondsRemaining;
  bool get canResend => _secondsRemaining == 0;
  String? get errorMessage => _errorMessage;
  bool get isVerifying => _isVerifying;

  String get otpCode => controllers.map((c) => c.text.trim()).join();

  String get formattedTimer {
    final mins = (_secondsRemaining ~/ 60).toString().padLeft(2, '0');
    final secs = (_secondsRemaining % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  String get maskedTarget {
    final raw = params.target.trim();
    if (raw.isEmpty) {
      return isEmail ? 'a••••a@example.com' : '+91 ••••• ••210';
    }
    if (isEmail) {
      final atIndex = raw.indexOf('@');
      if (atIndex <= 1) return raw;
      final local = raw.substring(0, atIndex);
      final domain = raw.substring(atIndex);
      if (local.length == 2) {
        return '${local[0]}•${local[1]}$domain';
      }
      return '${local[0]}••••${local[local.length - 1]}$domain';
    } else {
      // Split optional country code prefix like "+91 9876543210"
      final parts = raw.split(' ');
      final prefix = parts.length > 1 ? '${parts.first} ' : '';
      final digits = parts.length > 1 ? parts.sublist(1).join() : raw;
      if (digits.length <= 3) return '$prefix$digits';
      final last3 = digits.substring(digits.length - 3);
      return '$prefix••••• ••$last3';
    }
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    _secondsRemaining = initialResendSeconds;
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        _secondsRemaining--;
        notifyListeners();
      } else {
        timer.cancel();
      }
    });
  }

  /// Handles user action: on digit changed.
  void onDigitChanged(int index, String value) {
    _errorMessage = null;
    final digits = value.replaceAll(RegExp(r'\D'), '');

    // Handle pasting a full/multi-digit code into any box
    if (digits.length > 1) {
      for (int i = 0; i < otpLength; i++) {
        controllers[i].text = i < digits.length ? digits[i] : '';
      }
      final nextIndex =
          digits.length >= otpLength ? otpLength - 1 : digits.length;
      focusNodes[nextIndex].requestFocus();
      notifyListeners();
      return;
    }

    controllers[index].text = digits;
    controllers[index].selection = TextSelection.fromPosition(
      TextPosition(offset: controllers[index].text.length),
    );

    if (digits.isNotEmpty && index < otpLength - 1) {
      focusNodes[index + 1].requestFocus();
    }
    notifyListeners();
  }

  /// Handles onBackspaceOnEmpty by calling POST /api/v1/auth/otp/request/.
  void onBackspaceOnEmpty(int index) {
    if (index > 0) {
      controllers[index - 1].clear();
      focusNodes[index - 1].requestFocus();
      notifyListeners();
    }
  }

  /// Handles onResendCode by calling POST /api/v1/auth/otp/request/.
  Future<void> onResendCode() async {
    if (!canResend) return;
    _errorMessage = null;
    for (final controller in controllers) {
      controller.clear();
    }
    focusNodes.first.requestFocus();
    _startResendTimer();
    notifyListeners();

    if (!isEmail && params.dialCode != null && params.mobileNumber != null) {
      try {
        await _repo.resendOtp(
          identifier: '${params.dialCode}${params.mobileNumber}',
          channel: 'SMS',
          purpose: 'LOGIN',
          country: params.country ?? 'IN',
        );
      } catch (e) {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        notifyListeners();
      }
    }
  }

  /// Handles onVerify by calling POST /api/v1/auth/otp/verify/.
  Future<void> onVerify(BuildContext context) async {
    if (_isVerifying) return;

    final code = otpCode;
    if (code.length < otpLength) {
      _errorMessage = 'Please enter the 4-digit verification code.';
      notifyListeners();
      return;
    }

    _errorMessage = null;
    _isVerifying = true;
    notifyListeners();
    FocusScope.of(context).unfocus();

    final identifier = (params.dialCode != null && params.mobileNumber != null)
        ? '${params.dialCode}${params.mobileNumber}'
        : params.target.replaceAll(' ', '');

    try {
      final response = await _repo.verifyOtp(
        identifier: identifier,
        code: code,
        channel: isEmail ? 'EMAIL' : 'SMS',
        purpose: 'LOGIN',
        country: params.country ?? 'IN',
      );

      if (!context.mounted) return;

      if (!response.isAlreadyRegistered) {
        Navigator.pushReplacementNamed(
          context,
          CreateAccountScreen.routeName,
          arguments: CreateAccountParams(
            dialCode: params.dialCode,
            mobileNumber: params.mobileNumber,
            registrationToken: response.registrationToken,
            identifier: response.identifier ?? identifier,
            country: params.country ?? 'IN',
          ),
        );
      } else {
        Navigator.pushNamedAndRemoveUntil(
          context,
          MainPageScreen.routeName,
          (route) => false,
        );
      }
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    } finally {
      _isVerifying = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    for (final controller in controllers) {
      controller.dispose();
    }
    for (final node in focusNodes) {
      node.removeListener(notifyListeners);
      node.dispose();
    }
    super.dispose();
  }
}
