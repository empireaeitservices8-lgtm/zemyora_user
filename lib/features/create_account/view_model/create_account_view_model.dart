import 'package:flutter/material.dart';
import 'package:zemyora/features/login/view/login_screen.dart';
import 'package:zemyora/features/main_page/view/main_page_screen.dart';
import 'package:zemyora/providers/view_model.dart';

class CountryOption {
  final String name;
  final String dialCode;

  const CountryOption({
    required this.name,
    required this.dialCode,
  });
}

class CreateAccountParams {
  final String? dialCode;
  final String? mobileNumber;

  const CreateAccountParams({
    this.dialCode,
    this.mobileNumber,
  });
}

class CreateAccountViewModel extends ViewModel {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  CreateAccountViewModel({CreateAccountParams? params}) {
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
    CountryOption(name: 'India', dialCode: '+91'),
    CountryOption(name: 'United Arab Emirates', dialCode: '+971'),
    CountryOption(name: 'United Kingdom', dialCode: '+44'),
    CountryOption(name: 'United States', dialCode: '+1'),
    CountryOption(name: 'Australia', dialCode: '+61'),
    CountryOption(name: 'Singapore', dialCode: '+65'),
  ];

  CountryOption _selectedCountry = countries.first;
  String _dialCode = countries.first.dialCode;
  bool _acceptedTerms = false;
  bool _hasSubmitted = false;
  String? _termsError;

  CountryOption get selectedCountry => _selectedCountry;
  String get dialCode => _dialCode;
  bool get acceptedTerms => _acceptedTerms;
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

  void onCreateAccount(BuildContext context) {
    _hasSubmitted = true;
    final fieldsValid = formKey.currentState?.validate() ?? false;
    _termsError = _acceptedTerms
        ? null
        : 'Please agree to the Terms of Service and Privacy Policy.';
    notifyListeners();

    if (!fieldsValid || !_acceptedTerms) return;

    FocusScope.of(context).unfocus();
    final target = '$_dialCode ${mobileController.text.trim()}';
    debugPrint(
      'Create account: ${nameController.text.trim()} | ${_selectedCountry.name} | $target | ${emailController.text.trim()}',
    );
    Navigator.pushNamedAndRemoveUntil(
      context,
      MainPageScreen.routeName,
      (route) => false,
    );
  }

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
