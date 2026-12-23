import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:zemyora/features/doc/view/add_family_member_screen.dart';
import 'package:zemyora/features/doc/view/review_and_pay_screen.dart';
import 'package:zemyora/features/doc/view_model/doc_view_model.dart';
import 'package:zemyora/features/doc/view_model/doctor_profile_view_model.dart';
import 'package:zemyora/features/doc/view_model/review_and_pay_view_model.dart';
import 'package:zemyora/providers/view_model.dart';

class PatientProfile {
  final String id;
  final String name;
  final String relationship;
  final String? dob;
  final String? gender;
  final String? mobile;

  const PatientProfile({
    required this.id,
    required this.name,
    required this.relationship,
    this.dob,
    this.gender,
    this.mobile,
  });

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'P';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

class SelectPatientParams {
  final DoctorModel doctor;
  final DateTime selectedDate;
  final String selectedSlot;
  final ConsultationType consultationType;

  const SelectPatientParams({
    required this.doctor,
    required this.selectedDate,
    required this.selectedSlot,
    required this.consultationType,
  });
}

class SelectPatientViewModel extends ViewModel {
  final SelectPatientParams params;
  final TextEditingController reasonController = TextEditingController();

  final List<PatientProfile> _patients = [
    const PatientProfile(
      id: 'self',
      name: 'Anaya Menon',
      relationship: 'Myself',
    ),
    const PatientProfile(
      id: 'fam_1',
      name: 'Lakshmi Menon',
      relationship: 'Mother',
    ),
  ];

  int _selectedIndex = 0;
  final List<String> _uploadedReports = [];

  SelectPatientViewModel({required this.params});

  List<PatientProfile> get patients => List.unmodifiable(_patients);
  int get selectedIndex => _selectedIndex;
  PatientProfile get selectedPatient => _patients[_selectedIndex];
  List<String> get uploadedReports => List.unmodifiable(_uploadedReports);

  void selectPatient(int index) {
    if (_selectedIndex == index) return;
    _selectedIndex = index;
    notifyListeners();
  }

  Future<void> onAddFamilyMember(BuildContext context) async {
    final result = await Navigator.pushNamed(
      context,
      AddFamilyMemberScreen.routeName,
    );
    if (result is PatientProfile) {
      _patients.add(result);
      _selectedIndex = _patients.length - 1;
      notifyListeners();
    }
  }

  Future<void> onUploadReports() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
        allowMultiple: true,
      );
      if (result != null && result.files.isNotEmpty) {
        for (final file in result.files) {
          if (file.name.isNotEmpty && !_uploadedReports.contains(file.name)) {
            _uploadedReports.add(file.name);
          }
        }
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Report upload failed: $e');
    }
  }

  void removeReport(String fileName) {
    _uploadedReports.remove(fileName);
    notifyListeners();
  }

  void onContinueToPayment(BuildContext context) {
    FocusScope.of(context).unfocus();
    Navigator.pushNamed(
      context,
      ReviewAndPayScreen.routeName,
      arguments: ReviewAndPayParams(
        doctor: params.doctor,
        selectedDate: params.selectedDate,
        selectedSlot: params.selectedSlot,
        consultationType: params.consultationType,
        patient: selectedPatient,
        reason: reasonController.text.trim(),
        reportNames: List<String>.from(_uploadedReports),
      ),
    );
  }

  @override
  void dispose() {
    reasonController.dispose();
    super.dispose();
  }
}
