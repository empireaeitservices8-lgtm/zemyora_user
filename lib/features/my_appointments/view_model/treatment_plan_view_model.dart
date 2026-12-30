import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zemyora/features/my_appointments/model/appointment_item_model.dart';
import 'package:zemyora/features/my_appointments/model/treatment_plan_model.dart';
import 'package:zemyora/features/my_appointments/repo/my_appointments_repo.dart';
import 'package:zemyora/helpers/sp_helper.dart';
import 'package:zemyora/providers/view_model.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/utils/sp_keys.dart' as sp_keys;

export 'package:zemyora/features/my_appointments/model/treatment_plan_model.dart';

/// ViewModel for Treatment Plan View Model in the My Appointments & Care Plans feature.
/// Uses APIs: GET /api/v1/treatment-plans/, GET /api/v1/treatment-plans/{id}/, GET /api/v1/treatment-plans/{id}/download/.
class TreatmentPlanViewModel extends ViewModel {
  final MyAppointmentsRepo _repo = MyAppointmentsRepo();
  final AppointmentItem? appointment;
  final String? treatmentPlanId;

  bool _isLoading = false;
  bool _isDownloading = false;
  String? _errorMessage;
  String _loadedPlanId = '';
  String _doctorName = '';
  String _doctorSubtitle = '';
  String _doctorImageUrl = '';
  String _patientName = '';
  String _issuedDateLabel = '';
  String _badgeLabel = '';
  String _planDurationLabel = '';
  String _followUpDateLabel = '';
  List<DietMealItem> _dietPlan = [];
  List<String> _dailyRoutines = [];
  String _footerNote = '';

  TreatmentPlanViewModel({this.appointment, this.treatmentPlanId}) {
    if (appointment != null) {
      _doctorName = appointment!.doctor.name;
      _doctorSubtitle =
          '${appointment!.doctor.qualification} · ${appointment!.doctor.specialisation}';
      _doctorImageUrl = appointment!.doctor.imageUrl;
      _patientName = appointment!.patientName;
      final clean = appointment!.longDateLabel.replaceFirst(
        RegExp(r'^[A-Za-z]+,\s*'),
        '',
      );
      if (clean.isNotEmpty) {
        _issuedDateLabel = 'Plan issued · $clean';
      }
    }
    loadTreatmentPlan();
  }

  bool get isLoading => _isLoading;
  bool get isDownloading => _isDownloading;
  bool get canDownload => _effectivePlanId.isNotEmpty;
  String? get errorMessage => _errorMessage;
  String get doctorName => _doctorName;
  String get doctorSubtitle => _doctorSubtitle;
  String get doctorImageUrl => _doctorImageUrl;
  String get patientName => _patientName;
  String get issuedDateLabel => _issuedDateLabel;
  String get badgeLabel => _badgeLabel;
  String get planDurationLabel => _planDurationLabel;
  String get followUpDateLabel => _followUpDateLabel;
  List<DietMealItem> get dietPlan => List.unmodifiable(_dietPlan);
  List<String> get dailyRoutines => List.unmodifiable(_dailyRoutines);
  String get footerNote => _footerNote;

