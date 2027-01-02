import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zemyora/features/my_appointments/model/appointment_item_model.dart';
import 'package:zemyora/features/my_appointments/model/prescription_model.dart';
import 'package:zemyora/features/my_appointments/repo/my_appointments_repo.dart';
import 'package:zemyora/features/my_appointments/view/treatment_plan_screen.dart';
import 'package:zemyora/providers/view_model.dart';
import 'package:zemyora/utils/api_helper.dart';

export 'package:zemyora/features/my_appointments/model/prescription_model.dart';

/// ViewModel for Prescription View Model in the My Appointments & Care Plans feature.
/// Uses APIs: GET /api/v1/prescriptions/, GET /api/v1/prescriptions/{id}/, GET /api/v1/prescriptions/{id}/download/.
class PrescriptionViewModel extends ViewModel {
  final MyAppointmentsRepo _repo = MyAppointmentsRepo();
  final AppointmentItem? appointment;
  final String? prescriptionId;

  bool _isLoading = false;
  bool _isDownloading = false;
  String? _errorMessage;
  String _loadedPrescriptionId = '';
  String _linkedTreatmentPlanId = '';
  String _prescriptionNumber = '';
  String _doctorName = '';
  String _doctorSubtitle = '';
  String _doctorImageUrl = '';
  String _consultationType = '';
  String _patientName = '';
  String _prescriptionDate = '';
  String _diagnosis = '';
  String _dietaryAdvice = '';
  String _validUntil = '';
  String _pdfFileName = '';
  String _downloadUrl = '';
  String _instructions = '';
  List<PrescribedMedicine> _medicines = [];

