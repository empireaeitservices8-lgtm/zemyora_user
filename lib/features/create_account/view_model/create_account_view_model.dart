import 'package:flutter/material.dart';
import 'package:zemyora/features/create_account/model/complete_profile_model.dart';
import 'package:zemyora/features/create_account/repo/create_account_repo.dart';
import 'package:zemyora/features/login/view/login_screen.dart';
import 'package:zemyora/features/main_page/view/main_page_screen.dart';
import 'package:zemyora/providers/view_model.dart';

export 'package:zemyora/features/create_account/model/complete_profile_model.dart';

/// ViewModel for Create Account View Model in the Account Registration feature.
/// Uses APIs: POST /api/v1/auth/complete-profile/.
class CreateAccountViewModel extends ViewModel {
  final CreateAccountRepo _repo = CreateAccountRepo();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  final String? registrationToken;
  final String? identifier;

  CreateAccountViewModel({CreateAccountParams? params})
      : registrationToken = params?.registrationToken,
        identifier = params?.identifier {
    if (params?.dialCode != null && params!.dialCode!.isNotEmpty) {
      _dialCode = params.dialCode!;
      final matched = countries.where((c) => c.dialCode == _dialCode);
      if (matched.isNotEmpty) {
        _selectedCountry = matched.first;
      }
    }
    if (params?.mobileNumber != null && params!.mobileNumber!.isNotEmpty) {
      mobileController.text = params.mobileNumber!;
    }
  }

  static const List<CountryOption> countries = [
    CountryOption(
      name: 'India',
      dialCode: '+91',
      isoCode: 'IN',
      timezone: 'Asia/Kolkata',
      currency: 'INR',
    ),
    CountryOption(
      name: 'United Arab Emirates',
      dialCode: '+971',
      isoCode: 'AE',
      timezone: 'Asia/Dubai',
      currency: 'AED',
    ),
    CountryOption(
      name: 'United Kingdom',
      dialCode: '+44',
      isoCode: 'GB',
      timezone: 'Europe/London',
      currency: 'GBP',
    ),
    CountryOption(
      name: 'United States',
      dialCode: '+1',
      isoCode: 'US',
      timezone: 'America/New_York',
      currency: 'USD',
    ),
    CountryOption(
      name: 'Australia',
      dialCode: '+61',
      isoCode: 'AU',
      timezone: 'Australia/Sydney',
      currency: 'AUD',
    ),
    CountryOption(
      name: 'Singapore',
      dialCode: '+65',
      isoCode: 'SG',
      timezone: 'Asia/Singapore',
      currency: 'SGD',
    ),
  ];

  CountryOption _selectedCountry = countries.first;
  String _dialCode = countries.first.dialCode;
  bool _acceptedTerms = false;
  bool _hasSubmitted = false;
  bool _isSubmitting = false;
  String? _termsError;

  CountryOption get selectedCountry => _selectedCountry;
  String get dialCode => _dialCode;
  bool get acceptedTerms => _acceptedTerms;
  bool get isSubmitting => _isSubmitting;
  String? get termsError => _termsError;
  AutovalidateMode get autovalidateMode => _hasSubmitted
      ? AutovalidateMode.onUserInteraction
      : AutovalidateMode.disabled;

  void setCountry(CountryOption country) {
    _selectedCountry = country;
    _dialCode = country.dialCode;
    notifyListeners();
  }

  void setDialCode(String code) {
    if (_dialCode == code) return;
    _dialCode = code;
    notifyListeners();
  }

  /// Toggles UI/feature state (toggle accepted terms).
  void toggleAcceptedTerms() {
    _acceptedTerms = !_acceptedTerms;
    if (_acceptedTerms) {
      _termsError = null;
    }
    notifyListeners();
  }

  String? validateName(String? value) {
    if ((value ?? '').trim().isEmpty) {
      return 'Please enter your full name.';
    }
    return null;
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

  String? validateEmail(String? value) {
    final email = (value ?? '').trim();
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (email.isEmpty) {
      return 'Please enter your email address.';
    }
    if (!emailRegex.hasMatch(email)) {
      return 'Please enter a valid email address.';
    }
    return null;
  }

  /// Handles onCreateAccount by calling POST /api/v1/auth/complete-profile/.
  Future<void> onCreateAccount(BuildContext context) async {
    if (_isSubmitting) return;

    _hasSubmitted = true;
    final fieldsValid = formKey.currentState?.validate() ?? false;
    _termsError = _acceptedTerms
        ? null
        : 'Please agree to the Terms of Service and Privacy Policy.';
    notifyListeners();

    if (!fieldsValid || !_acceptedTerms) return;

    FocusScope.of(context).unfocus();
    _isSubmitting = true;
    notifyListeners();

    try {
      await _repo.completeProfile(
        registrationToken: registrationToken ?? '',
        fullName: nameController.text.trim(),
        email: emailController.text.trim(),
        country: _selectedCountry.isoCode,
        timezone: _selectedCountry.timezone,
        language: 'en',
        preferredCurrency: _selectedCountry.currency,
        acceptedTerms: _acceptedTerms,
      );

      if (!context.mounted) return;
      Navigator.pushNamedAndRemoveUntil(
        context,
        MainPageScreen.routeName,
        (route) => false,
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
      _isSubmitting = false;
      notifyListeners();
    }
  }

  /// Handles user action: on sign in.
  void onSignIn(BuildContext context) {
    Navigator.pushReplacementNamed(context, LoginScreen.routeName);
  }

  @override
  void dispose() {
    nameController.dispose();
    mobileController.dispose();
    emailController.dispose();
    super.dispose();
  }
}