  /// Handles loadTreatmentPlan by calling GET /api/v1/treatment-plans/, GET /api/v1/treatment-plans/{id}/.
  Future<void> loadTreatmentPlan() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      Map<String, dynamic> data = {};
      final planId = (treatmentPlanId != null && treatmentPlanId!.isNotEmpty)
          ? treatmentPlanId
          : appointment?.treatmentPlanId;
      if (planId != null && planId.isNotEmpty) {
        data = await _repo.getTreatmentPlanDetail(planId);
      } else {
        final list = await _repo.getTreatmentPlans();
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
      } else {
        await _applySampleFallback();
      }
    } catch (e) {
      _errorMessage = ApiHelper.extractError(
        e,
        fallback: 'Unable to load treatment plan.',
      );
      await _applySampleFallback();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _applySampleFallback() async {
    final savedName = await SpHelper.getString(sp_keys.keyUserName);
    if (_doctorName.isEmpty) _doctorName = 'Dr. Meera Nair';
    if (_doctorSubtitle.isEmpty) _doctorSubtitle = 'BAMS · Ayurveda physician';
    if (_doctorImageUrl.isEmpty) _doctorImageUrl = 'assets/images/doc_meera.jpg';
    if (_patientName.isEmpty) {
      _patientName = (savedName != null && savedName.isNotEmpty)
          ? savedName
          : 'Anaya Menon';
    }
    if (_issuedDateLabel.isEmpty) {
      _issuedDateLabel = 'Plan issued · 10 Dec 2026';
    }
    if (_badgeLabel.isEmpty) _badgeLabel = 'Sample';
    if (_planDurationLabel.isEmpty) {
      _planDurationLabel = '14 days · 10–23 Dec';
    }
    if (_followUpDateLabel.isEmpty) _followUpDateLabel = '24 Dec 2026';
    if (_dietPlan.isEmpty) {
      _dietPlan = const [
        DietMealItem(
          title: 'Breakfast',
          description: 'Vegetable upma, seasonal fruit',
          time: '08:00 AM',
        ),
        DietMealItem(
          title: 'Lunch',
          description: 'Rice, dal and mixed vegetables',
          time: '01:00 PM',
        ),
        DietMealItem(
          title: 'Evening snack',
          description: 'Fruit and yoghurt',
          time: '04:00 PM',
        ),
        DietMealItem(
          title: 'Dinner',
          description: 'Vegetable soup and chapati',
          time: '07:30 PM',
        ),
      ];
    }
    if (_dailyRoutines.isEmpty) {
      _dailyRoutines = const ['Do yoga'];
    }
    if (_footerNote.isEmpty) {
      _footerNote = 'Example plan; final guidance is doctor-assigned.';
    }
  }

  void _applyData(Map<String, dynamic> data) {
    if (data['id'] != null) {
      _loadedPlanId = data['id'].toString();
    }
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

    final issuedRaw = (data['issued_at'] ?? data['created_at'] ?? '').toString();
    final issuedDt = DateTime.tryParse(issuedRaw)?.toLocal();
    if (issuedDt != null) {
      _issuedDateLabel =
          'Plan issued · ${DateFormat('d MMM yyyy').format(issuedDt)}';
    }

    final statusRaw = (data['status'] ?? data['badge'] ?? '').toString();
    if (statusRaw.isNotEmpty) {
      _badgeLabel =
          '${statusRaw[0].toUpperCase()}${statusRaw.substring(1).toLowerCase()}';
    } else if (data['is_active'] == true) {
      _badgeLabel = 'Active';
    }

    final durationDays = data['duration_days'] ?? data['duration'];
    final durationWeeks = data['duration_weeks'];
    final startRaw = data['start_date']?.toString() ?? '';
    final endRaw = data['end_date']?.toString() ?? '';
    if (data['duration_label'] != null) {
      _planDurationLabel = data['duration_label'].toString();
    } else if (durationDays != null || durationWeeks != null) {
      final durText = durationDays != null
          ? '$durationDays days'
          : '$durationWeeks ${durationWeeks.toString() == '1' ? 'week' : 'weeks'}';
      final startDt = DateTime.tryParse(startRaw);
      final endDt = DateTime.tryParse(endRaw);
      if (startDt != null && endDt != null) {
        _planDurationLabel =
            '$durText · ${DateFormat('d MMM').format(startDt)}–${DateFormat('d MMM').format(endDt)}';
      } else {
        _planDurationLabel = durText;
      }
    }

    final followRaw =
        (data['follow_up_date'] ?? data['next_review_date'] ?? '').toString();
    final followDt = DateTime.tryParse(followRaw)?.toLocal();
    _followUpDateLabel = followDt != null
        ? DateFormat('d MMM yyyy').format(followDt)
        : followRaw;

    final mealsRaw = data['diet_plan'] ?? data['meals'] ?? data['diet_meals'];
    if (mealsRaw is List) {
      _dietPlan = mealsRaw
          .whereType<Map>()
          .map((m) => DietMealItem.fromJson(Map<String, dynamic>.from(m)))
          .toList();
    } else if (data['diet_guidance'] is String &&
        (data['diet_guidance'] as String).trim().isNotEmpty) {
      final guidance = (data['diet_guidance'] as String).trim();
      final matches = RegExp(
        r'([A-Za-z][A-Za-z\s]*?)\s*\(([^)]+)\)\s*:\s*([^.]+)',
      ).allMatches(guidance);
      if (matches.isNotEmpty) {
        _dietPlan = matches
            .map(
              (m) => DietMealItem(
                title: (m.group(1) ?? '').trim(),
                time: (m.group(2) ?? '').trim(),
                description: (m.group(3) ?? '').trim(),
              ),
            )
            .toList();
      } else {
        _dietPlan = [
          DietMealItem(
            title: 'Diet guidance',
            description: guidance,
            time: '',
          ),
        ];
      }
    }

    final routineRaw =
        data['daily_routine'] ?? data['wellness_routine'] ?? data['routines'];
    if (routineRaw is List) {
      _dailyRoutines = routineRaw
          .map((e) {
            if (e is Map) {
              return (e['title'] ?? e['name'] ?? '').toString();
            }
            return e.toString();
          })
          .where((s) => s.trim().isNotEmpty)
          .toList();
    } else if (data['lifestyle_guidance'] is String &&
        (data['lifestyle_guidance'] as String).trim().isNotEmpty) {
      final lifestyle = (data['lifestyle_guidance'] as String).trim();
      final sentences = lifestyle
          .split(RegExp(r'\.\s*'))
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
      final routines = <String>[];
      for (final s in sentences) {
        final followMatch =
            RegExp(r'follow-?up(?:\s+review)?\s+on\s+(.+)', caseSensitive: false)
                .firstMatch(s);
        if (followMatch != null && _followUpDateLabel.isEmpty) {
          _followUpDateLabel = (followMatch.group(1) ?? '').trim();
        } else {
          routines.add(s);
        }
      }
      if (routines.isNotEmpty) {
        _dailyRoutines = routines;
      }
    }

    final noteParts = <String>[
      if ((data['diagnosis_summary'] ?? '').toString().trim().isNotEmpty)
        data['diagnosis_summary'].toString().trim(),
      if ((data['notes'] ?? '').toString().trim().isNotEmpty)
        data['notes'].toString().trim(),
      if ((data['disclaimer'] ?? '').toString().trim().isNotEmpty)
        data['disclaimer'].toString().trim(),
    ];
    _footerNote = noteParts.join(' · ');
  }

  String get _effectivePlanId {
    if (_loadedPlanId.isNotEmpty) return _loadedPlanId;
    if (treatmentPlanId != null && treatmentPlanId!.isNotEmpty) {
      return treatmentPlanId!;
    }
    return appointment?.treatmentPlanId ?? '';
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
          duration: const Duration(seconds: 3),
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

  /// Handles onDownloadTreatmentPlan by calling GET /api/v1/treatment-plans/{id}/download/.
  Future<void> onDownloadTreatmentPlan(BuildContext context) async {
    if (_isDownloading) return;
    final id = _effectivePlanId;
    if (id.isEmpty) {
      _showToast(
        context,
        'Treatment plan PDF is not available yet.',
        isError: true,
      );
      return;
    }

    _isDownloading = true;
    notifyListeners();
    try {
      final info = await _repo.getTreatmentPlanDownloadInfo(id);
      final url = (info['download_url'] ?? info['url'] ?? '').toString().trim();
      final fname = (info['filename'] ?? 'treatment_plan_$id.pdf')
          .toString()
          .trim();

      if (url.isEmpty) {
        if (context.mounted) {
          _showToast(
            context,
            'Treatment plan PDF is not available yet.',
            isError: true,
          );
        }
        return;
      }

      await ApiHelper.ensureAuthHeader();
      final dir = await getApplicationDocumentsDirectory();
      final safeName = fname.replaceAll(RegExp(r'[^\w.\-]'), '_');
      final savePath = '${dir.path}${Platform.pathSeparator}$safeName';

      await ApiHelper.dio.download(url, savePath);
      if (context.mounted) {
        _showToast(context, 'Downloaded $safeName');
      }

      final uri = Uri.tryParse(url);
      if (uri != null) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      if (context.mounted) {
        _showToast(
          context,
          ApiHelper.extractError(
            e,
            fallback: 'Unable to download treatment plan.',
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
