import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:zemyora/features/doc/model/patient_profile_model.dart';
import 'package:zemyora/features/doc/repo/doc_repo.dart';
import 'package:zemyora/providers/view_model.dart';
import 'package:zemyora/utils/api_helper.dart';

class AddFamilyMemberViewModel extends ViewModel {
  final DocRepo _repo = DocRepo();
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

  static const Map<String, String> _relationshipApiMap = {
    'Mother': 'PARENT',
    'Father': 'PARENT',
    'Spouse': 'SPOUSE',
    'Child': 'CHILD',
    'Sibling': 'SIBLING',
    'Other': 'OTHER',
  };

  static const List<String> genders = [
    'Female',
    'Male',
    'Other',
  ];

  String _relationship = 'Mother';
  String _gender = 'Female';
  DateTime? _dateOfBirth;
  bool _isAuthorised = true;
  bool _hasSubmitted = false;
  bool _isSaving = false;
  String? _dobError;
  String? _authError;

  String get relationship => _relationship;
  String get gender => _gender;
  DateTime? get dateOfBirth => _dateOfBirth;
  bool get isAuthorised => _isAuthorised;
  bool get isSaving => _isSaving;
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

  Future<void> onSave(BuildContext context) async {
    if (_isSaving) return;

    _hasSubmitted = true;
    final fieldsValid = formKey.currentState?.validate() ?? false;
    _dobError = _dateOfBirth == null ? 'Please select date of birth.' : null;
    _authError = _isAuthorised
        ? null
        : 'Please confirm you are authorised to manage this profile.';
    notifyListeners();

    if (!fieldsValid || _dobError != null || _authError != null) return;

    FocusScope.of(context).unfocus();
    _isSaving = true;
    notifyListeners();

    try {
      final rawPhone = mobileController.text.trim();
      final phoneE164 = rawPhone.isEmpty
          ? null
          : rawPhone.startsWith('+')
              ? rawPhone
              : '+91$rawPhone';

      final created = await _repo.addFamilyMember(
        fullName: nameController.text.trim(),
        relationship: _relationshipApiMap[_relationship] ?? 'OTHER',
        dateOfBirth: DateFormat('yyyy-MM-dd').format(_dateOfBirth!),
        gender: _gender.toUpperCase(),
        phoneE164: phoneE164,
        isAuthorized: _isAuthorised,
      );

      if (!context.mounted) return;
      final newMember = created ??
          PatientProfile(
            id: 'fam_${DateTime.now().millisecondsSinceEpoch}',
            patientProfileId: '',
            name: nameController.text.trim(),
            relationship: _relationship,
            dob: formattedDob,
            gender: _gender,
            mobile: phoneE164,
          );
      Navigator.pop(context, newMember);
    } catch (e) {
      if (!context.mounted) return;
      final msg = ApiHelper.extractError(
        e,
        fallback: 'Failed to save family member.',
      );
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(msg),
            backgroundColor: const Color(0xFFC62828),
            behavior: SnackBarBehavior.floating,
          ),
        );
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    mobileController.dispose();
    super.dispose();
  }
}
