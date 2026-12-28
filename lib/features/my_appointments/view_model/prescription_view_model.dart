import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:zemyora/features/my_appointments/model/appointment_item_model.dart';
import 'package:zemyora/features/my_appointments/model/prescription_model.dart';
import 'package:zemyora/features/my_appointments/repo/my_appointments_repo.dart';
import 'package:zemyora/features/my_appointments/view/treatment_plan_screen.dart';
import 'package:zemyora/providers/view_model.dart';
import 'package:zemyora/utils/api_helper.dart';

export 'package:zemyora/features/my_appointments/model/prescription_model.dart';

class PrescriptionViewModel extends ViewModel {
  final MyAppointmentsRepo _repo = MyAppointmentsRepo();
  final AppointmentItem? appointment;

  bool _isLoading = false;
  String? _errorMessage;
  String _doctorName = '';
  String _doctorSubtitle = '';
  String _doctorImageUrl = '';
  String _consultationType = '';
  String _patientName = '';
  String _prescriptionDate = '';
  String _pdfFileName = '';
  String _downloadUrl = '';
  String _instructions = '';
  List<PrescribedMedicine> _medicines = [];

  PrescriptionViewModel({this.appointment}) {
    if (appointment != null) {
      _doctorName = appointment!.doctor.name;
      _doctorSubtitle =
          '${appointment!.doctor.qualification} · ${appointment!.doctor.specialisation}';
      _doctorImageUrl = appointment!.doctor.imageUrl;
      _consultationType = appointment!.consultationType;
      _patientName = appointment!.patientName;
      _prescriptionDate = appointment!.longDateLabel
          .replaceFirst(RegExp(r'^[A-Za-z]+,\s*'), '');
    }
    loadPrescription();
  }

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get doctorName => _doctorName;
  String get doctorSubtitle => _doctorSubtitle;
  String get doctorImageUrl => _doctorImageUrl;
  String get consultationType => _consultationType;
  String get patientName => _patientName;
  String get shortDateLabel => _prescriptionDate;
  String get instructions => _instructions;
  String get downloadUrl => _downloadUrl;
  List<PrescribedMedicine> get medicines => List.unmodifiable(_medicines);
  bool get hasPrescription =>
      _medicines.isNotEmpty || _downloadUrl.isNotEmpty || _pdfFileName.isNotEmpty;

  String get pdfFileName {
    if (_pdfFileName.isNotEmpty) return _pdfFileName;
    if (_prescriptionDate.isNotEmpty) {
      final parts = _prescriptionDate.split(' ');
      if (parts.length >= 2) {
        final monthShort =
            parts[1].length > 3 ? parts[1].substring(0, 3) : parts[1];
        return 'Prescription · ${parts[0]} $monthShort.pdf';
      }
    }
    return 'Prescription.pdf';
  }

  Future<void> loadPrescription() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      Map<String, dynamic> data = {};
      final rxId = appointment?.prescriptionId;
      if (rxId != null && rxId.isNotEmpty) {
        data = await _repo.getPrescriptionDetail(rxId);
      } else {
        final list = await _repo.getPrescriptions();
        if (list.isNotEmpty) {
          if (appointment != null) {
            final match = list.where(
              (e) => (e['appointment_id'] ?? e['appointment'])?.toString() ==
                  appointment!.id,
            );
            data = match.isNotEmpty ? match.first : list.first;
          } else {
            data = list.first;
          }
        }
      }

      if (data.isNotEmpty) {
        _applyData(data);
      }
    } catch (e) {
      _errorMessage = ApiHelper.extractError(
        e,
        fallback: 'Unable to load prescription.',
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _applyData(Map<String, dynamic> data) {
    if (data['doctor_name'] != null) {
      _doctorName = data['doctor_name'].toString();
    }
    if (data['doctor'] is Map) {
      final d = data['doctor'] as Map;
      _doctorName = (d['full_name'] ?? d['name'] ?? _doctorName).toString();
      final qual = (d['qualification'] ?? 'BAMS').toString();
      final spec = (d['specialisation'] ?? d['specialization'] ?? '').toString();
      if (spec.isNotEmpty) _doctorSubtitle = '$qual · $spec';
      _doctorImageUrl =
          (d['avatar_url'] ?? d['image_url'] ?? _doctorImageUrl).toString();
    }
    if (data['patient_name'] != null) {
      _patientName = data['patient_name'].toString();
    }
    final issuedRaw =
        (data['issued_at'] ?? data['created_at'] ?? data['date'] ?? '')
            .toString();
    final dt = DateTime.tryParse(issuedRaw)?.toLocal();
    if (dt != null) {
      _prescriptionDate = DateFormat('d MMMM yyyy').format(dt);
    }
    _instructions =
        (data['instructions'] ?? data['notes'] ?? '').toString();
    _downloadUrl =
        (data['pdf_url'] ?? data['document_url'] ?? data['download_url'] ?? '')
            .toString();
    _pdfFileName =
        (data['file_name'] ?? data['document_name'] ?? '').toString();

    final medsRaw = data['medicines'] ?? data['items'];
    if (medsRaw is List) {
      _medicines = medsRaw
          .whereType<Map>()
          .map((m) => PrescribedMedicine.fromJson(Map<String, dynamic>.from(m)))
          .toList();
    }
  }

  void onPreviewPdf(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            _downloadUrl.isNotEmpty
                ? 'Opening $pdfFileName'
                : 'Prescription PDF is not available yet.',
          ),
          backgroundColor: const Color(0xFF3E5F4A),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void onViewTreatmentPlan(BuildContext context) {
    Navigator.pushNamed(
      context,
      TreatmentPlanScreen.routeName,
      arguments: appointment,
    );
  }

  void onDownloadPrescription(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            _downloadUrl.isNotEmpty
                ? 'Downloading $pdfFileName...'
                : 'Prescription document is not available yet.',
          ),
          backgroundColor: const Color(0xFF3E5F4A),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }
}