  PrescriptionViewModel({this.appointment, this.prescriptionId}) {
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
  bool get isDownloading => _isDownloading;
  String? get errorMessage => _errorMessage;
  String get prescriptionNumber => _prescriptionNumber;
  String get doctorName => _doctorName;
  String get doctorSubtitle => _doctorSubtitle;
  String get doctorImageUrl => _doctorImageUrl;
  String get consultationType => _consultationType;
  String get patientName => _patientName;
  String get shortDateLabel => _prescriptionDate;
  String get diagnosis => _diagnosis;
  String get dietaryAdvice => _dietaryAdvice;
  String get validUntil => _validUntil;
  String get instructions => _instructions;
  String get downloadUrl => _downloadUrl;
  List<PrescribedMedicine> get medicines => List.unmodifiable(_medicines);
  bool get hasPrescription =>
      _medicines.isNotEmpty ||
      _downloadUrl.isNotEmpty ||
      _pdfFileName.isNotEmpty ||
      _diagnosis.isNotEmpty ||
      _instructions.isNotEmpty;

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

  /// Handles loadPrescription by calling GET /api/v1/prescriptions/, GET /api/v1/prescriptions/{id}/.
  Future<void> loadPrescription() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      Map<String, dynamic> data = {};
      final rxId = (prescriptionId != null && prescriptionId!.isNotEmpty)
          ? prescriptionId
          : appointment?.prescriptionId;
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
    if (data['id'] != null) {
      _loadedPrescriptionId = data['id'].toString();
    }
    if (data['linked_treatment_plan_id'] != null) {
      _linkedTreatmentPlanId = data['linked_treatment_plan_id'].toString();
    }
    _prescriptionNumber = (data['prescription_number'] ?? '').toString();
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
    if (data['consultation_type'] != null) {
      final ct = data['consultation_type'].toString().trim().toUpperCase();
      if (ct == 'VIDEO') {
        _consultationType = 'Video consultation';
      } else if (ct == 'AUDIO') {
        _consultationType = 'Audio consultation';
      } else if (ct.isNotEmpty) {
        _consultationType = data['consultation_type'].toString();
      }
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
    _diagnosis = (data['diagnosis'] ?? '').toString().trim();
    _dietaryAdvice = (data['dietary_advice'] ?? '').toString().trim();
    _validUntil = (data['valid_until'] ?? '').toString().trim();

    final noteParts = <String>[
      if (_diagnosis.isNotEmpty) 'Diagnosis: $_diagnosis',
      if ((data['clinical_notes'] ?? '').toString().trim().isNotEmpty)
        data['clinical_notes'].toString().trim(),
      if (_dietaryAdvice.isNotEmpty) 'Dietary advice: $_dietaryAdvice',
      if ((data['instructions'] ?? '').toString().trim().isNotEmpty)
        data['instructions'].toString().trim(),
      if ((data['notes'] ?? '').toString().trim().isNotEmpty)
        data['notes'].toString().trim(),
    ];
    _instructions = noteParts.join('\n');

    _downloadUrl =
        (data['pdf_url'] ?? data['document_url'] ?? data['download_url'] ?? '')
            .toString();
    _pdfFileName =
        (data['file_name'] ??
                data['document_name'] ??
                (_prescriptionNumber.isNotEmpty
                    ? '$_prescriptionNumber.pdf'
                    : ''))
            .toString();

    final medsRaw = data['medicines'] ?? data['items'];
    if (medsRaw is List) {
      _medicines = medsRaw
          .whereType<Map>()
          .map((m) => PrescribedMedicine.fromJson(Map<String, dynamic>.from(m)))
          .toList();
    }
  }

  String get _effectivePrescriptionId {
    if (_loadedPrescriptionId.isNotEmpty) return _loadedPrescriptionId;
    if (prescriptionId != null && prescriptionId!.isNotEmpty) {
      return prescriptionId!;
    }
    return appointment?.prescriptionId ?? '';
  }

  void _showToast(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor:
              isError ? const Color(0xFF9E2A2B) : const Color(0xFF233B2C),
          duration: const Duration(seconds: 1),
          content: Row(
            children: [
              Icon(
                isError
                    ? Icons.error_outline_rounded
                    : Icons.check_circle_rounded,
                color: isError ? Colors.white : const Color(0xFFB7E4C7),
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }

  /// Handles onPreviewPdf by calling GET /api/v1/prescriptions/{id}/download/.
  Future<void> onPreviewPdf(BuildContext context) async {
    if (_isDownloading) return;
    _isDownloading = true;
    notifyListeners();
    try {
      String url = _downloadUrl.trim();
      final id = _effectivePrescriptionId;
      if (url.isEmpty && id.isNotEmpty) {
        final info = await _repo.getPrescriptionDownloadInfo(id);
        url = (info['download_url'] ?? info['url'] ?? '').toString().trim();
        final fname = (info['filename'] ?? '').toString().trim();
        if (fname.isNotEmpty) _pdfFileName = fname;
        if (url.isNotEmpty) _downloadUrl = url;
      }

      if (url.isEmpty) {
        if (context.mounted) {
          _showToast(
            context,
            'Prescription PDF is not available yet.',
            isError: true,
          );
        }
        return;
      }

      final uri = Uri.tryParse(url);
      if (uri == null) {
        if (context.mounted) {
          _showToast(context, 'Invalid prescription PDF URL.', isError: true);
        }
        return;
      }

      bool launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        launched = await launchUrl(
          uri,
          mode: LaunchMode.inAppBrowserView,
        );
      }
      if (!launched && context.mounted) {
        _showToast(context, 'Unable to open prescription PDF.', isError: true);
      }
    } catch (e) {
      if (context.mounted) {
        _showToast(
          context,
          ApiHelper.extractError(
            e,
            fallback: 'Unable to open prescription PDF.',
          ),
          isError: true,
        );
      }
    } finally {
      _isDownloading = false;
      notifyListeners();
    }
  }

  /// Handles onViewTreatmentPlan by calling GET /api/v1/prescriptions/{id}/download/.
  void onViewTreatmentPlan(BuildContext context) {
    Navigator.pushNamed(
      context,
      TreatmentPlanScreen.routeName,
      arguments: appointment ??
          (_linkedTreatmentPlanId.isNotEmpty ? _linkedTreatmentPlanId : null),
    );
  }

  /// Handles onDownloadPrescription by calling GET /api/v1/prescriptions/{id}/download/.
  Future<void> onDownloadPrescription(BuildContext context) async {
    if (_isDownloading) return;
    _isDownloading = true;
    notifyListeners();
    try {
      String url = '';
      String fileName = pdfFileName;
      final id = _effectivePrescriptionId;
      if (id.isNotEmpty) {
        final info = await _repo.getPrescriptionDownloadInfo(id);
        url = (info['download_url'] ?? info['url'] ?? '').toString().trim();
        final fname = (info['filename'] ?? '').toString().trim();
        if (fname.isNotEmpty) {
          fileName = fname;
          _pdfFileName = fname;
        }
        if (url.isNotEmpty) _downloadUrl = url;
      }
      if (url.isEmpty) {
        url = _downloadUrl.trim();
      }
      if (url.isEmpty) {
        if (context.mounted) {
          _showToast(
            context,
            'Prescription document is not available yet.',
            isError: true,
          );
        }
        return;
      }

      await ApiHelper.ensureAuthHeader();
      final dir = await getApplicationDocumentsDirectory();
      final safeName = fileName.replaceAll(RegExp(r'[^\w.\-]'), '_');
      final savePath = '${dir.path}${Platform.pathSeparator}$safeName';

      await ApiHelper.dio.download(url, savePath);
      if (context.mounted) {
        _showToast(context, 'Downloaded $safeName');
      }
    } catch (e) {
      if (context.mounted) {
        _showToast(
          context,
          ApiHelper.extractError(
            e,
            fallback: 'Unable to download prescription.',
          ),
          isError: true,
        );
      }
    } finally {
      _isDownloading = false;
      notifyListeners();
    }
  }
}
