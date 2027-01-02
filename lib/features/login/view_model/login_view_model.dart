import 'package:flutter/material.dart';
import 'package:zemyora/features/login/repo/login_repo.dart';
import 'package:zemyora/features/otp_verification/view/otp_verification_screen.dart';
import 'package:zemyora/features/otp_verification/view_model/otp_verification_view_model.dart';
import 'package:zemyora/providers/view_model.dart';

/// ViewModel for Login View Model in the Login & Authentication feature.
/// Uses APIs: POST /api/v1/auth/otp/request/.
class LoginViewModel extends ViewModel {
  final LoginRepo _repo = LoginRepo();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  String _countryCode = '+91';
  String _selectedLanguage = 'English';
  bool _hasSubmitted = false;
  bool _isSendingOtp = false;

  final TextEditingController mobileController = TextEditingController();

  static const List<String> countryCodes = [
    '+91',
    '+1',
    '+44',
    '+971',
    '+61',
    '+65',
  ];

  static const Map<String, String> _dialCodeToCountry = {
    '+91': 'IN',
    '+1': 'US',
    '+44': 'GB',
    '+971': 'AE',
    '+61': 'AU',
    '+65': 'SG',
  };

  static const List<String> languages = [
    'English',
    'Malayalam',
    'Hindi',
  ];

  String get countryCode => _countryCode;
  String get countryIso => _dialCodeToCountry[_countryCode] ?? 'IN';
  String get selectedLanguage => _selectedLanguage;
  bool get isSendingOtp => _isSendingOtp;

  AutovalidateMode get autovalidateMode => _hasSubmitted
      ? AutovalidateMode.onUserInteraction
      : AutovalidateMode.disabled;

  void setCountryCode(String code) {
    if (_countryCode == code) return;
    _countryCode = code;
    notifyListeners();
  }

  void setLanguage(String language) {
    if (_selectedLanguage == language) return;
    _selectedLanguage = language;
    notifyListeners();
  }

  String? validateMobile(String? value) {
    final phone = (value ?? '').trim();
    if (phone.isEmpty) {
      return 'Please enter your mobile number.';
    }
    if (phone.length != 10) {
      return 'Please enter a valid 10-digit mobile number.';
    }
    return null;
  }

  /// Handles onSendOtp by calling POST /api/v1/auth/otp/request/.
  Future<void> onSendOtp(BuildContext context) async {
    if (_isSendingOtp) return;

    _hasSubmitted = true;
    notifyListeners();
    final isValid = formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    FocusScope.of(context).unfocus();
    final mobile = mobileController.text.trim();
    final identifier = '$_countryCode$mobile';
    final displayTarget = '$_countryCode $mobile';

    _isSendingOtp = true;
    notifyListeners();

    try {
      final response = await _repo.requestOtp(
        identifier: identifier,
        channel: 'SMS',
        purpose: 'LOGIN',
        country: countryIso,
      );

      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(duration: const Duration(seconds: 1), 
            content: Text(response.detail),
            backgroundColor: const Color(0xFF3E5F4A),
            behavior: SnackBarBehavior.floating,
          ),
        );

      Navigator.pushNamed(
        context,
        OtpVerificationScreen.routeName,
        arguments: OtpVerificationParams(
          isEmail: false,
          target: displayTarget,
          dialCode: _countryCode,
          mobileNumber: mobile,
          country: countryIso,
          expiresAt: response.expiresAt,
          devOtp: response.otp,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      final msg = e.toString().replaceFirst('Exception: ', '');
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(duration: const Duration(seconds: 1), 
            content: Text(msg),
            backgroundColor: const Color(0xFFC62828),
            behavior: SnackBarBehavior.floating,
          ),
        );
    } finally {
      _isSendingOtp = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    mobileController.dispose();
    super.dispose();
  }
}
