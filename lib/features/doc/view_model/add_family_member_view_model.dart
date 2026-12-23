import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:zemyora/features/doc/view_model/select_patient_view_model.dart';
import 'package:zemyora/providers/view_model.dart';

class AddFamilyMemberViewModel extends ViewModel {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();

  static const List<String> relationships = [
    'Mother',
    'Father',
    'Spouse',
    'Child',
    'Sibling',
    'Other',
  ];

  static const List<String> genders = [
    'Female',
    'Male',
    'Other',
  ];

  String _relationship = 'Mother';
  String _gender = 'Female';
  DateTime? _dateOfBirth = DateTime(1974, 5, 12);
  bool _isAuthorised = true;
  bool _hasSubmitted = false;
  String? _dobError;
  String? _authError;

  String get relationship => _relationship;
  String get gender => _gender;
  DateTime? get dateOfBirth => _dateOfBirth;
  bool get isAuthorised => _isAuthorised;
  String? get dobError => _dobError;
  String? get authError => _authError;

  String get formattedDob => _dateOfBirth == null
      ? 'Select date of birth'
      : DateFormat('d MMM yyyy').format(_dateOfBirth!);

  AutovalidateMode get autovalidateMode => _hasSubmitted
      ? AutovalidateMode.onUserInteraction
      : AutovalidateMode.disabled;

  void setRelationship(String value) {
    _relationship = value;
    notifyListeners();
  }

  void setGender(String value) {
    _gender = value;
    notifyListeners();
  }

  void setDateOfBirth(DateTime date) {
    _dateOfBirth = date;
    _dobError = null;
    notifyListeners();
  }

  void toggleAuthorised() {
    _isAuthorised = !_isAuthorised;
    if (_isAuthorised) {
      _authError = null;
    }
    notifyListeners();
  }

  String? validateName(String? value) {
    if ((value ?? '').trim().isEmpty) {
      return 'Please enter full name.';
    }
    return null;
  }

  String? validateOptionalMobile(String? value) {
    final phone = (value ?? '').trim();
    if (phone.isEmpty) return null;
    if (phone.length < 7) {
      return 'Please enter a valid mobile number.';
    }
    return null;
  }

  void onSave(BuildContext context) {
    _hasSubmitted = true;
    final fieldsValid = formKey.currentState?.validate() ?? false;
    _dobError = _dateOfBirth == null ? 'Please select date of birth.' : null;
    _authError = _isAuthorised
        ? null
        : 'Please confirm you are authorised to manage this profile.';
    notifyListeners();

    if (!fieldsValid || _dobError != null || _authError != null) return;

    FocusScope.of(context).unfocus();
    final newMember = PatientProfile(
      id: 'fam_${DateTime.now().millisecondsSinceEpoch}',
      name: nameController.text.trim(),
      relationship: _relationship,
      dob: formattedDob,
      gender: _gender,
      mobile: mobileController.text.trim().isEmpty
          ? null
          : mobileController.text.trim(),
    );
    Navigator.pop(context, newMember);
  }

  @override
  void dispose() {
    nameController.dispose();
    mobileController.dispose();
    super.dispose();
  }
}
