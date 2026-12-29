import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:zemyora/features/doc/model/patient_profile_model.dart';
import 'package:zemyora/features/doc/model/review_and_pay_model.dart';
import 'package:zemyora/features/doc/repo/doc_repo.dart';
import 'package:zemyora/features/doc/view/add_family_member_screen.dart';
import 'package:zemyora/features/doc/view/review_and_pay_screen.dart';
import 'package:zemyora/providers/view_model.dart';

export 'package:zemyora/features/doc/model/patient_profile_model.dart';

/// ViewModel for Select Patient View Model in the Doctor Consultation & Booking feature.
/// Uses APIs: GET /api/v1/accounts/me/ & /api/v1/accounts/family-members/, POST /api/v1/health-records/documents/.
class SelectPatientViewModel extends ViewModel {
  final DocRepo _repo = DocRepo();
  final SelectPatientParams params;
  final TextEditingController reasonController = TextEditingController();

  List<PatientProfile> _patients = [];
  int _selectedIndex = 0;
  bool _isLoadingPatients = true;
  bool _isUploadingReport = false;
  final List<UploadedReportItem> _uploadedReports = [];

  SelectPatientViewModel({required this.params}) {
    loadPatients();
  }

  List<PatientProfile> get patients => List.unmodifiable(_patients);
  int get selectedIndex => _selectedIndex;
  bool get isLoadingPatients => _isLoadingPatients;
  bool get isUploadingReport => _isUploadingReport;
  PatientProfile? get selectedPatient =>
      _patients.isEmpty ? null : _patients[_selectedIndex];
  List<String> get uploadedReports =>
      _uploadedReports.map((e) => e.name).toList();

  /// Handles loadPatients by calling GET /api/v1/accounts/me/ & /api/v1/accounts/family-members/.
  Future<void> loadPatients() async {
    _isLoadingPatients = true;
    notifyListeners();

    try {
      _patients = await _repo.getPatients();
      if (_selectedIndex >= _patients.length) {
        _selectedIndex = 0;
      }
    } catch (e) {
      debugPrint('SelectPatientViewModel.loadPatients error: $e');
    } finally {
      _isLoadingPatients = false;
      notifyListeners();
    }
  }

  /// Handles selectPatient by calling POST /api/v1/health-records/documents/.
  void selectPatient(int index) {
    if (_selectedIndex == index) return;
    _selectedIndex = index;
    notifyListeners();
  }

  /// Handles onAddFamilyMember by calling POST /api/v1/health-records/documents/.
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

  /// Handles onUploadReports by calling POST /api/v1/health-records/documents/.
  Future<void> onUploadReports() async {
    if (_isUploadingReport) return;
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
        allowMultiple: true,
      );
      if (result == null || result.files.isEmpty) return;

      _isUploadingReport = true;
      notifyListeners();

      for (final file in result.files) {
        final path = file.path;
        if (path == null || path.isEmpty) continue;
        final uploaded = await _repo.uploadMedicalDocument(
          filePath: path,
          fileName: file.name,
        );
        _uploadedReports.add(uploaded);
      }
    } catch (e) {
      debugPrint('Report upload failed: $e');
    } finally {
      _isUploadingReport = false;
      notifyListeners();
    }
  }

  void removeReport(String fileName) {
    _uploadedReports.removeWhere((e) => e.name == fileName);
    notifyListeners();
  }

  /// Handles user action: on continue to payment.
  void onContinueToPayment(BuildContext context) {
    final patient = selectedPatient;
    if (patient == null) return;
    FocusScope.of(context).unfocus();
    Navigator.pushNamed(
      context,
      ReviewAndPayScreen.routeName,
      arguments: ReviewAndPayParams(
        doctor: params.doctor,
        selectedDate: params.selectedDate,
        selectedSlot: params.selectedSlot,
        selectedSlotUtc: params.selectedSlotUtc,
        consultationType: params.consultationType,
        patient: patient,
        reason: reasonController.text.trim(),
        reportDocumentIds: _uploadedReports
            .map((e) => e.id)
            .where((id) => id.isNotEmpty)
            .toList(),
        reportNames: uploadedReports,
      ),
    );
  }

  @override
  void dispose() {
    reasonController.dispose();
    super.dispose();
  }
}
