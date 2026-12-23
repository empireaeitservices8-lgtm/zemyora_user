import 'package:flutter/material.dart';
import 'package:zemyora/features/otp_verification/view/otp_verification_screen.dart';
import 'package:zemyora/features/otp_verification/view_model/otp_verification_view_model.dart';
import 'package:zemyora/providers/view_model.dart';

class LoginViewModel extends ViewModel {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  String _countryCode = '+91';
  String _selectedLanguage = 'English';
  bool _hasSubmitted = false;

  final TextEditingController mobileController = TextEditingController();

  static const List<String> countryCodes = [
    '+91',
    '+1',
    '+44',
    '+971',
    '+61',
    '+65',
  ];

  static const List<String> languages = [
    'English',
    'Malayalam',
    'Hindi',
  ];

  String get countryCode => _countryCode;
  String get selectedLanguage => _selectedLanguage;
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
    if (phone.length < 7) {
      return 'Please enter a valid mobile number.';
    }
    return null;
  }

  void onSendOtp(BuildContext context) {
    _hasSubmitted = true;
    notifyListeners();
    final isValid = formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    FocusScope.of(context).unfocus();
    final mobile = mobileController.text.trim();
    final target = '$_countryCode $mobile';
    debugPrint('Send OTP requested for: $target');
    Navigator.pushNamed(
      context,
      OtpVerificationScreen.routeName,
      arguments: OtpVerificationParams(
        isEmail: false,
        target: target,
        dialCode: _countryCode,
        mobileNumber: mobile,
      ),
    );
  }

  @override
  void dispose() {
    mobileController.dispose();
    super.dispose();
  }
}
