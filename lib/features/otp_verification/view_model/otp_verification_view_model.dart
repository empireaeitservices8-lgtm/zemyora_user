import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zemyora/features/create_account/view/create_account_screen.dart';
import 'package:zemyora/features/create_account/view_model/create_account_view_model.dart';
import 'package:zemyora/features/main_page/view/main_page_screen.dart';
import 'package:zemyora/providers/view_model.dart';

class OtpVerificationParams {
  final bool isEmail;
  final String target;
  final String? dialCode;
  final String? mobileNumber;

  const OtpVerificationParams({
    required this.isEmail,
    required this.target,
    this.dialCode,
    this.mobileNumber,
  });
}

class OtpVerificationViewModel extends ViewModel {
  static const int otpLength = 6;
  static const int initialResendSeconds = 30;

  final OtpVerificationParams params;
  final List<TextEditingController> controllers =
      List.generate(otpLength, (_) => TextEditingController());
  final List<FocusNode> focusNodes = List.generate(otpLength, (_) => FocusNode());

  Timer? _resendTimer;
  int _secondsRemaining = initialResendSeconds;
  String? _errorMessage;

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

  void onBackspaceOnEmpty(int index) {
    if (index > 0) {
      controllers[index - 1].clear();
      focusNodes[index - 1].requestFocus();
      notifyListeners();
    }
  }

  void onResendCode() {
    if (!canResend) return;
    _errorMessage = null;
    for (final controller in controllers) {
      controller.clear();
    }
    focusNodes.first.requestFocus();
    _startResendTimer();
    debugPrint('Resent OTP to ${params.target}');
    notifyListeners();
  }

  /// Replace with the actual `isNewUser` flag returned by your verify-OTP API.
  /// For local testing: `9876543210` is treated as an existing user (goes to Home);
  /// any other mobile number is treated as a new user (goes to Create Account).
  bool _isNewUser() {
    final digits = (params.mobileNumber ?? params.target)
        .replaceAll(RegExp(r'\D'), '');
    return !digits.endsWith('9876543210');
  }

  void onVerify(BuildContext context) {
    final code = otpCode;
    if (code.length < otpLength) {
      _errorMessage = 'Please enter the 6-digit verification code.';
      notifyListeners();
      return;
    }
    _errorMessage = null;
    notifyListeners();
    FocusScope.of(context).unfocus();
    debugPrint('Verifying OTP $code for ${params.target}');

    if (_isNewUser()) {
      Navigator.pushReplacementNamed(
        context,
        CreateAccountScreen.routeName,
        arguments: CreateAccountParams(
          dialCode: params.dialCode,
          mobileNumber: params.mobileNumber,
        ),
      );
    } else {
      Navigator.pushNamedAndRemoveUntil(
        context,
        MainPageScreen.routeName,
        (route) => false,
      );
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
